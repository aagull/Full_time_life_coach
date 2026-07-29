-- Su takibi için tablo
CREATE TABLE IF NOT EXISTS public.water_tracking (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    date DATE NOT NULL,
    water_ml INTEGER DEFAULT 0,
    goal_ml INTEGER DEFAULT 4000,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    UNIQUE(user_id, date)
);

-- RLS (Row Level Security) ayarları
ALTER TABLE public.water_tracking ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can insert their own water tracking" 
ON public.water_tracking FOR INSERT 
WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can view their own water tracking" 
ON public.water_tracking FOR SELECT 
USING (auth.uid() = user_id);

CREATE POLICY "Users can update their own water tracking" 
ON public.water_tracking FOR UPDATE 
USING (auth.uid() = user_id);
