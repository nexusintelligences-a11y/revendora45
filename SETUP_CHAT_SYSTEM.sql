-- =============================================
-- SETUP CHAT SYSTEM WITH EVOLUTION API
-- Sistema de chat integrado WhatsApp
-- =============================================

-- IMPORTANT: Run SETUP_SUPABASE_COMPLETO.sql first to create the companies table
-- OR run the standalone companies stub below if running chat module in isolation

-- Enable UUID extension if not exists
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- =============================================
-- PREREQUISITE CHECK: companies table
-- =============================================

-- Check if companies table exists, create minimal stub if not
DO $$
BEGIN
  IF NOT EXISTS (SELECT FROM pg_tables WHERE schemaname = 'public' AND tablename = 'companies') THEN
    CREATE TABLE companies (
      id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
      name TEXT NOT NULL DEFAULT 'Default Company',
      created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
      updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
    );
    INSERT INTO companies (id, name) VALUES 
      ('00000000-0000-0000-0000-000000000001', 'Default Company');
    RAISE NOTICE 'Created stub companies table with default company';
  END IF;
END $$;

-- =============================================
-- DROP EXISTING CHAT TABLES (to ensure clean schema)
-- =============================================

DROP TABLE IF EXISTS chat_attachments CASCADE;
DROP TABLE IF EXISTS chat_messages CASCADE;
DROP TABLE IF EXISTS chat_threads CASCADE;
DROP TABLE IF EXISTS message_categories CASCADE;
DROP TABLE IF EXISTS evolution_connections CASCADE;

-- =============================================
-- CREATE TABLES
-- =============================================

-- 1. Tabela: evolution_connections
-- Armazena credenciais e status das conexões Evolution API
CREATE TABLE evolution_connections (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  company_id UUID NOT NULL REFERENCES companies(id) ON DELETE CASCADE,
  instance_name TEXT NOT NULL,
  api_url TEXT NOT NULL,
  api_key TEXT NOT NULL,
  phone_number TEXT,
  status TEXT NOT NULL DEFAULT 'disconnected',
  qr_code_url TEXT,
  connected_at TIMESTAMP WITH TIME ZONE,
  disconnected_at TIMESTAMP WITH TIME ZONE,
  last_sync TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(company_id, instance_name)
);

CREATE INDEX idx_evolution_connections_company_id ON evolution_connections(company_id);
CREATE INDEX idx_evolution_connections_status ON evolution_connections(status);
CREATE INDEX idx_evolution_connections_instance_name ON evolution_connections(instance_name);

-- 2. Tabela: message_categories
-- Categorias de mensagens e configurações de SLA
CREATE TABLE message_categories (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  company_id UUID NOT NULL REFERENCES companies(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  display_name TEXT NOT NULL,
  sla_minutes INTEGER NOT NULL DEFAULT 60,
  color TEXT DEFAULT '#000000',
  icon TEXT,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(company_id, name)
);

CREATE INDEX idx_message_categories_company_id ON message_categories(company_id);

-- 3. Tabela: chat_threads
-- Agrupa mensagens por conversa
CREATE TABLE chat_threads (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  company_id UUID NOT NULL REFERENCES companies(id) ON DELETE CASCADE,
  reseller_id UUID NOT NULL,
  reseller_phone TEXT NOT NULL,
  reseller_name TEXT,
  category TEXT NOT NULL DEFAULT 'suporte',
  status TEXT NOT NULL DEFAULT 'open',
  sla_deadline TIMESTAMP WITH TIME ZONE,
  unread_count INTEGER DEFAULT 0,
  first_message_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  last_message_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(company_id, reseller_id)
);

CREATE INDEX idx_chat_threads_company_id ON chat_threads(company_id);
CREATE INDEX idx_chat_threads_reseller_id ON chat_threads(reseller_id);
CREATE INDEX idx_chat_threads_status ON chat_threads(status);
CREATE INDEX idx_chat_threads_category ON chat_threads(category);
CREATE INDEX idx_chat_threads_sla_deadline ON chat_threads(sla_deadline);
CREATE INDEX idx_chat_threads_last_message_at ON chat_threads(last_message_at DESC);

-- 4. Tabela: chat_messages
-- Armazena todas as mensagens
CREATE TABLE chat_messages (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  thread_id UUID NOT NULL REFERENCES chat_threads(id) ON DELETE CASCADE,
  company_id UUID NOT NULL REFERENCES companies(id) ON DELETE CASCADE,
  reseller_id UUID NOT NULL,
  message TEXT NOT NULL,
  type TEXT NOT NULL,
  category TEXT NOT NULL DEFAULT 'suporte',
  status TEXT NOT NULL DEFAULT 'pending',
  evolution_message_id TEXT,
  attachments JSONB DEFAULT '[]',
  metadata JSONB DEFAULT '{}',
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_chat_messages_thread_id ON chat_messages(thread_id);
CREATE INDEX idx_chat_messages_company_id ON chat_messages(company_id);
CREATE INDEX idx_chat_messages_reseller_id ON chat_messages(reseller_id);
CREATE INDEX idx_chat_messages_type ON chat_messages(type);
CREATE INDEX idx_chat_messages_status ON chat_messages(status);
CREATE INDEX idx_chat_messages_created_at ON chat_messages(created_at DESC);

-- 5. Tabela: chat_attachments
-- Armazena informações de anexos
CREATE TABLE chat_attachments (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  message_id UUID NOT NULL REFERENCES chat_messages(id) ON DELETE CASCADE,
  file_name TEXT NOT NULL,
  file_type TEXT NOT NULL,
  file_size INTEGER NOT NULL,
  file_url TEXT NOT NULL,
  thumbnail_url TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

CREATE INDEX idx_chat_attachments_message_id ON chat_attachments(message_id);

-- =============================================
-- ENABLE ROW LEVEL SECURITY
-- =============================================

ALTER TABLE evolution_connections ENABLE ROW LEVEL SECURITY;
ALTER TABLE message_categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE chat_threads ENABLE ROW LEVEL SECURITY;
ALTER TABLE chat_messages ENABLE ROW LEVEL SECURITY;
ALTER TABLE chat_attachments ENABLE ROW LEVEL SECURITY;

-- =============================================
-- RLS POLICIES - Allow public access for development
-- =============================================

CREATE POLICY "Allow all access to evolution_connections" ON evolution_connections FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "Allow all access to message_categories" ON message_categories FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "Allow all access to chat_threads" ON chat_threads FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "Allow all access to chat_messages" ON chat_messages FOR ALL USING (true) WITH CHECK (true);
CREATE POLICY "Allow all access to chat_attachments" ON chat_attachments FOR ALL USING (true) WITH CHECK (true);

-- =============================================
-- ENABLE REALTIME FOR CHAT TABLES
-- =============================================

DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_publication_tables 
    WHERE pubname = 'supabase_realtime' AND tablename = 'chat_messages'
  ) THEN
    ALTER PUBLICATION supabase_realtime ADD TABLE chat_messages;
  END IF;
  
  IF NOT EXISTS (
    SELECT 1 FROM pg_publication_tables 
    WHERE pubname = 'supabase_realtime' AND tablename = 'chat_threads'
  ) THEN
    ALTER PUBLICATION supabase_realtime ADD TABLE chat_threads;
  END IF;
EXCEPTION WHEN OTHERS THEN
  RAISE NOTICE 'Could not add tables to realtime publication: %', SQLERRM;
END $$;

-- =============================================
-- INSERT DEFAULT MESSAGE CATEGORIES
-- =============================================

INSERT INTO message_categories (company_id, name, display_name, sla_minutes, color, icon) 
SELECT 
  (SELECT id FROM companies LIMIT 1),
  name,
  display_name,
  sla_minutes,
  color,
  icon
FROM (VALUES
  ('suporte', 'Suporte Técnico', 30, '#EF4444', 'headphones'),
  ('produto', 'Dúvidas sobre Produtos', 60, '#10B981', 'package'),
  ('pedido', 'Pedidos', 45, '#3B82F6', 'shopping-cart'),
  ('financeiro', 'Financeiro', 120, '#F59E0B', 'wallet')
) AS categories(name, display_name, sla_minutes, color, icon)
WHERE EXISTS (SELECT 1 FROM companies LIMIT 1)
ON CONFLICT (company_id, name) DO NOTHING;

-- =============================================
-- TRIGGER FOR UPDATED_AT
-- =============================================

CREATE OR REPLACE FUNCTION update_chat_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
   NEW.updated_at = NOW();
   RETURN NEW;
END;
$$ language 'plpgsql';

CREATE TRIGGER update_evolution_connections_updated_at 
  BEFORE UPDATE ON evolution_connections 
  FOR EACH ROW EXECUTE FUNCTION update_chat_updated_at_column();

CREATE TRIGGER update_message_categories_updated_at 
  BEFORE UPDATE ON message_categories 
  FOR EACH ROW EXECUTE FUNCTION update_chat_updated_at_column();

CREATE TRIGGER update_chat_threads_updated_at 
  BEFORE UPDATE ON chat_threads 
  FOR EACH ROW EXECUTE FUNCTION update_chat_updated_at_column();

CREATE TRIGGER update_chat_messages_updated_at 
  BEFORE UPDATE ON chat_messages 
  FOR EACH ROW EXECUTE FUNCTION update_chat_updated_at_column();

-- =============================================
-- SUCCESS MESSAGE
-- =============================================

DO $$
BEGIN
  RAISE NOTICE '✅ Chat system tables created successfully!';
  RAISE NOTICE 'Tables: evolution_connections, message_categories, chat_threads, chat_messages, chat_attachments';
END $$;
