-- Learn2Agent Initial Schema
-- Migration: 001_initial_schema.sql

-- profiles: User learning profiles (linked to Supabase auth)
CREATE TABLE profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  github_username TEXT,
  display_name TEXT,
  self_reported_level TEXT DEFAULT 'junior',
  created_at TIMESTAMPTZ DEFAULT NOW(),
  updated_at TIMESTAMPTZ DEFAULT NOW(),
  calibration_complete BOOLEAN DEFAULT FALSE,
  metadata JSONB DEFAULT '{}'
);

-- concepts: Knowledge graph of concepts
CREATE TABLE concepts (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name TEXT UNIQUE NOT NULL,
  category TEXT NOT NULL,
  description TEXT,
  prerequisites TEXT[] DEFAULT '{}',
  difficulty INTEGER DEFAULT 1,
  teaching_content TEXT,
  assessment_questions JSONB DEFAULT '[]'
);

-- learning_progress: User's progress on each concept
CREATE TABLE learning_progress (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  profile_id UUID REFERENCES profiles(id) ON DELETE CASCADE,
  concept_id UUID REFERENCES concepts(id) ON DELETE CASCADE,
  status TEXT DEFAULT 'unknown', -- unknown, learning, learned
  attempts INTEGER DEFAULT 0,
  last_assessed TIMESTAMPTZ,
  last_correct TIMESTAMPTZ,
  notes TEXT,
  UNIQUE(profile_id, concept_id)
);

-- competencies: User's 5 core competencies
CREATE TABLE competencies (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  profile_id UUID REFERENCES profiles(id) ON DELETE CASCADE UNIQUE,
  clear_articulation INTEGER DEFAULT 0,
  plan_review INTEGER DEFAULT 0,
  implementation_comprehension INTEGER DEFAULT 0,
  verification INTEGER DEFAULT 0,
  tradeoff_reasoning INTEGER DEFAULT 0,
  updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Row Level Security (RLS)
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE learning_progress ENABLE ROW LEVEL SECURITY;
ALTER TABLE competencies ENABLE ROW LEVEL SECURITY;

-- Users can only access their own data
CREATE POLICY "Users can view own profile" ON profiles
  FOR SELECT USING (auth.uid() = id);
CREATE POLICY "Users can update own profile" ON profiles
  FOR UPDATE USING (auth.uid() = id);
CREATE POLICY "Users can insert own profile" ON profiles
  FOR INSERT WITH CHECK (auth.uid() = id);

CREATE POLICY "Users can view own progress" ON learning_progress
  FOR SELECT USING (profile_id = auth.uid());
CREATE POLICY "Users can insert own progress" ON learning_progress
  FOR INSERT WITH CHECK (profile_id = auth.uid());
CREATE POLICY "Users can update own progress" ON learning_progress
  FOR UPDATE USING (profile_id = auth.uid());
CREATE POLICY "Users can delete own progress" ON learning_progress
  FOR DELETE USING (profile_id = auth.uid());

CREATE POLICY "Users can view own competencies" ON competencies
  FOR SELECT USING (profile_id = auth.uid());
CREATE POLICY "Users can insert own competencies" ON competencies
  FOR INSERT WITH CHECK (profile_id = auth.uid());
CREATE POLICY "Users can update own competencies" ON competencies
  FOR UPDATE USING (profile_id = auth.uid());

-- Anyone can read concepts (public knowledge base)
ALTER TABLE concepts ENABLE ROW LEVEL SECURITY;
CREATE POLICY "Concepts are public" ON concepts FOR SELECT TO PUBLIC USING (true);

-- Create indexes for performance
CREATE INDEX idx_progress_profile ON learning_progress(profile_id);
CREATE INDEX idx_progress_status ON learning_progress(status);
CREATE INDEX idx_concepts_category ON concepts(category);
CREATE INDEX idx_concepts_name ON concepts(name);

-- Function to create profile on user signup
CREATE OR REPLACE FUNCTION handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO profiles (id, github_username, display_name)
  VALUES (
    NEW.id,
    NEW.raw_user_meta_data->>'user_name',
    NEW.raw_user_meta_data->>'full_name'
  );

  INSERT INTO competencies (profile_id)
  VALUES (NEW.id);

  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Trigger on auth.users insert
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION handle_new_user();

-- Function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger for profiles updated_at
CREATE TRIGGER profiles_updated_at
  BEFORE UPDATE ON profiles
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

-- Trigger for competencies updated_at
CREATE TRIGGER competencies_updated_at
  BEFORE UPDATE ON competencies
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();
