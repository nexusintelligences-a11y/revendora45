-- SQL Migration: Add stock alert columns to products table
-- Run this in your Supabase SQL Editor

-- Add low_stock_threshold column (default 5 units)
ALTER TABLE products 
ADD COLUMN IF NOT EXISTS low_stock_threshold INTEGER DEFAULT 5;

-- Add notify_low_stock column (default true)
ALTER TABLE products 
ADD COLUMN IF NOT EXISTS notify_low_stock BOOLEAN DEFAULT true;

-- Update existing products to have default values
UPDATE products 
SET low_stock_threshold = 5, notify_low_stock = true 
WHERE low_stock_threshold IS NULL;

-- Create index for efficient low stock queries
CREATE INDEX IF NOT EXISTS idx_products_low_stock 
ON products (stock, low_stock_threshold) 
WHERE notify_low_stock = true;

-- Optional: Create a view for low stock products
CREATE OR REPLACE VIEW low_stock_products AS
SELECT 
  id,
  description,
  reference,
  image,
  stock,
  low_stock_threshold,
  CASE 
    WHEN stock = 0 THEN 'out_of_stock'
    WHEN stock <= low_stock_threshold THEN 'low_stock'
    ELSE 'in_stock'
  END as stock_status
FROM products
WHERE notify_low_stock = true 
  AND stock <= COALESCE(low_stock_threshold, 5)
ORDER BY stock ASC;

-- Optional: Create notifications table if it doesn't exist
CREATE TABLE IF NOT EXISTS stock_notifications (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  product_id UUID REFERENCES products(id) ON DELETE CASCADE,
  notification_type VARCHAR(20) NOT NULL CHECK (notification_type IN ('low_stock', 'out_of_stock')),
  message TEXT,
  read_at TIMESTAMP WITH TIME ZONE,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Create index for notifications
CREATE INDEX IF NOT EXISTS idx_stock_notifications_unread 
ON stock_notifications (read_at) 
WHERE read_at IS NULL;

-- RLS policies for stock_notifications
ALTER TABLE stock_notifications ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Allow read access to stock notifications"
  ON stock_notifications FOR SELECT
  USING (true);

CREATE POLICY "Allow insert stock notifications"
  ON stock_notifications FOR INSERT
  WITH CHECK (true);

CREATE POLICY "Allow update stock notifications"
  ON stock_notifications FOR UPDATE
  USING (true);

-- Success message
DO $$
BEGIN
  RAISE NOTICE 'Stock alert columns and notifications table created successfully!';
END $$;
