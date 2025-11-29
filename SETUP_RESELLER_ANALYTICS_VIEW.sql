-- =====================================================
-- VIEW: reseller_monthly_analytics
-- Agregação mensal de vendas e lucros por revendedora
-- =====================================================

-- Esta view não é obrigatória, pois a aplicação já calcula esses dados em tempo real.
-- No entanto, se você quiser ter uma view no banco para análises ou relatórios,
-- execute este SQL no Supabase.

CREATE OR REPLACE VIEW reseller_monthly_analytics AS
SELECT 
    r.id AS reseller_id,
    COALESCE(r.nome, r.full_name, 'Sem nome') AS reseller_name,
    r.email AS reseller_email,
    COALESCE(r.telefone, r.phone) AS reseller_phone,
    COALESCE(r.nivel, r.level, 1) AS reseller_level,
    COALESCE(r.is_active, true) AS is_active,
    EXTRACT(YEAR FROM COALESCE(s.paid_at, s.created_at))::INT AS year,
    EXTRACT(MONTH FROM COALESCE(s.paid_at, s.created_at))::INT AS month_number,
    TO_CHAR(COALESCE(s.paid_at, s.created_at), 'TMMonth') AS month_name,
    COUNT(s.id) AS sales_count,
    COALESCE(SUM(s.total_amount), 0) AS total_sales_amount,
    COALESCE(SUM(s.reseller_amount), 0) AS reseller_profit,
    COALESCE(SUM(s.company_amount), 0) AS company_profit
FROM 
    resellers r
LEFT JOIN 
    sales_with_split s ON r.id = s.reseller_id AND s.paid = true
GROUP BY 
    r.id,
    r.nome,
    r.full_name,
    r.email,
    r.telefone,
    r.phone,
    r.nivel,
    r.level,
    r.is_active,
    EXTRACT(YEAR FROM COALESCE(s.paid_at, s.created_at)),
    EXTRACT(MONTH FROM COALESCE(s.paid_at, s.created_at)),
    TO_CHAR(COALESCE(s.paid_at, s.created_at), 'TMMonth')
ORDER BY 
    reseller_name,
    year DESC NULLS LAST,
    month_number DESC NULLS LAST;

-- =====================================================
-- VIEW: reseller_totals
-- Totais gerais por revendedora
-- =====================================================

CREATE OR REPLACE VIEW reseller_totals AS
SELECT 
    r.id AS reseller_id,
    COALESCE(r.nome, r.full_name, 'Sem nome') AS reseller_name,
    r.email AS reseller_email,
    COALESCE(r.telefone, r.phone) AS reseller_phone,
    COALESCE(r.nivel, r.level, 1) AS reseller_level,
    COALESCE(r.is_active, true) AS is_active,
    r.created_at,
    COUNT(s.id) AS total_sales_count,
    COALESCE(SUM(s.total_amount), 0) AS total_sales_amount,
    COALESCE(SUM(s.reseller_amount), 0) AS total_reseller_profit,
    COALESCE(SUM(s.company_amount), 0) AS total_company_profit
FROM 
    resellers r
LEFT JOIN 
    sales_with_split s ON r.id = s.reseller_id AND s.paid = true
GROUP BY 
    r.id,
    r.nome,
    r.full_name,
    r.email,
    r.telefone,
    r.phone,
    r.nivel,
    r.level,
    r.is_active,
    r.created_at
ORDER BY 
    total_sales_amount DESC;

-- =====================================================
-- NOTAS:
-- =====================================================
-- 
-- A aplicação já funciona sem essas views pois calcula os dados em tempo real
-- no hook useResellerAnalytics. 
--
-- Essas views são úteis se você quiser:
-- 1. Criar relatórios diretamente no banco de dados
-- 2. Exportar dados para Excel ou outro sistema
-- 3. Criar dashboards externos que acessem o Supabase
--
-- Para usar as views:
-- SELECT * FROM reseller_monthly_analytics WHERE year = 2024;
-- SELECT * FROM reseller_totals;
