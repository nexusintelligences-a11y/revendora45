-- Insert demo company if it doesn't exist
INSERT INTO companies (id, name, created_at, updated_at)
VALUES ('00000000-0000-0000-0000-000000000001', 'Default Company', NOW(), NOW())
ON CONFLICT (id) DO NOTHING;

-- Verify the company was created
SELECT id, name FROM companies WHERE id = '00000000-0000-0000-0000-000000000001';
