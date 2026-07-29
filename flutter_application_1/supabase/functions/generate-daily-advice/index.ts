import { serve } from "https://deno.land/std@0.168.0/http/server.ts"
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2'
import { GoogleGenerativeAI } from 'npm:@google/generative-ai'

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
}

serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders })
  }

  try {
    const supabaseClient = createClient(
      Deno.env.get('SUPABASE_URL') ?? '',
      Deno.env.get('SUPABASE_ANON_KEY') ?? '',
      { global: { headers: { Authorization: req.headers.get('Authorization')! } } }
    )

    const { data: { user }, error: userError } = await supabaseClient.auth.getUser()
    if (userError || !user) throw new Error('Kullanıcı doğrulanamadı!')

    const apiKey = (Deno.env.get('GEMINI_API_KEY') ?? '').trim()
    if (!apiKey) throw new Error("GEMINI_API_KEY bulunamadı!")

    // 1. Profil ve fiziksel hedefleri çek
    const { data: profile } = await supabaseClient.from('profiles').select('*').eq('id', user.id).single();
    const { data: physList } = await supabaseClient.from('physical_info').select('*').eq('user_id', user.id).order('created_at', { ascending: false }).limit(1);
    const phys = physList?.[0] || {};

    // 2. Bugünkü su verisini çek
    const today = new Date().toISOString().split('T')[0];
    const { data: waterData } = await supabaseClient.from('water_tracking').select('*').eq('user_id', user.id).eq('date', today).single();
    
    // 3. Bugünkü öğünleri çek
    const { data: todayMeals } = await supabaseClient.from('meals').select('meal_name, total_calories').eq('user_id', user.id).eq('date', today);

    // Prompt hazırlığı
    const name = profile?.first_name || 'Kullanıcı';
    const goal = phys.goal || 'Sağlıklı yaşamak';
    const weight = phys.weight_kg || 'Bilinmiyor';
    const waterMl = waterData?.water_ml || 0;
    const waterGoal = waterData?.goal_ml || 4000;
    const mealsText = todayMeals && todayMeals.length > 0 
      ? todayMeals.map((m: any) => `- ${m.meal_name} (${m.total_calories} kcal)`).join('\n')
      : 'Henüz öğün girilmemiş.';

    const systemPrompt = `Sen bir beslenme ve yaşam tarzı koçusun. Kullanıcının günlük verilerini analiz edip ona 3-4 cümlelik samimi, motive edici bir değerlendirme yapacaksın.

KULLANICI BİLGİLERİ:
- İsim: ${name}
- Kilo: ${weight} kg
- Hedef: ${goal}

BUGÜNKÜ DURUM:
Öğünler:
${mealsText}

Su Tüketimi: ${waterMl} ml (Hedef: ${waterGoal} ml)

GÖREV:
- Kullanıcıya ismiyle hitap et.
- Bugünkü öğünlerini ve su tüketimini göz önünde bulundurarak iyi yaptığı şeyleri öv.
- Eksik kaldığı veya düzeltmesi gereken bir şey varsa motive edici bir şekilde uyar (Örn: Suyu az içtiyse suyu artırmasını söyle, öğünü çok azsa veya çok fazlaysa hedefine göre yorum yap).
- 3 veya 4 cümleyi geçme. Kesinlikle markdown, yıldız (*) veya liste kullanma, düz metin paragrafı olsun.`;

    const genAI = new GoogleGenerativeAI(apiKey)
    const model = genAI.getGenerativeModel({ model: "gemini-2.5-flash" })

    const result = await model.generateContent(systemPrompt);
    const advice = result.response.text().trim();

    return new Response(JSON.stringify({ 
      success: true, 
      advice
    }), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      status: 200,
    })

  } catch (error) {
    console.error("Daily Advice Error:", error);
    return new Response(JSON.stringify({ error: error.message }), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      status: 400,
    })
  }
})
