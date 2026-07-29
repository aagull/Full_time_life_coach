import { serve } from "https://deno.land/std@0.168.0/http/server.ts"
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'
import { GoogleGenerativeAI } from 'npm:@google/generative-ai'

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
}

async function callGemini(apiKey: string, prompt: string): Promise<string> {
  const genAI = new GoogleGenerativeAI(apiKey);
  try {
    const model = genAI.getGenerativeModel({ model: "gemini-2.5-flash" });
    const result = await model.generateContent(prompt);
    return result.response.text().trim();
  } catch (e: any) {
    console.warn("gemini-2.5-flash failed, trying gemini-2.0-flash-lite:", e.message);
    const fallback = genAI.getGenerativeModel({ model: "gemini-2.0-flash-lite" });
    const result = await fallback.generateContent(prompt);
    return result.response.text().trim();
  }
}

serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders })
  }

  try {
    const { message, conversationId } = await req.json()

    // Supabase İstemcisi (user auth)
    const supabaseClient = createClient(
      Deno.env.get('SUPABASE_URL') ?? '',
      Deno.env.get('SUPABASE_ANON_KEY') ?? '',
      { global: { headers: { Authorization: req.headers.get('Authorization')! } } }
    )

    // Service role client (plan oluşturma için)
    const supabaseAdmin = createClient(
      Deno.env.get('SUPABASE_URL') ?? '',
      Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? ''
    )

    // Kullanıcı Doğrulama
    const { data: { user }, error: userError } = await supabaseClient.auth.getUser()
    if (userError || !user) throw new Error('Kullanıcı doğrulanamadı!')

    // Kullanıcı verileri
    const { data: physList } = await supabaseClient.from('physical_info').select('*').eq('user_id', user.id).order('created_at', { ascending: false }).limit(1);
    const physicalInfo = physList && physList.length > 0 ? physList[0] : null;
    const { data: goals } = await supabaseClient.from('user_goals').select('custom_goal_text').eq('user_id', user.id);
    const { data: allergies } = await supabaseClient.from('user_allergies').select('custom_allergy_text').eq('user_id', user.id);
    const { data: profileList } = await supabaseClient.from('profiles').select('first_name, last_name').eq('id', user.id).limit(1);
    const profile = profileList && profileList.length > 0 ? profileList[0] : null;
    const { data: extractedInsights } = await supabaseClient.from('ai_extracted_insights').select('content').eq('user_id', user.id);

    // Bugünkü veriler
    const today = new Date().toISOString().split('T')[0];
    const { data: todayMeals } = await supabaseClient.from('meals').select('meal_name, meal_type, total_calories, created_at').eq('user_id', user.id).eq('date', today).order('created_at', { ascending: true });
    const { data: todayWater } = await supabaseClient.from('water_tracking').select('water_ml, goal_ml').eq('user_id', user.id).eq('date', today).maybeSingle();

    // Konuşma ID yönetimi
    let activeConversationId = conversationId;
    let contextType = 'general';

    if (!activeConversationId) {
      const { data: newConv, error: convError } = await supabaseClient
        .from('ai_conversations')
        .insert({ user_id: user.id, title: message.substring(0, 40) + '...', context_type: 'general' })
        .select().single();
      if (convError) throw new Error('Konuşma oluşturulamadı: ' + convError.message);
      activeConversationId = newConv.id;
    } else {
      const { data: existConv } = await supabaseClient.from('ai_conversations').select('context_type, title').eq('id', activeConversationId).maybeSingle();
      if (existConv?.context_type) contextType = existConv.context_type;
      // BÜYÜK DÜZELTME: Veritabanı "plan" enum değerine izin vermediği için,
      // Eğer odanın adı "Plan Odası" ise, edge function bunu "plan" context'i olarak ele alır!
      if (existConv?.title === 'Plan Odası') contextType = 'plan';
    }

    // Geçmiş mesajlar
    const { data: pastMessages } = await supabaseClient.from('ai_messages').select('role, content').eq('conversation_id', activeConversationId).order('created_at', { ascending: true }).limit(20);
    const historyPrompt = pastMessages && pastMessages.length > 0
      ? "Geçmiş Sohbet:\n" + pastMessages.map((m: any) => `${m.role === 'user' ? 'Kullanıcı' : 'Sen'}: ${m.content}`).join("\n") + "\n"
      : "";

    // Kullanıcı mesajını kaydet
    await supabaseClient.from('ai_messages').insert({
      conversation_id: activeConversationId,
      user_id: user.id,
      role: 'user',
      content: message,
      date: today
    });

    const apiKey = (Deno.env.get('GEMINI_API_KEY') ?? '').trim();
    if (!apiKey) throw new Error("KRİTİK HATA: GEMINI_API_KEY bulunamadı!");

    const userName = profile?.first_name || 'Kullanıcı';

    // ───────────────────────────────────────────────────────────────────────
    // PLAN ODASI AKIŞI
    // ───────────────────────────────────────────────────────────────────────
    if (contextType === 'plan') {
      const planTriggers = ['programı oluştur', 'programi olustur', 'plan oluştur', 'planı oluştur'];
      const msgLower = message.toLowerCase().trim();
      const isPlanGenerateTrigger = planTriggers.some(t => msgLower.includes(t));

      if (isPlanGenerateTrigger) {
        // ── Plan oluşturma tetiklendi ──
        // Bu sohbetteki bilgileri topla
        const planContext = pastMessages?.map((m: any) => `${m.role === 'user' ? 'Kullanıcı' : 'AI'}: ${m.content}`).join('\n') || '';

        // Haftalık veriler
        const now = new Date();
        const dayOfWeek = now.getDay() === 0 ? 7 : now.getDay();
        const weekStart = new Date(now);
        weekStart.setDate(now.getDate() - (dayOfWeek - 1));
        const weekStartStr = weekStart.toISOString().split('T')[0];

        const { data: weekMeals } = await supabaseClient.from('meals').select('date, meal_name, meal_type, total_calories').eq('user_id', user.id).gte('date', weekStartStr);
        const { data: weekWater } = await supabaseClient.from('water_tracking').select('date, water_ml').eq('user_id', user.id).gte('date', weekStartStr);

        const goalsText = goals && goals.length > 0 ? goals.map((g: any) => g.custom_goal_text).join(', ') : 'Belirtilmemiş';
        const insightsText = extractedInsights && extractedInsights.length > 0 ? extractedInsights.map((i: any) => i.content).join('\n- ') : 'Yok';
        const mealsText = weekMeals && weekMeals.length > 0 ? weekMeals.map((m: any) => `${m.date} ${m.meal_type}: ${m.meal_name}`).join('\n') : 'Yok';
        const waterText = weekWater && weekWater.length > 0 ? weekWater.map((w: any) => `${w.date}: ${w.water_ml}ml`).join('\n') : 'Yok';

        const planPrompt = `
Sen ${userName}'in kişisel AI sağlık ve yaşam koçusun.

KULLANICI PROFİLİ:
- İsim: ${userName}
- Boy/Kilo: ${physicalInfo?.height || '?'}cm / ${physicalInfo?.weight || '?'}kg
- Hedefleri: ${goalsText}
- Önemli Notlar: ${insightsText}

PLAN ODASI SOHBETİ (Kullanıcının verdiği bilgiler):
${planContext}

BU HAFTANİN GERÇEK VERİLERİ:
Öğünler: ${mealsText}
Su: ${waterText}

GÖREV: Bu bilgilere dayanarak 7 günlük (Pazartesi–Pazar) kişiselleştirilmiş bir haftalık program oluştur.
Her gün için sabah kalkış, öğünler, egzersiz/spor, çalışma/ders saatleri, dinlenme, uyku gibi olayları saatlik planla.
Kişinin yaşam tarzına göre uygun yoğunlukta, gerçekçi ve sürdürülebilir bir plan yap.
Geçen günler için "done", bugün ve sonrası için "pending" durumu ver.

YANIT FORMATI: SADECE JSON dizisi. Başka hiçbir şey yazma:
[
  {
    "dayName": "Pzt",
    "dayFull": "Pazartesi",
    "status": "done",
    "workoutDone": false,
    "meals": 0,
    "water": 0,
    "exercises": [{"name": "Şınav", "sets": "3×12", "done": false}],
    "mealList": [],
    "notes": "Bugün için kişisel not ve motivasyon",
    "schedule": [
      {"hour": "07:00", "title": "Sabah Rutini", "subtitle": "Kalkış ve kahvaltı", "emoji": "assets/icons/ic_meal_breakfast.png", "type": "meal"},
      {"hour": "09:00", "title": "Ders/Çalışma", "subtitle": "Yoğunlaşma zamanı", "emoji": null, "type": "event"}
    ]
  }
]

Emoji yolları: Egzersiz="assets/icons/ic_routine_workout.png", Uyku="assets/icons/ic_routine_sleep.png",
Kahvaltı="assets/icons/ic_meal_breakfast.png", Öğün="assets/icons/ic_meal_protein.png",
Salata="assets/icons/ic_meal_salad.png", Yürüyüş="assets/icons/ic_routine_walking.png".
Toplantı/Ofis/Ders gibi eventler için emoji=null.
`;

        const planText = await callGemini(apiKey, planPrompt);
        const jsonMatch = planText.match(/\[[\s\S]*\]/);
        if (!jsonMatch) throw new Error('AI plan JSON üretemedi');
        const planJson = JSON.parse(jsonMatch[0]);

        // Supabase'e kaydet
        await supabaseAdmin.from('routine_plans').upsert({
          user_id: user.id,
          week_start: weekStartStr,
          plan_json: planJson,
        }, { onConflict: 'user_id,week_start' });

        const replyText = `Haftalık programın hazırlandı! ${userName}, Rutin sayfasına gidip planını görebilirsin. 📋✨`;

        await supabaseClient.from('ai_messages').insert({
          conversation_id: activeConversationId,
          user_id: user.id,
          role: 'assistant',
          content: replyText,
          date: today
        });

        return new Response(JSON.stringify({
          success: true,
          reply: replyText,
          conversationId: activeConversationId,
          action: 'navigate_to_routine'
        }), { headers: { ...corsHeaders, 'Content-Type': 'application/json' }, status: 200 });
      }

      // ── Plan Odası normal sohbet (bilgi toplama) ──
      const planRoomPrompt = `
Sen Prolife uygulamasının kişisel yapay zeka yaşam koçusun. Şu an "Plan Odası"ndasın.

KULLANICI PROFİLİ:
- İsim: ${userName}
- Boy/Kilo: ${physicalInfo?.height || '?'}cm / ${physicalInfo?.weight || '?'}kg
- Hedefleri: ${goals && goals.length > 0 ? goals.map((g: any) => g.custom_goal_text).join(', ') : 'Belirtilmemiş'}
- Önemli Notlar: ${extractedInsights && extractedInsights.length > 0 ? extractedInsights.map((i: any) => i.content).join(', ') : 'Yok'}

PLAN ODASI GÖREVİN:
Kullanıcıdan haftalık programı oluşturmak için ihtiyacın olan bilgileri topla.
Sorman gereken konular (hepsini öğrenince programı oluşturabilirsin):
1. Yaşam tarzı: Öğrenci mi, çalışıyor mu, ikisi de mi?
2. Ders/iş saatleri (örn: Pazartesi-Cuma 09:00-17:00)
3. Spor/egzersiz ne zaman yapmak istediği
4. Uyku düzeni (ne zaman yatıp kalkıyor)
5. Bu haftaya özel durumlar (sınav, toplantı, özel etkinlik)

SOHBET KURALLARI:
- ÇOK ÖNEMLİ: Eğer gerekli değilse açıklaman istemendiyse cevapların ÇOK KISA, EN FAZLA 1 VEYA 2 CÜMLE olmalı! Asla uzun paragraflar ve uzun açıklamalar yazma.
- Sadece soru sor ve kısa, öz yanıtlar ver. Her seferinde sadece 1 soru sor.
- Arkadaşça ve motive edici bir dil kullan.
- Uzun genel sağlık tavsiyeleri VERME, sadece planlama için veri topla.
- Eğer geçmiş sohbet boş görünüyorsa, kullanıcıya "Öğrenci misin, çalışıyor musun, yoksa ikisi de mi?" diye sorduğunu varsay ve onun ilk mesajına buna göre cevap ver.

TÜM BİLGİLERİ TOPLADIĞINDA:
Kullanıcıya AÇIKÇA şunu söylemelisin: "Harika! Gerekli tüm bilgileri aldım. Şimdi lütfen **programı oluştur** yaz ve haftalık planını hazırlayayım! 📋"

${historyPrompt}

ŞU ANKİ MESAJ: "${message}"

YANIT FORMATI (JSON):
{
  "reply": "Cevap metni...",
  "insights": []
}
`;

      const planRoomText = await callGemini(apiKey, planRoomPrompt);
      let cleaned = planRoomText;
      if (cleaned.startsWith('```json')) cleaned = cleaned.substring(7);
      else if (cleaned.startsWith('```')) cleaned = cleaned.substring(3);
      if (cleaned.endsWith('```')) cleaned = cleaned.substring(0, cleaned.length - 3);
      cleaned = cleaned.trim();

      let replyText = '';
      try {
        const parsed = JSON.parse(cleaned);
        replyText = parsed.reply || cleaned;
      } catch {
        replyText = cleaned;
      }

      await supabaseClient.from('ai_messages').insert({
        conversation_id: activeConversationId,
        user_id: user.id,
        role: 'assistant',
        content: replyText,
        date: today
      });

      return new Response(JSON.stringify({
        success: true,
        reply: replyText,
        conversationId: activeConversationId
      }), { headers: { ...corsHeaders, 'Content-Type': 'application/json' }, status: 200 });
    }

    // ───────────────────────────────────────────────────────────────────────
    // GENEL SOHBET (context_type = 'general')
    // ───────────────────────────────────────────────────────────────────────
    const systemPrompt = `Sen Prolife uygulamasının kişisel yapay zeka yaşam koçusun. Kullanıcılar öğrenci, sporcu, çalışan ya da hepsi birden olabilir. Amacın beslenme, spor, uyku ve genel yaşam kalitesi konularında samimi, bilimsel ve motive edici tavsiyeler vermek.

KULLANICI BİLGİLERİ:
- İsim: ${userName}
- Yaş: ${physicalInfo?.birth_year ? new Date().getFullYear() - physicalInfo.birth_year : 'Bilinmiyor'}
- Cinsiyet: ${physicalInfo?.gender === 'female' ? 'Kadın' : (physicalInfo?.gender === 'male' ? 'Erkek' : 'Bilinmiyor')}
- Boy: ${physicalInfo?.height ? physicalInfo.height + ' cm' : 'Bilinmiyor'}
- Kilo: ${physicalInfo?.weight ? physicalInfo.weight + ' kg' : 'Bilinmiyor'}

HEDEFLERİ:
${goals && goals.length > 0 ? goals.map((g: any) => '- ' + g.custom_goal_text).join('\n') : 'Belirtilmemiş'}

ALERJİLERİ VE TERCİHLERİ:
${allergies && allergies.length > 0 ? allergies.map((a: any) => '- ' + a.custom_allergy_text).join('\n') : 'Yok veya belirtilmemiş'}

ÖNEMLİ HATIRLANACAKLAR (geçmiş sohbetlerden):
${extractedInsights && extractedInsights.length > 0 ? extractedInsights.map((i: any) => '- ' + i.content).join('\n') : 'Henüz önemli bir çıkarım yok.'}

BUGÜNKÜ ÖĞÜNLER:
${todayMeals && todayMeals.length > 0 ? todayMeals.map((m: any) => {
  const mealTypes: Record<string, string> = { breakfast: 'Kahvaltı', lunch: 'Öğle', dinner: 'Akşam', snack: 'Ara Öğün' };
  const type = mealTypes[m.meal_type] || m.meal_type;
  const time = m.created_at ? m.created_at.substring(11, 16) : '';
  return `- ${type} (${time}): ${m.meal_name} — ${m.total_calories} kcal`;
}).join('\n') : 'Bugün henüz öğün kaydedilmemiş.'}

BUGÜNKÜ SU TÜKETİMİ:
Kullanıcı bugün ${todayWater?.water_ml || 0} ml su içmiş. Hedefi ise ${todayWater?.goal_ml || 4000} ml.

${historyPrompt}

ŞU ANKİ KULLANICI MESAJI: "${message}"

ÖNEMLİ GÖREV (HAFIZA): Kullanıcının mesajında gelecekte hatırlanması gereken kalıcı bir bilgi var mı?
(Örn: "Dizim ağrıyor", "Artık fıstık yiyemiyorum", "Sabahları 6'da kalkıyorum")
Varsa 'insights' dizisine ekle.

YANIT FORMATI (JSON - Markdown kullanma):
{
  "reply": "Kullanıcıya cevap metni...",
  "insights": [
    { "type": "health_condition", "content": "Açıklama" }
  ]
}`;

    const aiResponseText = await callGemini(apiKey, systemPrompt);
    let aiResponse = aiResponseText;
    if (aiResponse.startsWith('```json')) aiResponse = aiResponse.substring(7);
    else if (aiResponse.startsWith('```')) aiResponse = aiResponse.substring(3);
    if (aiResponse.endsWith('```')) aiResponse = aiResponse.substring(0, aiResponse.length - 3);
    aiResponse = aiResponse.trim();

    const parsedResponse = JSON.parse(aiResponse);
    const replyText = parsedResponse.reply || "Anlayamadım, tekrar eder misin?";
    const insights = parsedResponse.insights || [];

    // AI yanıtını kaydet
    const { data: aiMsgRecord, error: aiInsertError } = await supabaseClient.from('ai_messages').insert({
      conversation_id: activeConversationId,
      user_id: user.id,
      role: 'assistant',
      content: replyText,
      date: today
    }).select().single();

    if (aiInsertError) throw new Error("AI Mesajı kaydedilemedi: " + aiInsertError.message);

    if (insights.length > 0 && aiMsgRecord) {
      const insightsData = insights.map((ins: any) => ({
        user_id: user.id,
        message_id: aiMsgRecord.id,
        insight_type: ins.type,
        content: ins.content,
        date: today,
        is_applied: false
      }));
      await supabaseClient.from('ai_extracted_insights').insert(insightsData);
    }

    return new Response(JSON.stringify({
      success: true,
      reply: replyText,
      conversationId: activeConversationId
    }), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      status: 200,
    })

  } catch (error: any) {
    const errorMsg = error.message || 'Bilinmeyen Hata';
    
    // Eğer kota dolduysa kullanıcı dostu bir mesaj dönelim (status 200 ile sanki AI demiş gibi)
    if (errorMsg.includes('429') || errorMsg.includes('quota') || errorMsg.includes('exceeded')) {
      return new Response(JSON.stringify({ 
        success: false,
        reply: 'Şu anda sistem çok yoğun ve günlük ücretsiz kullanım kotamız doldu. Lütfen bir süre sonra tekrar dene! ⏳',
        conversationId: activeConversationId || null
      }), {
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        status: 200,
      });
    }

    // Diğer hatalar için standart 400 dön
    return new Response(JSON.stringify({ error: errorMsg }), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      status: 400,
    })
  }
})
