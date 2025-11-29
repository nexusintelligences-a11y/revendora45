-- =====================================================
-- JEWELRY ACHIEVEMENTS - DUOLINGO STYLE
-- UP Vendas Platform
-- =====================================================

-- Add new criteria types for jewelry products to badges table
-- These are progressive achievements like Duolingo

-- =====================================================
-- SALES COUNT ACHIEVEMENTS (Like Duolingo's "Learn 50 words")
-- =====================================================

INSERT INTO gamification_badges (company_id, name, description, icon, category, criteria_type, criteria_value, rarity, xp_bonus) VALUES
  -- Progressive sales achievements
  (NULL, 'Primeira Venda', 'Realize sua primeira venda', '🎯', 'sales', 'sales_count', 1, 'common', 50),
  (NULL, '5 Vendas', 'Complete 5 vendas', '🛒', 'sales', 'sales_count', 5, 'common', 75),
  (NULL, '10 Vendas', 'Complete 10 vendas', '📦', 'sales', 'sales_count', 10, 'common', 100),
  (NULL, '25 Vendas', 'Complete 25 vendas', '🎁', 'sales', 'sales_count', 25, 'common', 150),
  (NULL, '50 Vendas', 'Complete 50 vendas', '🥉', 'sales', 'sales_count', 50, 'rare', 200),
  (NULL, '100 Vendas', 'Complete 100 vendas', '🥈', 'sales', 'sales_count', 100, 'rare', 300),
  (NULL, '250 Vendas', 'Complete 250 vendas', '🥇', 'sales', 'sales_count', 250, 'epic', 500),
  (NULL, '500 Vendas', 'Complete 500 vendas', '💎', 'sales', 'sales_count', 500, 'epic', 750),
  (NULL, '1000 Vendas', 'Complete 1000 vendas', '👑', 'sales', 'sales_count', 1000, 'legendary', 1000),
  (NULL, '2500 Vendas', 'Complete 2500 vendas', '🌟', 'sales', 'sales_count', 2500, 'legendary', 1500),
  (NULL, '5000 Vendas', 'Complete 5000 vendas', '🔥', 'sales', 'sales_count', 5000, 'legendary', 2000)
ON CONFLICT DO NOTHING;

-- =====================================================
-- SALES AMOUNT ACHIEVEMENTS (Faturamento)
-- =====================================================

INSERT INTO gamification_badges (company_id, name, description, icon, category, criteria_type, criteria_value, rarity, xp_bonus) VALUES
  (NULL, 'R$ 100 em Vendas', 'Atinja R$ 100 em vendas totais', '💵', 'sales', 'sales_amount', 100, 'common', 50),
  (NULL, 'R$ 500 em Vendas', 'Atinja R$ 500 em vendas totais', '💵', 'sales', 'sales_amount', 500, 'common', 100),
  (NULL, 'R$ 1.000 em Vendas', 'Atinja R$ 1.000 em vendas totais', '💰', 'sales', 'sales_amount', 1000, 'common', 150),
  (NULL, 'R$ 2.500 em Vendas', 'Atinja R$ 2.500 em vendas totais', '💰', 'sales', 'sales_amount', 2500, 'rare', 200),
  (NULL, 'R$ 5.000 em Vendas', 'Atinja R$ 5.000 em vendas totais', '💸', 'sales', 'sales_amount', 5000, 'rare', 300),
  (NULL, 'R$ 10.000 em Vendas', 'Atinja R$ 10.000 em vendas totais', '💸', 'sales', 'sales_amount', 10000, 'rare', 400),
  (NULL, 'R$ 25.000 em Vendas', 'Atinja R$ 25.000 em vendas totais', '🤑', 'sales', 'sales_amount', 25000, 'epic', 600),
  (NULL, 'R$ 50.000 em Vendas', 'Atinja R$ 50.000 em vendas totais', '🤑', 'sales', 'sales_amount', 50000, 'epic', 800),
  (NULL, 'R$ 100.000 em Vendas', 'Atinja R$ 100.000 em vendas totais', '💎', 'sales', 'sales_amount', 100000, 'legendary', 1000),
  (NULL, 'R$ 250.000 em Vendas', 'Atinja R$ 250.000 em vendas totais', '💎', 'sales', 'sales_amount', 250000, 'legendary', 1500),
  (NULL, 'R$ 500.000 em Vendas', 'Atinja R$ 500.000 em vendas totais', '👑', 'sales', 'sales_amount', 500000, 'legendary', 2000)
ON CONFLICT DO NOTHING;

-- =====================================================
-- STREAK ACHIEVEMENTS (Dias Consecutivos)
-- =====================================================

INSERT INTO gamification_badges (company_id, name, description, icon, category, criteria_type, criteria_value, rarity, xp_bonus) VALUES
  (NULL, 'Sequência de 3 Dias', 'Venda por 3 dias consecutivos', '🔥', 'streak', 'streak', 3, 'common', 50),
  (NULL, 'Sequência de 7 Dias', 'Venda por 7 dias consecutivos', '🔥', 'streak', 'streak', 7, 'common', 100),
  (NULL, 'Sequência de 14 Dias', 'Venda por 14 dias consecutivos', '🔥🔥', 'streak', 'streak', 14, 'rare', 200),
  (NULL, 'Sequência de 30 Dias', 'Venda por 30 dias consecutivos', '🔥🔥', 'streak', 'streak', 30, 'rare', 300),
  (NULL, 'Sequência de 60 Dias', 'Venda por 60 dias consecutivos', '🔥🔥🔥', 'streak', 'streak', 60, 'epic', 500),
  (NULL, 'Sequência de 100 Dias', 'Venda por 100 dias consecutivos', '🔥🔥🔥', 'streak', 'streak', 100, 'epic', 750),
  (NULL, 'Sequência de 180 Dias', 'Venda por 180 dias consecutivos', '⚡', 'streak', 'streak', 180, 'legendary', 1000),
  (NULL, 'Sequência de 365 Dias', 'Venda por 365 dias consecutivos', '🌟', 'streak', 'streak', 365, 'legendary', 2000)
ON CONFLICT DO NOTHING;

-- =====================================================
-- CUSTOMER ACHIEVEMENTS (Clientes)
-- =====================================================

INSERT INTO gamification_badges (company_id, name, description, icon, category, criteria_type, criteria_value, rarity, xp_bonus) VALUES
  (NULL, 'Primeiro Cliente', 'Conquiste seu primeiro cliente', '👤', 'customers', 'customers', 1, 'common', 50),
  (NULL, '5 Clientes', 'Conquiste 5 clientes', '👥', 'customers', 'customers', 5, 'common', 75),
  (NULL, '10 Clientes', 'Conquiste 10 clientes', '👥', 'customers', 'customers', 10, 'common', 100),
  (NULL, '25 Clientes', 'Conquiste 25 clientes', '🎯', 'customers', 'customers', 25, 'rare', 150),
  (NULL, '50 Clientes', 'Conquiste 50 clientes', '🎯', 'customers', 'customers', 50, 'rare', 200),
  (NULL, '100 Clientes', 'Conquiste 100 clientes', '🏆', 'customers', 'customers', 100, 'epic', 400),
  (NULL, '250 Clientes', 'Conquiste 250 clientes', '🏆', 'customers', 'customers', 250, 'epic', 600),
  (NULL, '500 Clientes', 'Conquiste 500 clientes', '👑', 'customers', 'customers', 500, 'legendary', 1000),
  (NULL, '1000 Clientes', 'Conquiste 1000 clientes', '⭐', 'customers', 'customers', 1000, 'legendary', 1500)
ON CONFLICT DO NOTHING;

-- =====================================================
-- JEWELRY PRODUCT ACHIEVEMENTS (Colares, Brincos, etc)
-- =====================================================

-- COLARES
INSERT INTO gamification_badges (company_id, name, description, icon, category, criteria_type, criteria_value, rarity, xp_bonus) VALUES
  (NULL, 'Primeiro Colar', 'Venda seu primeiro colar', '📿', 'special', 'colar_count', 1, 'common', 30),
  (NULL, '10 Colares', 'Venda 10 colares', '📿', 'special', 'colar_count', 10, 'common', 75),
  (NULL, '25 Colares', 'Venda 25 colares', '📿', 'special', 'colar_count', 25, 'rare', 150),
  (NULL, '50 Colares', 'Venda 50 colares', '📿', 'special', 'colar_count', 50, 'rare', 250),
  (NULL, '100 Colares', 'Venda 100 colares', '📿', 'special', 'colar_count', 100, 'epic', 400),
  (NULL, '250 Colares', 'Venda 250 colares', '📿', 'special', 'colar_count', 250, 'legendary', 750)
ON CONFLICT DO NOTHING;

-- BRINCOS
INSERT INTO gamification_badges (company_id, name, description, icon, category, criteria_type, criteria_value, rarity, xp_bonus) VALUES
  (NULL, 'Primeiros Brincos', 'Venda seus primeiros brincos', '💠', 'special', 'brinco_count', 1, 'common', 30),
  (NULL, '10 Brincos', 'Venda 10 pares de brincos', '💠', 'special', 'brinco_count', 10, 'common', 75),
  (NULL, '25 Brincos', 'Venda 25 pares de brincos', '💠', 'special', 'brinco_count', 25, 'rare', 150),
  (NULL, '50 Brincos', 'Venda 50 pares de brincos', '💠', 'special', 'brinco_count', 50, 'rare', 250),
  (NULL, '100 Brincos', 'Venda 100 pares de brincos', '💠', 'special', 'brinco_count', 100, 'epic', 400),
  (NULL, '250 Brincos', 'Venda 250 pares de brincos', '💠', 'special', 'brinco_count', 250, 'legendary', 750)
ON CONFLICT DO NOTHING;

-- ANÉIS
INSERT INTO gamification_badges (company_id, name, description, icon, category, criteria_type, criteria_value, rarity, xp_bonus) VALUES
  (NULL, 'Primeiro Anel', 'Venda seu primeiro anel', '💍', 'special', 'anel_count', 1, 'common', 30),
  (NULL, '10 Anéis', 'Venda 10 anéis', '💍', 'special', 'anel_count', 10, 'common', 75),
  (NULL, '25 Anéis', 'Venda 25 anéis', '💍', 'special', 'anel_count', 25, 'rare', 150),
  (NULL, '50 Anéis', 'Venda 50 anéis', '💍', 'special', 'anel_count', 50, 'rare', 250),
  (NULL, '100 Anéis', 'Venda 100 anéis', '💍', 'special', 'anel_count', 100, 'epic', 400),
  (NULL, '250 Anéis', 'Venda 250 anéis', '💍', 'special', 'anel_count', 250, 'legendary', 750)
ON CONFLICT DO NOTHING;

-- PULSEIRAS
INSERT INTO gamification_badges (company_id, name, description, icon, category, criteria_type, criteria_value, rarity, xp_bonus) VALUES
  (NULL, 'Primeira Pulseira', 'Venda sua primeira pulseira', '⌚', 'special', 'pulseira_count', 1, 'common', 30),
  (NULL, '10 Pulseiras', 'Venda 10 pulseiras', '⌚', 'special', 'pulseira_count', 10, 'common', 75),
  (NULL, '25 Pulseiras', 'Venda 25 pulseiras', '⌚', 'special', 'pulseira_count', 25, 'rare', 150),
  (NULL, '50 Pulseiras', 'Venda 50 pulseiras', '⌚', 'special', 'pulseira_count', 50, 'rare', 250),
  (NULL, '100 Pulseiras', 'Venda 100 pulseiras', '⌚', 'special', 'pulseira_count', 100, 'epic', 400),
  (NULL, '250 Pulseiras', 'Venda 250 pulseiras', '⌚', 'special', 'pulseira_count', 250, 'legendary', 750)
ON CONFLICT DO NOTHING;

-- CONJUNTOS
INSERT INTO gamification_badges (company_id, name, description, icon, category, criteria_type, criteria_value, rarity, xp_bonus) VALUES
  (NULL, 'Primeiro Conjunto', 'Venda seu primeiro conjunto', '👑', 'special', 'conjunto_count', 1, 'common', 50),
  (NULL, '5 Conjuntos', 'Venda 5 conjuntos', '👑', 'special', 'conjunto_count', 5, 'common', 100),
  (NULL, '10 Conjuntos', 'Venda 10 conjuntos', '👑', 'special', 'conjunto_count', 10, 'rare', 200),
  (NULL, '25 Conjuntos', 'Venda 25 conjuntos', '👑', 'special', 'conjunto_count', 25, 'rare', 350),
  (NULL, '50 Conjuntos', 'Venda 50 conjuntos', '👑', 'special', 'conjunto_count', 50, 'epic', 500),
  (NULL, '100 Conjuntos', 'Venda 100 conjuntos', '👑', 'special', 'conjunto_count', 100, 'legendary', 1000)
ON CONFLICT DO NOTHING;

-- =====================================================
-- RANKING ACHIEVEMENTS
-- =====================================================

INSERT INTO gamification_badges (company_id, name, description, icon, category, criteria_type, criteria_value, rarity, xp_bonus) VALUES
  (NULL, 'Top 10 Semanal', 'Fique entre os 10 melhores da semana', '🏅', 'ranking', 'weekly_top', 10, 'rare', 150),
  (NULL, 'Top 5 Semanal', 'Fique entre os 5 melhores da semana', '🥉', 'ranking', 'weekly_top', 5, 'rare', 250),
  (NULL, 'Top 3 Semanal', 'Fique entre os 3 melhores da semana', '🥈', 'ranking', 'weekly_top', 3, 'epic', 400),
  (NULL, 'Campeão Semanal', 'Fique em 1º lugar no ranking semanal', '🥇', 'ranking', 'weekly_top', 1, 'legendary', 600),
  (NULL, 'Top 10 Mensal', 'Fique entre os 10 melhores do mês', '⭐', 'ranking', 'monthly_top', 10, 'rare', 200),
  (NULL, 'Top 5 Mensal', 'Fique entre os 5 melhores do mês', '🌟', 'ranking', 'monthly_top', 5, 'epic', 400),
  (NULL, 'Top 3 Mensal', 'Fique entre os 3 melhores do mês', '✨', 'ranking', 'monthly_top', 3, 'epic', 600),
  (NULL, 'Campeão Mensal', 'Fique em 1º lugar no ranking mensal', '👑', 'ranking', 'monthly_top', 1, 'legendary', 1000)
ON CONFLICT DO NOTHING;

-- Delete duplicate/old badges to avoid confusion
DELETE FROM gamification_badges 
WHERE name IN ('Vendedor Iniciante', 'Vendedor Bronze', 'Vendedor Prata', 'Vendedor Ouro', 'Vendedor Diamante')
AND id NOT IN (SELECT MIN(id) FROM gamification_badges GROUP BY name);
