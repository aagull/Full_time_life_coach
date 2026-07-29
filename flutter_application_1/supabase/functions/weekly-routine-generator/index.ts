import { serve } from 'https://deno.land/std@0.177.0/http/server.ts';
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';
import { GoogleGenerativeAI } from 'https://esm.sh/@google/generative-ai@0.3.0';

serve(async (req) => {
  const corsHeaders = {
    'Access-Control-Allow-Origin': '*',
    'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
  };

  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }

  try {
    const supabaseClient = createClient(
      Deno.env.get('SUPABASE_URL') ?? '',
      Deno.env.get('SUPABASE_ANON_KEY') ?? '',
      { global: { headers: { Authorization: req.headers.get('Authorization')! } } }
    );

    const { data: { user } } = await supabaseClient.auth.getUser();
    if (!user) throw new Error('Kimlik doğrulaması başarısız');

    // ── Profil verileri ──
    const { data: profile } = await supabaseClient
      .from('profiles')
      .select('first_name, last_name')
      .eq('id', user.id)
      .maybeSingle();

    const { data: physicalInfo } = await supabaseClient
      .from('physical_info')
      .select('height, weight, gender, birth_year, activity_level')
      .eq('user_id', user.id)
      .maybeSingle();

    const { data: goals } = await supabaseClient
      .from('user_goals')
      .select('custom_goal_text')
      .eq('user_id', user.id);

    const { data: allergies } = await supabaseClient
      .from('user_allergies')
      .select('custom_allergy_text')
      .eq('user_id', user.id);

    const { data: insights } = await supabaseClient
      .from('ai_extracted_insights')
      .select('content')
      .eq('user_id', user.id);

    // ── Plan Odası Mesajları ──
    const { data: planConversations } = await supabaseClient
      .from('ai_conversations')
      .select('id')
      .eq('user_id', user.id)
      .eq('context_type', 'plan')
      .maybeSingle();

    let planNotes = '';
    if (planConversations) {
      const { data: planMessages } = await supabaseClient
        .from('ai_messages')
        .select('content, role')
        .eq('conversation_id', planConversations.id)
        .order('created_at', { ascending: true })
        .limit(20);

      if (planMessages && planMessages.length > 0) {
        planNotes = planMessages.map((m: any) => `${m.role === 'user' ? 'Kullanıcı' : 'AI'}: ${m.content}`).join('\n');
      }
    }

    // ── Bu haftanın verileri ──
    const now = new Date();
    const dayOfWeek = now.getDay() === 0 ? 7 : now.getDay(); // Pazartesi=1
    const weekStart = new Date(now);
    weekStart.setDate(now.getDate() - (dayOfWeek - 1));
    const weekStartStr = weekStart.toISOString().split('T')[0];

    const { data: weekMeals } = await supabaseClient
      .from('meals')
      .select('date, meal_name, meal_type, total_calories, created_at')
      .eq('user_id', user.id)
      .gte('date', weekStartStr);

    const { data: weekWater } = await supabaseClient
      .from('water_tracking')
      .select('date, water_ml, goal_ml')
      .eq('user_id', user.id)
      .gte('date', weekStartStr);

    const { data: weekSteps } = await supabaseClient
      .from('step_tracking')
      .select('date, steps, goal_steps')
      .eq('user_id', user.id)
      .gte('date', weekStartStr);

    // ── Prompt ──
    const userName = profile?.first_name || 'Kullanıcı';
    const age = physicalInfo?.birth_year ? (new Date().getFullYear() - physicalInfo.birth_year) : null;
    const goalsText = goals?.map((g: any) => g.custom_goal_text).join(', ') || 'Belirtilmemiş';
    const allergiesText = allergies?.map((a: any) => a.custom_allergy_text).join(', ') || 'Yok';
    const insightsText = insights?.map((i: any) => i.content).join('\n- ') || 'Yok';

    const mealsText = weekMeals && weekMeals.length > 0
      ? weekMeals.map((m: any) => `  ${m.date} ${m.meal_type}: ${m.meal_name} (${m.total_calories} kcal)`).join('\n')
      : '  Bu hafta öğün kaydı yok';

    const waterText = weekWater && weekWater.length > 0
      ? weekWater.map((w: any) => `  ${w.date}: ${w.water_ml}ml / ${w.goal_ml}ml`).join('\n')
      : '  Bu hafta su kaydı yok';

    const stepsText = weekSteps && weekSteps.length > 0
      ? weekSteps.map((s: any) => `  ${s.date}: ${s.steps} / ${s.goal_steps} adım`).join('\n')
      : '  Bu hafta adım kaydı yok';

    const systemPrompt = `
Sen ${userName}'in kişisel AI sağlık koçusun. Haftalık bir rutin plan oluşturuyorsun.

KULLANICI PROFİLİ:
- İsim: ${userName}
- Yaş: ${age || 'Belirtilmemiş'}
- Boy/Kilo: ${physicalInfo?.height || '?'}cm / ${physicalInfo?.weight || '?'}kg
- Cinsiyet: ${physicalInfo?.gender === 'male' ? 'Erkek' : 'Kadın'}
- Aktivite Seviyesi: ${physicalInfo?.activity_level || 'Orta'}
- Hedefleri: ${goalsText}
- Alerjiler/Kısıtlamalar: ${allergiesText}

ÖNEMLI BİLGİLER (geçmiş sohbetlerden öğrenilenler):
- ${insightsText}

PLAN ODASI NOTLARI (Kullanıcının özel planlama istekleri):
${planNotes || 'Henüz özel bir planlama notu yok.'}

BU HAFTANIN VERİLERİ:
Öğünler:
${mealsText}
Su Tüketimi:
${waterText}
Adım Sayısı:
${stepsText}

GÖREV: Bu hafta için 7 günlük (Pazartesi–Pazar) kişiselleştirilmiş bir günlük rutin planı oluştur. 
Her gün için:
- Sabah rutini, öğünler, egzersiz, sosyal aktiviteler, uyku gibi eventleri saatlik olarak planla
- Kişinin hedeflerine, alerjilerine ve geçmiş verilerine göre özelleştir
- Haftanın geçen günleri için gerçek verilere bakarak "done" durumu ver
- Bugün ve sonrası için "pending" durumu ver
- Cumartesi/Pazar genellikle daha sakin olabilir, ama kişiye göre planla

YANIT FORMATI: Aşağıdaki JSON dizisini döndür. Başka hiçbir şey yazma:

[
  {
    "dayName": "Pzt",
    "dayFull": "Pazartesi",
    "status": "done",
    "workoutDone": true,
    "meals": 3,
    "water": 2.4,
    "exercises": [
      {"name": "Şınav", "sets": "3×15", "done": true}
    ],
    "mealList": [
      {"time": "08:00", "name": "Kahvaltı", "desc": "Yulaf ezmesi", "emoji": "assets/icons/ic_meal_breakfast.png", "kcal": 350}
    ],
    "notes": "Bugün planına çok sadık kaldın, harika!",
    "schedule": [
      {"hour": "07:00", "title": "Sabah Egzersizi", "subtitle": "Şınav · Squat", "emoji": "assets/icons/ic_routine_workout.png", "type": "workout"},
      {"hour": "08:00", "title": "Kahvaltı", "subtitle": "Yulaf ezmesi — 350 kcal", "emoji": "assets/icons/ic_meal_breakfast.png", "type": "meal"}
    ]
  }
]

Geçerli emoji değerleri (assets path): 
- Egzersiz: "assets/icons/ic_routine_workout.png"
- Yürüyüş: "assets/icons/ic_routine_walking.png"  
- Uyku: "assets/icons/ic_routine_sleep.png"
- Kahvaltı: "assets/icons/ic_meal_breakfast.png"
- Öğle/Akşam yemeği: "assets/icons/ic_meal_protein.png"
- Salata: "assets/icons/ic_meal_salad.png"
- Çorba: "assets/icons/ic_meal_hot.png"
- Toplantı/Ofis: null (emoji kullanma, sadece başlık yaz)
`;

    const apiKey = (Deno.env.get('GEMINI_API_KEY') ?? '').trim();
    const genAI = new GoogleGenerativeAI(apiKey);
    
    let text = '';
    try {
      const model = genAI.getGenerativeModel({ model: 'gemini-2.5-flash' });
      const result = await model.generateContent(systemPrompt);
      text = result.response.text().trim();
    } catch (modelErr: any) {
      console.warn('gemini-2.5-flash failed, falling back to gemini-2.0-flash-lite', modelErr);
      const fallbackModel = genAI.getGenerativeModel({ model: 'gemini-2.0-flash-lite' });
      const result = await fallbackModel.generateContent(systemPrompt);
      text = result.response.text().trim();
    }

    // JSON array temizleme
    const jsonMatch = text.match(/\[[\s\S]*\]/);
    if (!jsonMatch) throw new Error('AI geçerli JSON üretmedi. Yanıt: ' + text.substring(0, 200));
    const planJson = JSON.parse(jsonMatch[0]);

    // Supabase'e kaydet (upsert)
    await supabaseClient
      .from('routine_plans')
      .upsert({
        user_id: user.id,
        week_start: weekStartStr,
        plan_json: planJson,
      }, { onConflict: 'user_id,week_start' });

    return new Response(JSON.stringify({ plan: JSON.stringify(planJson) }), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });

  } catch (err) {
    console.error('Hata:', err);
    return new Response(JSON.stringify({ error: String(err) }), {
      status: 400,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});