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

    const { voiceText } = await req.json();
    if (!voiceText) throw new Error('voiceText boş olamaz');

    const apiKey = (Deno.env.get('GEMINI_API_KEY') ?? '').trim();
    const genAI = new GoogleGenerativeAI(apiKey);

    const prompt = `
Kullanıcı şöyle bir sesli komut verdi: "${voiceText}"

Bu komuttan aşağıdaki bilgileri çıkar ve SADECE JSON döndür. Türkçe günler kullan.
Geçerli günler: Pzt (Pazartesi), Sal (Salı), Çar (Çarşamba), Per (Perşembe), Cum (Cuma), Cmt (Cumartesi), Paz (Pazar)

{
  "day": "Sal",          // Kısa gün adı
  "dayFull": "Salı",     // Uzun gün adı  
  "hour": "15:00",       // HH:MM formatında
  "title": "Toplantı",   // Kısa başlık
  "subtitle": "Detay",   // Varsa detay, yoksa null
  "type": "event"        // her zaman "event"
}

Eğer net bir gün/saat çıkaramazsan: {"error": "Anlaşılamadı"}
SADECE JSON yaz, başka hiçbir şey yazma.
`;

    let text = '';
    try {
      const model = genAI.getGenerativeModel({ model: 'gemini-2.5-flash' });
      const result = await model.generateContent(prompt);
      text = result.response.text().trim();
    } catch (modelErr: any) {
      console.warn('gemini-2.5-flash failed, falling back to gemini-1.5-flash', modelErr);
      const fallbackModel = genAI.getGenerativeModel({ model: 'gemini-2.0-flash-lite' });
      const result = await fallbackModel.generateContent(prompt);
      text = result.response.text().trim();
    }

    // JSON temizleme
    const jsonMatch = text.match(/\{[\s\S]*\}/);
    if (!jsonMatch) throw new Error('AI geçerli JSON üretmedi');

    const parsed = JSON.parse(jsonMatch[0]);

    return new Response(JSON.stringify(parsed), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  } catch (err) {
    return new Response(JSON.stringify({ error: String(err) }), {
      status: 400,
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
    });
  }
});
