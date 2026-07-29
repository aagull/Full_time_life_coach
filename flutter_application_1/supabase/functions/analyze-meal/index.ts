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
    const { image_base64, description, meal_type } = await req.json()

    // Supabase İstemcisi
    const supabaseClient = createClient(
      Deno.env.get('SUPABASE_URL') ?? '',
      Deno.env.get('SUPABASE_ANON_KEY') ?? '',
      { global: { headers: { Authorization: req.headers.get('Authorization')! } } }
    )

    // Kullanıcı Doğrulama
    const { data: { user }, error: userError } = await supabaseClient.auth.getUser()
    if (userError || !user) throw new Error('Kullanıcı doğrulanamadı!')

    const apiKey = (Deno.env.get('GEMINI_API_KEY') ?? '').trim()
    if (!apiKey) throw new Error("GEMINI_API_KEY bulunamadı!")

    const genAI = new GoogleGenerativeAI(apiKey)
    const model = genAI.getGenerativeModel({ model: "gemini-2.5-flash" })

    const analysisPrompt = `Sen bir beslenme uzmanı yapay zekasın. Verilen yemek bilgisini analiz et ve besin değerlerini tahmin et.

GÖREV: Aşağıdaki yemeğin besin değerlerini JSON formatında döndür.

ÖNEMLİ: SADECE JSON döndür, başka bir şey yazma. Markdown kullanma.

FORMAT:
{
  "meal_name": "Yemeğin kısa Türkçe adı",
  "description": "Yemeğin kısa açıklaması",
  "calories": 0,
  "protein_g": 0,
  "carbs_g": 0,
  "fat_g": 0,
  "fiber_g": 0,
  "sugar_g": 0,
  "sodium_mg": 0
}

Değerler gerçekçi ve ortalama porsiyon boyutuna göre olmalı.`

    let result;

    if (image_base64) {
      // Fotoğraf analizi
      const imagePart = {
        inlineData: {
          data: image_base64,
          mimeType: "image/jpeg"
        }
      };
      result = await model.generateContent([
        analysisPrompt + "\n\nYUKARIDAKİ FOTOĞRAFI ANALİZ ET:",
        imagePart
      ]);
    } else if (description) {
      // Metin/Sesli anlatım analizi
      result = await model.generateContent(
        analysisPrompt + `\n\nKULLANICININ ANLATTIKLARI: "${description}"`
      );
    } else {
      throw new Error("Fotoğraf veya açıklama gerekli!");
    }

    let aiResponse = result.response.text().trim();
    
    // JSON temizleme
    if (aiResponse.startsWith('```json')) aiResponse = aiResponse.substring(7);
    else if (aiResponse.startsWith('```')) aiResponse = aiResponse.substring(3);
    if (aiResponse.endsWith('```')) aiResponse = aiResponse.substring(0, aiResponse.length - 3);
    aiResponse = aiResponse.trim();

    const analysis = JSON.parse(aiResponse);

    return new Response(JSON.stringify({ 
      success: true, 
      analysis
    }), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      status: 200,
    })

  } catch (error) {
    console.error("Analyze Meal Error:", error);
    return new Response(JSON.stringify({ error: error.message }), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      status: 400,
    })
  }
})
