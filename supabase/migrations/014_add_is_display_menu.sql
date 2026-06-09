-- ============================================================
-- 014: Add is_display_menu to produk table
-- ============================================================
-- Items like Saos (sauces, packaging supplies, etc.) are stored in the
-- produk table for restock/inventory purposes but should NOT appear on
-- the customer-facing or worker-facing product menu display.
--
-- This migration adds a boolean column `is_display_menu` so the owner
-- can control which products appear in the menu screen vs only in
-- restock/inventory management.

-- 1. Add the column with default TRUE (existing menu items keep showing)
ALTER TABLE public.produk
  ADD COLUMN IF NOT EXISTS is_display_menu BOOLEAN NOT NULL DEFAULT true;

-- 2. Mark known non-menu categories as hidden from display.
--    Adjust the WHERE clause if you have other supply-only categories.
UPDATE public.produk
  SET is_display_menu = false
  WHERE tipe IN ('saos')
    AND is_display_menu = true;

-- 3. Create an index for efficient filtering
CREATE INDEX IF NOT EXISTS idx_produk_display_menu
  ON public.produk (is_display_menu)
  WHERE is_display_menu = true;

-- 4. Delete 'saos' category from product_categories table since it is not a menu category
DELETE FROM public.product_categories
  WHERE id = 'saos';

