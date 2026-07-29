-- Haftalık AI rutini kaydetmek için tablo
CREATE TABLE IF NOT EXISTS public.routine_plans (
    id UUID DEFAULT uuid_generate_v4() PRIMARY KEY,
    user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE,
    week_start DATE NOT NULL,
    plan_json JSONB NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT timezone('utc'::text, now()) NOT NULL,
    UNIQUE(user_id, week_start)
);

ALTER TABLE public.routine_plans ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Users can insert their own routine plans"
ON public.routine_plans FOR INSERT
WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can view their own routine plans"
ON public.routine_plans FOR SELECT
USING (auth.uid() = user_id);

CREATE POLICY "Users can update their own routine plans"
ON public.routine_plans FOR UPDATE
USING (auth.uid() = user_id);
