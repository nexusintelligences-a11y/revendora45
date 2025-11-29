-- =====================================================
-- GAMIFICATION SYSTEM - COMPLETE DATABASE SETUP
-- UP Vendas Platform
-- =====================================================

-- Enable UUID extension if not exists
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- =====================================================
-- 1. EXTEND RESELLERS TABLE WITH GAMIFICATION FIELDS
-- =====================================================

ALTER TABLE resellers 
ADD COLUMN IF NOT EXISTS xp INTEGER DEFAULT 0,
ADD COLUMN IF NOT EXISTS level INTEGER DEFAULT 1,
ADD COLUMN IF NOT EXISTS current_streak INTEGER DEFAULT 0,
ADD COLUMN IF NOT EXISTS longest_streak INTEGER DEFAULT 0,
ADD COLUMN IF NOT EXISTS last_activity_date TIMESTAMP WITH TIME ZONE,
ADD COLUMN IF NOT EXISTS league_id UUID,
ADD COLUMN IF NOT EXISTS league_points INTEGER DEFAULT 0,
ADD COLUMN IF NOT EXISTS total_sales_amount DECIMAL DEFAULT 0,
ADD COLUMN IF NOT EXISTS total_orders INTEGER DEFAULT 0,
ADD COLUMN IF NOT EXISTS total_customers INTEGER DEFAULT 0,
ADD COLUMN IF NOT EXISTS avatar_url TEXT;

-- =====================================================
-- 2. GAMIFICATION LEVELS TABLE
-- =====================================================

CREATE TABLE IF NOT EXISTS gamification_levels (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  company_id UUID,
  level INTEGER NOT NULL,
  name VARCHAR(100) NOT NULL,
  xp_required INTEGER NOT NULL,
  badge_icon VARCHAR(255),
  color VARCHAR(20) DEFAULT '#8B5CF6',
  reward_enabled BOOLEAN DEFAULT FALSE,
  reward_type VARCHAR(50),
  reward_value JSONB,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(company_id, level)
);

-- Insert default levels
INSERT INTO gamification_levels (company_id, level, name, xp_required, badge_icon, color) VALUES
  (NULL, 1, 'Iniciante', 0, '🌱', '#9CA3AF'),
  (NULL, 2, 'Aprendiz', 100, '📚', '#60A5FA'),
  (NULL, 3, 'Vendedor', 300, '🛍️', '#34D399'),
  (NULL, 4, 'Experiente', 600, '⭐', '#FBBF24'),
  (NULL, 5, 'Profissional', 1000, '💎', '#A78BFA'),
  (NULL, 6, 'Expert', 1500, '🏆', '#F472B6'),
  (NULL, 7, 'Mestre', 2500, '👑', '#F59E0B'),
  (NULL, 8, 'Grão-Mestre', 4000, '🌟', '#EF4444'),
  (NULL, 9, 'Lenda', 6000, '🔥', '#DC2626'),
  (NULL, 10, 'Imortal', 10000, '💫', '#7C3AED')
ON CONFLICT DO NOTHING;

-- =====================================================
-- 3. GAMIFICATION BADGES TABLE
-- =====================================================

CREATE TABLE IF NOT EXISTS gamification_badges (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  company_id UUID,
  name VARCHAR(100) NOT NULL,
  description TEXT,
  icon VARCHAR(255) NOT NULL,
  category VARCHAR(50) NOT NULL CHECK (category IN ('sales', 'streak', 'customers', 'referrals', 'ranking', 'special')),
  criteria_type VARCHAR(50) NOT NULL,
  criteria_value INTEGER NOT NULL,
  rarity VARCHAR(20) DEFAULT 'common' CHECK (rarity IN ('common', 'rare', 'epic', 'legendary')),
  xp_bonus INTEGER DEFAULT 0,
  reward_enabled BOOLEAN DEFAULT FALSE,
  reward_type VARCHAR(50),
  reward_value JSONB,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Insert default badges
INSERT INTO gamification_badges (company_id, name, description, icon, category, criteria_type, criteria_value, rarity, xp_bonus) VALUES
  (NULL, 'Primeira Venda', 'Realizou a primeira venda', '🎯', 'sales', 'sales_count', 1, 'common', 50),
  (NULL, 'Vendedor Iniciante', 'Completou 10 vendas', '🛒', 'sales', 'sales_count', 10, 'common', 100),
  (NULL, 'Vendedor Bronze', 'Completou 50 vendas', '🥉', 'sales', 'sales_count', 50, 'rare', 200),
  (NULL, 'Vendedor Prata', 'Completou 100 vendas', '🥈', 'sales', 'sales_count', 100, 'rare', 300),
  (NULL, 'Vendedor Ouro', 'Completou 500 vendas', '🥇', 'sales', 'sales_count', 500, 'epic', 500),
  (NULL, 'Vendedor Diamante', 'Completou 1000 vendas', '💎', 'sales', 'sales_count', 1000, 'legendary', 1000),
  (NULL, 'R$ 1.000 em Vendas', 'Atingiu R$ 1.000 em vendas totais', '💰', 'sales', 'sales_amount', 1000, 'common', 100),
  (NULL, 'R$ 10.000 em Vendas', 'Atingiu R$ 10.000 em vendas totais', '💵', 'sales', 'sales_amount', 10000, 'rare', 300),
  (NULL, 'R$ 50.000 em Vendas', 'Atingiu R$ 50.000 em vendas totais', '💸', 'sales', 'sales_amount', 50000, 'epic', 500),
  (NULL, 'R$ 100.000 em Vendas', 'Atingiu R$ 100.000 em vendas totais', '🤑', 'sales', 'sales_amount', 100000, 'legendary', 1000),
  (NULL, 'Sequência de 7 Dias', 'Manteve vendas por 7 dias consecutivos', '🔥', 'streak', 'streak', 7, 'common', 100),
  (NULL, 'Sequência de 30 Dias', 'Manteve vendas por 30 dias consecutivos', '🔥🔥', 'streak', 'streak', 30, 'rare', 300),
  (NULL, 'Sequência de 100 Dias', 'Manteve vendas por 100 dias consecutivos', '🔥🔥🔥', 'streak', 'streak', 100, 'epic', 500),
  (NULL, 'Sequência de 365 Dias', 'Manteve vendas por 365 dias consecutivos', '🌟', 'streak', 'streak', 365, 'legendary', 1000),
  (NULL, 'Primeiro Cliente', 'Conquistou o primeiro cliente', '👤', 'customers', 'customers', 1, 'common', 50),
  (NULL, '10 Clientes', 'Conquistou 10 clientes', '👥', 'customers', 'customers', 10, 'common', 100),
  (NULL, '50 Clientes', 'Conquistou 50 clientes', '🎯', 'customers', 'customers', 50, 'rare', 200),
  (NULL, '100 Clientes', 'Conquistou 100 clientes', '🏆', 'customers', 'customers', 100, 'epic', 400),
  (NULL, 'Top 10 Semanal', 'Ficou entre os 10 melhores da semana', '🏅', 'ranking', 'weekly_top', 10, 'rare', 150),
  (NULL, 'Top 3 Semanal', 'Ficou entre os 3 melhores da semana', '🥉', 'ranking', 'weekly_top', 3, 'epic', 300),
  (NULL, 'Campeão Semanal', 'Ficou em 1º lugar no ranking semanal', '🏆', 'ranking', 'weekly_top', 1, 'legendary', 500),
  (NULL, 'Top 10 Mensal', 'Ficou entre os 10 melhores do mês', '⭐', 'ranking', 'monthly_top', 10, 'rare', 200),
  (NULL, 'Campeão Mensal', 'Ficou em 1º lugar no ranking mensal', '👑', 'ranking', 'monthly_top', 1, 'legendary', 1000)
ON CONFLICT DO NOTHING;

-- =====================================================
-- 4. RESELLER BADGES (EARNED BADGES)
-- =====================================================

CREATE TABLE IF NOT EXISTS reseller_badges (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  reseller_id UUID NOT NULL REFERENCES resellers(id) ON DELETE CASCADE,
  badge_id UUID NOT NULL REFERENCES gamification_badges(id) ON DELETE CASCADE,
  earned_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(reseller_id, badge_id)
);

CREATE INDEX IF NOT EXISTS idx_reseller_badges_reseller ON reseller_badges(reseller_id);
CREATE INDEX IF NOT EXISTS idx_reseller_badges_badge ON reseller_badges(badge_id);

-- =====================================================
-- 5. GAMIFICATION LEAGUES TABLE
-- =====================================================

CREATE TABLE IF NOT EXISTS gamification_leagues (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  company_id UUID,
  name VARCHAR(100) NOT NULL,
  tier INTEGER NOT NULL,
  icon VARCHAR(50) NOT NULL,
  color VARCHAR(20) NOT NULL,
  max_members INTEGER DEFAULT 30,
  promotion_slots INTEGER DEFAULT 10,
  demotion_slots INTEGER DEFAULT 10,
  start_date TIMESTAMP WITH TIME ZONE,
  end_date TIMESTAMP WITH TIME ZONE,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(company_id, tier)
);

-- Insert default leagues
INSERT INTO gamification_leagues (company_id, name, tier, icon, color) VALUES
  (NULL, 'Bronze', 1, '🥉', '#CD7F32'),
  (NULL, 'Prata', 2, '🥈', '#C0C0C0'),
  (NULL, 'Ouro', 3, '🥇', '#FFD700'),
  (NULL, 'Platina', 4, '💎', '#E5E4E2'),
  (NULL, 'Diamante', 5, '💠', '#B9F2FF'),
  (NULL, 'Mestre', 6, '👑', '#9B59B6'),
  (NULL, 'Lenda', 7, '⭐', '#FF6B6B')
ON CONFLICT DO NOTHING;

-- Add foreign key to resellers for league
ALTER TABLE resellers
ADD CONSTRAINT fk_reseller_league 
FOREIGN KEY (league_id) 
REFERENCES gamification_leagues(id) 
ON DELETE SET NULL;

-- =====================================================
-- 6. GAMIFICATION CHALLENGES TABLE
-- =====================================================

CREATE TABLE IF NOT EXISTS gamification_challenges (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  company_id UUID,
  name VARCHAR(200) NOT NULL,
  description TEXT,
  icon VARCHAR(255),
  type VARCHAR(20) NOT NULL CHECK (type IN ('daily', 'weekly', 'monthly', 'special')),
  frequency VARCHAR(20) NOT NULL CHECK (frequency IN ('one_time', 'recurring')),
  criteria_type VARCHAR(50) NOT NULL,
  criteria_value INTEGER NOT NULL,
  xp_reward INTEGER NOT NULL DEFAULT 0,
  reward_enabled BOOLEAN DEFAULT FALSE,
  reward_type VARCHAR(50),
  reward_value JSONB,
  start_date TIMESTAMP WITH TIME ZONE,
  end_date TIMESTAMP WITH TIME ZONE,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Insert default challenges
INSERT INTO gamification_challenges (company_id, name, description, icon, type, frequency, criteria_type, criteria_value, xp_reward) VALUES
  (NULL, 'Venda do Dia', 'Faça pelo menos 1 venda hoje', '🎯', 'daily', 'recurring', 'daily_sales', 1, 20),
  (NULL, 'Vendedor Ativo', 'Faça 3 vendas hoje', '⚡', 'daily', 'recurring', 'daily_sales', 3, 50),
  (NULL, 'Super Vendedor', 'Faça 5 vendas hoje', '🚀', 'daily', 'recurring', 'daily_sales', 5, 100),
  (NULL, 'Meta Semanal Bronze', 'Faça 10 vendas esta semana', '🥉', 'weekly', 'recurring', 'weekly_sales', 10, 150),
  (NULL, 'Meta Semanal Prata', 'Faça 25 vendas esta semana', '🥈', 'weekly', 'recurring', 'weekly_sales', 25, 300),
  (NULL, 'Meta Semanal Ouro', 'Faça 50 vendas esta semana', '🥇', 'weekly', 'recurring', 'weekly_sales', 50, 500),
  (NULL, 'Novo Cliente', 'Conquiste 1 novo cliente hoje', '👤', 'daily', 'recurring', 'new_customers', 1, 30),
  (NULL, 'Caçador de Clientes', 'Conquiste 5 novos clientes esta semana', '🎯', 'weekly', 'recurring', 'new_customers', 5, 200),
  (NULL, 'Vendas de R$ 500', 'Atinja R$ 500 em vendas hoje', '💰', 'daily', 'recurring', 'daily_amount', 500, 100),
  (NULL, 'Vendas de R$ 2.000', 'Atinja R$ 2.000 em vendas esta semana', '💵', 'weekly', 'recurring', 'weekly_amount', 2000, 300),
  (NULL, 'Meta Mensal', 'Faça 100 vendas este mês', '🏆', 'monthly', 'recurring', 'monthly_sales', 100, 1000),
  (NULL, 'Faturamento Mensal R$ 10.000', 'Atinja R$ 10.000 em vendas este mês', '🤑', 'monthly', 'recurring', 'monthly_amount', 10000, 1500)
ON CONFLICT DO NOTHING;

-- =====================================================
-- 7. RESELLER CHALLENGES (CHALLENGE PROGRESS)
-- =====================================================

CREATE TABLE IF NOT EXISTS reseller_challenges (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  reseller_id UUID NOT NULL REFERENCES resellers(id) ON DELETE CASCADE,
  challenge_id UUID NOT NULL REFERENCES gamification_challenges(id) ON DELETE CASCADE,
  progress INTEGER DEFAULT 0,
  is_completed BOOLEAN DEFAULT FALSE,
  completed_at TIMESTAMP WITH TIME ZONE,
  period_start TIMESTAMP WITH TIME ZONE NOT NULL,
  period_end TIMESTAMP WITH TIME ZONE NOT NULL,
  started_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(reseller_id, challenge_id, period_start)
);

CREATE INDEX IF NOT EXISTS idx_reseller_challenges_reseller ON reseller_challenges(reseller_id);
CREATE INDEX IF NOT EXISTS idx_reseller_challenges_challenge ON reseller_challenges(challenge_id);
CREATE INDEX IF NOT EXISTS idx_reseller_challenges_completed ON reseller_challenges(is_completed);

-- =====================================================
-- 8. GAMIFICATION REWARDS TABLE
-- =====================================================

CREATE TABLE IF NOT EXISTS gamification_rewards (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  company_id UUID,
  name VARCHAR(200) NOT NULL,
  description TEXT,
  type VARCHAR(50) NOT NULL CHECK (type IN ('discount', 'product', 'voucher', 'gift', 'access', 'other')),
  value JSONB NOT NULL,
  image_url TEXT,
  has_stock BOOLEAN DEFAULT FALSE,
  stock_quantity INTEGER DEFAULT 0,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- =====================================================
-- 9. RESELLER REWARDS (EARNED REWARDS)
-- =====================================================

CREATE TABLE IF NOT EXISTS reseller_rewards (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  reseller_id UUID NOT NULL REFERENCES resellers(id) ON DELETE CASCADE,
  reward_id UUID NOT NULL REFERENCES gamification_rewards(id) ON DELETE CASCADE,
  status VARCHAR(20) DEFAULT 'available' CHECK (status IN ('available', 'redeemed', 'approved', 'delivered', 'cancelled')),
  source VARCHAR(50) NOT NULL,
  source_id UUID,
  earned_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  redeemed_at TIMESTAMP WITH TIME ZONE,
  delivered_at TIMESTAMP WITH TIME ZONE
);

CREATE INDEX IF NOT EXISTS idx_reseller_rewards_reseller ON reseller_rewards(reseller_id);
CREATE INDEX IF NOT EXISTS idx_reseller_rewards_status ON reseller_rewards(status);

-- =====================================================
-- 10. GAMIFICATION ACTIVITIES (FEED)
-- =====================================================

CREATE TABLE IF NOT EXISTS gamification_activities (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  reseller_id UUID NOT NULL REFERENCES resellers(id) ON DELETE CASCADE,
  type VARCHAR(50) NOT NULL CHECK (type IN ('badge_earned', 'level_up', 'challenge_completed', 'streak_milestone', 'ranking_position', 'sale_milestone', 'referral', 'reward_earned')),
  title VARCHAR(200) NOT NULL,
  description TEXT,
  icon VARCHAR(255),
  metadata JSONB,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_gamification_activities_reseller ON gamification_activities(reseller_id);
CREATE INDEX IF NOT EXISTS idx_gamification_activities_created ON gamification_activities(created_at DESC);

-- =====================================================
-- 11. GAMIFICATION CONFIG TABLE
-- =====================================================

CREATE TABLE IF NOT EXISTS gamification_config (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  company_id UUID UNIQUE,
  gamification_enabled BOOLEAN DEFAULT TRUE,
  rewards_enabled BOOLEAN DEFAULT FALSE,
  leagues_enabled BOOLEAN DEFAULT TRUE,
  challenges_enabled BOOLEAN DEFAULT TRUE,
  badges_enabled BOOLEAN DEFAULT TRUE,
  xp_per_sale DECIMAL DEFAULT 10,
  xp_new_customer_bonus INTEGER DEFAULT 30,
  streak_bonus_7_days DECIMAL DEFAULT 0.1,
  streak_bonus_30_days DECIMAL DEFAULT 0.15,
  level_rewards JSONB DEFAULT '{}',
  ranking_rewards JSONB DEFAULT '{}',
  badge_rewards JSONB DEFAULT '{}',
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Insert default config
INSERT INTO gamification_config (company_id, gamification_enabled, rewards_enabled) 
VALUES (NULL, TRUE, FALSE)
ON CONFLICT DO NOTHING;

-- =====================================================
-- 12. INDEXES FOR PERFORMANCE
-- =====================================================

CREATE INDEX IF NOT EXISTS idx_resellers_xp ON resellers(xp DESC);
CREATE INDEX IF NOT EXISTS idx_resellers_level ON resellers(level);
CREATE INDEX IF NOT EXISTS idx_resellers_league ON resellers(league_id);
CREATE INDEX IF NOT EXISTS idx_resellers_league_points ON resellers(league_points DESC);
CREATE INDEX IF NOT EXISTS idx_resellers_streak ON resellers(current_streak DESC);

-- =====================================================
-- 13. ROW LEVEL SECURITY POLICIES
-- =====================================================

ALTER TABLE gamification_levels ENABLE ROW LEVEL SECURITY;
ALTER TABLE gamification_badges ENABLE ROW LEVEL SECURITY;
ALTER TABLE reseller_badges ENABLE ROW LEVEL SECURITY;
ALTER TABLE gamification_leagues ENABLE ROW LEVEL SECURITY;
ALTER TABLE gamification_challenges ENABLE ROW LEVEL SECURITY;
ALTER TABLE reseller_challenges ENABLE ROW LEVEL SECURITY;
ALTER TABLE gamification_rewards ENABLE ROW LEVEL SECURITY;
ALTER TABLE reseller_rewards ENABLE ROW LEVEL SECURITY;
ALTER TABLE gamification_activities ENABLE ROW LEVEL SECURITY;
ALTER TABLE gamification_config ENABLE ROW LEVEL SECURITY;

-- Allow public read access to default configurations
CREATE POLICY "Allow public read for levels" ON gamification_levels FOR SELECT USING (true);
CREATE POLICY "Allow public read for badges" ON gamification_badges FOR SELECT USING (true);
CREATE POLICY "Allow public read for leagues" ON gamification_leagues FOR SELECT USING (true);
CREATE POLICY "Allow public read for challenges" ON gamification_challenges FOR SELECT USING (true);
CREATE POLICY "Allow public read for rewards" ON gamification_rewards FOR SELECT USING (true);
CREATE POLICY "Allow public read for config" ON gamification_config FOR SELECT USING (true);

-- Allow public read/write for reseller data (will be scoped by application logic)
CREATE POLICY "Allow public access for reseller_badges" ON reseller_badges FOR ALL USING (true);
CREATE POLICY "Allow public access for reseller_challenges" ON reseller_challenges FOR ALL USING (true);
CREATE POLICY "Allow public access for reseller_rewards" ON reseller_rewards FOR ALL USING (true);
CREATE POLICY "Allow public access for activities" ON gamification_activities FOR ALL USING (true);

-- =====================================================
-- 14. HELPER FUNCTIONS
-- =====================================================

-- Function to calculate XP for a level
CREATE OR REPLACE FUNCTION calculate_xp_for_level(lvl INTEGER)
RETURNS INTEGER AS $$
BEGIN
  RETURN FLOOR(100 * POWER(lvl, 1.5));
END;
$$ LANGUAGE plpgsql;

-- Function to get level from XP
CREATE OR REPLACE FUNCTION get_level_from_xp(xp_amount INTEGER)
RETURNS INTEGER AS $$
DECLARE
  lvl INTEGER := 1;
BEGIN
  WHILE calculate_xp_for_level(lvl + 1) <= xp_amount LOOP
    lvl := lvl + 1;
  END LOOP;
  RETURN lvl;
END;
$$ LANGUAGE plpgsql;

-- Function to update reseller XP and level
CREATE OR REPLACE FUNCTION update_reseller_gamification(
  p_reseller_id UUID,
  p_xp_earned INTEGER
)
RETURNS VOID AS $$
DECLARE
  v_current_xp INTEGER;
  v_new_xp INTEGER;
  v_current_level INTEGER;
  v_new_level INTEGER;
BEGIN
  SELECT xp, level INTO v_current_xp, v_current_level
  FROM resellers WHERE id = p_reseller_id;
  
  v_new_xp := COALESCE(v_current_xp, 0) + p_xp_earned;
  v_new_level := get_level_from_xp(v_new_xp);
  
  UPDATE resellers 
  SET xp = v_new_xp, level = v_new_level
  WHERE id = p_reseller_id;
  
  -- Create level up activity if level changed
  IF v_new_level > COALESCE(v_current_level, 1) THEN
    INSERT INTO gamification_activities (reseller_id, type, title, description, icon)
    VALUES (p_reseller_id, 'level_up', 'Subiu de Nível!', 'Parabéns! Você alcançou o nível ' || v_new_level, '⬆️');
  END IF;
END;
$$ LANGUAGE plpgsql;

-- =====================================================
-- SETUP COMPLETE
-- =====================================================
