-- =====================================================
-- SETUP TABELAS FALTANTES - UP VENDAS
-- Execute este script no Supabase SQL Editor
-- =====================================================

-- 1. Criar ENUMs necessários (ignora se já existirem)
DO $$ BEGIN
    CREATE TYPE public.order_status AS ENUM (
        'pending',
        'paid',
        'processing',
        'shipped',
        'delivered',
        'cancelled'
    );
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

DO $$ BEGIN
    CREATE TYPE public.payment_status AS ENUM (
        'pending',
        'paid',
        'failed',
        'refunded'
    );
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

DO $$ BEGIN
    CREATE TYPE public.commission_split_status AS ENUM (
        'pending',
        'released',
        'paid'
    );
EXCEPTION
    WHEN duplicate_object THEN null;
END $$;

-- 2. Criar função generate_order_number (se não existir)
CREATE OR REPLACE FUNCTION public.generate_order_number() RETURNS text
    LANGUAGE plpgsql SECURITY DEFINER
    SET search_path TO 'public'
    AS $$
DECLARE
  new_number TEXT;
BEGIN
  new_number := 'ORD-' || TO_CHAR(NOW(), 'YYYYMMDD') || '-' || LPAD(FLOOR(RANDOM() * 100000)::TEXT, 5, '0');
  RETURN new_number;
END;
$$;

-- 3. Criar tabela customers (se não existir)
CREATE TABLE IF NOT EXISTS public.customers (
    id uuid DEFAULT gen_random_uuid() NOT NULL PRIMARY KEY,
    company_id uuid NOT NULL,
    full_name text NOT NULL,
    email text,
    phone text,
    cpf text,
    addresses jsonb DEFAULT '[]'::jsonb,
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now()
);

-- 4. Criar tabela orders
CREATE TABLE IF NOT EXISTS public.orders (
    id uuid DEFAULT gen_random_uuid() NOT NULL PRIMARY KEY,
    company_id uuid NOT NULL,
    reseller_id uuid NOT NULL,
    customer_id uuid NOT NULL,
    order_number text NOT NULL DEFAULT public.generate_order_number(),
    status public.order_status DEFAULT 'pending'::public.order_status,
    payment_status public.payment_status DEFAULT 'pending'::public.payment_status,
    payment_method text,
    payment_gateway_id text,
    subtotal numeric(10,2) NOT NULL DEFAULT 0,
    discount numeric(10,2) DEFAULT 0,
    shipping_cost numeric(10,2) DEFAULT 0,
    total_amount numeric(10,2) NOT NULL DEFAULT 0,
    commission_data jsonb,
    shipping_address jsonb,
    tracking_code text,
    paid_at timestamp with time zone,
    ip_address text,
    user_agent text,
    created_at timestamp with time zone DEFAULT now(),
    updated_at timestamp with time zone DEFAULT now()
);

-- 5. Criar tabela order_items
CREATE TABLE IF NOT EXISTS public.order_items (
    id uuid DEFAULT gen_random_uuid() NOT NULL PRIMARY KEY,
    order_id uuid NOT NULL,
    product_id uuid NOT NULL,
    product_name text NOT NULL,
    product_sku text NOT NULL,
    product_image text,
    quantity integer NOT NULL,
    unit_price numeric(10,2) NOT NULL,
    total numeric(10,2) NOT NULL,
    created_at timestamp with time zone DEFAULT now(),
    CONSTRAINT order_items_quantity_check CHECK ((quantity > 0))
);

-- 6. Criar tabela commission_splits
CREATE TABLE IF NOT EXISTS public.commission_splits (
    id uuid DEFAULT gen_random_uuid() NOT NULL PRIMARY KEY,
    order_id uuid NOT NULL,
    reseller_id uuid NOT NULL,
    level integer NOT NULL DEFAULT 1,
    percentage numeric(5,2) NOT NULL DEFAULT 0,
    amount numeric(10,2) NOT NULL DEFAULT 0,
    status public.commission_split_status DEFAULT 'pending'::public.commission_split_status,
    released_at timestamp with time zone,
    paid_at timestamp with time zone,
    created_at timestamp with time zone DEFAULT now(),
    CONSTRAINT commission_splits_level_check CHECK (((level >= 1) AND (level <= 10)))
);

-- 7. Desabilitar RLS para acesso público (desenvolvimento)
ALTER TABLE IF EXISTS public.orders DISABLE ROW LEVEL SECURITY;
ALTER TABLE IF EXISTS public.order_items DISABLE ROW LEVEL SECURITY;
ALTER TABLE IF EXISTS public.commission_splits DISABLE ROW LEVEL SECURITY;
ALTER TABLE IF EXISTS public.customers DISABLE ROW LEVEL SECURITY;

-- 8. Criar políticas de acesso público
DROP POLICY IF EXISTS "public_orders_select" ON public.orders;
CREATE POLICY "public_orders_select" ON public.orders FOR SELECT TO anon, authenticated USING (true);

DROP POLICY IF EXISTS "public_orders_insert" ON public.orders;
CREATE POLICY "public_orders_insert" ON public.orders FOR INSERT TO anon, authenticated WITH CHECK (true);

DROP POLICY IF EXISTS "public_orders_update" ON public.orders;
CREATE POLICY "public_orders_update" ON public.orders FOR UPDATE TO anon, authenticated USING (true);

DROP POLICY IF EXISTS "public_order_items_select" ON public.order_items;
CREATE POLICY "public_order_items_select" ON public.order_items FOR SELECT TO anon, authenticated USING (true);

DROP POLICY IF EXISTS "public_commission_splits_select" ON public.commission_splits;
CREATE POLICY "public_commission_splits_select" ON public.commission_splits FOR SELECT TO anon, authenticated USING (true);

DROP POLICY IF EXISTS "public_commission_splits_insert" ON public.commission_splits;
CREATE POLICY "public_commission_splits_insert" ON public.commission_splits FOR INSERT TO anon, authenticated WITH CHECK (true);

DROP POLICY IF EXISTS "public_customers_select" ON public.customers;
CREATE POLICY "public_customers_select" ON public.customers FOR SELECT TO anon, authenticated USING (true);

DROP POLICY IF EXISTS "public_customers_insert" ON public.customers;
CREATE POLICY "public_customers_insert" ON public.customers FOR INSERT TO anon, authenticated WITH CHECK (true);

-- 9. Forçar atualização do cache do schema
NOTIFY pgrst, 'reload schema';

-- 10. Verificação final
DO $$
DECLARE
    orders_exists BOOLEAN;
    commission_splits_exists BOOLEAN;
    customers_exists BOOLEAN;
BEGIN
    SELECT EXISTS (
        SELECT 1 FROM information_schema.tables 
        WHERE table_schema = 'public' AND table_name = 'orders'
    ) INTO orders_exists;
    
    SELECT EXISTS (
        SELECT 1 FROM information_schema.tables 
        WHERE table_schema = 'public' AND table_name = 'commission_splits'
    ) INTO commission_splits_exists;
    
    SELECT EXISTS (
        SELECT 1 FROM information_schema.tables 
        WHERE table_schema = 'public' AND table_name = 'customers'
    ) INTO customers_exists;

    RAISE NOTICE '';
    RAISE NOTICE '=== RESULTADO DA CONFIGURAÇÃO ===';
    RAISE NOTICE '';
    
    IF orders_exists THEN
        RAISE NOTICE '✅ Tabela orders: CRIADA';
    ELSE
        RAISE NOTICE '❌ Tabela orders: FALHOU';
    END IF;
    
    IF commission_splits_exists THEN
        RAISE NOTICE '✅ Tabela commission_splits: CRIADA';
    ELSE
        RAISE NOTICE '❌ Tabela commission_splits: FALHOU';
    END IF;
    
    IF customers_exists THEN
        RAISE NOTICE '✅ Tabela customers: CRIADA';
    ELSE
        RAISE NOTICE '❌ Tabela customers: FALHOU';
    END IF;
    
    RAISE NOTICE '';
    
    IF orders_exists AND commission_splits_exists AND customers_exists THEN
        RAISE NOTICE '🎉 TODAS AS TABELAS CRIADAS COM SUCESSO!';
        RAISE NOTICE 'As páginas Admin Orders e Admin Commissions devem funcionar agora.';
    END IF;
END $$;

-- 11. Mostrar tabelas criadas
SELECT table_name, table_type
FROM information_schema.tables
WHERE table_schema = 'public'
AND table_name IN ('orders', 'order_items', 'commission_splits', 'customers')
ORDER BY table_name;
