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
    const { targetWeek } = await req.json()

    // Supabase İstemcisi
    const supabaseClient = createClient(
      Deno.env.get('SUPABASE_URL') ?? '',
      Deno.env.get('SUPABASE_ANON_KEY') ?? '',
      { global: { headers: { Authorization: req.headers.get('Authorization')! } } }
    )

    // Kullanıcı Doğrulama
    const { data: { user }, error: userError } = await supabaseClient.auth.getUser()
    if (userError || !user) throw new Error('Kullanıcı doğrulanamadı!')

    // Veritabanından Örnek Veri Çekimi
    const { data: profile } = await supabaseClient.from('profiles').select('*').eq('id', user.id).single()
    const { data: goals } = await supabaseClient.from('user_goals').select('*').eq('user_id', user.id)

    // Gemini için Gelişmiş Prompt
    const systemPrompt = `
      Sen profesyonel bir yapay zeka sağlık, fitness ve yaşam koçusun.
      Kullanıcının profili: Boy ${profile?.height_cm}cm, Kilo ${profile?.weight_kg}kg.
      Kullanıcının hedefleri: ${JSON.stringify(goals)}.
      Bu verilere dayanarak kullanıcının boş vakitlerine uygun, 7 günlük ve saat saat detaylandırılmış bir beslenme/antrenman rutini oluştur. 
      Lütfen günün sonuna o güne özel motive edici ve dikkat edilmesi gereken bir 'AI Notu' ekle.
      Yanıtını kolayca uygulamada gösterebilmem için temiz bir formatta ver.
    `

    // Gemini API Bağlantısı ve İstek Atma
    // Şifreyi alıyoruz ve başındaki/sonundaki görünmez boşlukları (.trim) siliyoruz.
    const apiKey = (Deno.env.get('GEMINI_API_KEY') ?? '').trim();

    // Şifre kasadan hiç gelmiyorsa Google'a gitmeden önce biz hata fırlatıyoruz!
    if (!apiKey) {
      throw new Error("KRİTİK HATA: Supabase Secrets içinden GEMINI_API_KEY okunamadı! Kasa boş.");
    }

    const genAI = new GoogleGenerativeAI(apiKey);
    const model = genAI.getGenerativeModel({ model: "gemini-2.5-flash" });

    const result = await model.generateContent(systemPrompt);
    const aiResponse = result.response.text();

    // Sonucu Flutter'a Gönderme
    return new Response(JSON.stringify({ success: true, plan: aiResponse }), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      status: 200,
    })

  } catch (error) {
    return new Response(JSON.stringify({ error: error.message }), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      status: 400,
    })
  }
})