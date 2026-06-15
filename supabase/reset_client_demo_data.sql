-- ============================================================
-- Reset client demo data for Panda Purchasing
-- ============================================================
-- Use in Supabase SQL Editor with the postgres role.
-- Keeps users and valid menu products. Clears transactional/history data,
-- removes old sauce-as-product mistakes, and resets all stock quantities to 0.

BEGIN;

-- Clear transactional data and child tables.
TRUNCATE TABLE public.transaksi RESTART IDENTITY CASCADE;

-- Clear operational history and notifications.
TRUNCATE TABLE public.restock_log RESTART IDENTITY CASCADE;
TRUNCATE TABLE public.stok_rusak RESTART IDENTITY CASCADE;
TRUNCATE TABLE public.app_notifications RESTART IDENTITY CASCADE;

-- Clear legacy add-on table if it exists in the deployed database.
DO $truncate_legacy_addons$
BEGIN
  IF to_regclass('public.detail_addon_saos') IS NOT NULL THEN
    EXECUTE 'TRUNCATE TABLE public.detail_addon_saos RESTART IDENTITY CASCADE';
  END IF;
END;
$truncate_legacy_addons$;

-- Remove old sauce-as-product/menu-category mistakes.
DELETE FROM public.produk
WHERE lower(tipe) IN ('saos', 'saus');

DO $delete_stock_category_sauce_products$
BEGIN
  IF EXISTS (
    SELECT 1
    FROM information_schema.columns
    WHERE table_schema = 'public'
      AND table_name = 'produk'
      AND column_name = 'stock_category'
  ) THEN
    EXECUTE $$DELETE FROM public.produk WHERE lower(stock_category) = 'saus'$$;
  END IF;
END;
$delete_stock_category_sauce_products$;

DELETE FROM public.product_categories
WHERE lower(id) IN ('saos', 'saus')
   OR lower(name) IN ('saos', 'saus');

-- Remove obsolete stock keys that are no longer used by the app.
DELETE FROM public.stok_bahan
WHERE nama_bahan IN ('saos_sambal', 'plastik');

-- Ensure all canonical stock rows exist.
INSERT INTO public.stok_bahan (nama_bahan, jumlah, satuan, kategori)
VALUES
  ('ayam_ori', 0, 'pcs', 'Dimsum'),
  ('ayam_udang', 0, 'pcs', 'Dimsum'),
  ('smokebeef', 0, 'pcs', 'Dimsum'),
  ('keju', 0, 'pcs', 'Dimsum'),
  ('nori', 0, 'pcs', 'Dimsum'),
  ('lumpia', 0, 'pcs', 'Dimsum'),
  ('sumpit', 0, 'pcs', 'Barang'),
  ('tusuk_sate', 0, 'pcs', 'Barang'),
  ('kemasan_kukus', 0, 'pcs', 'Barang'),
  ('kemasan_mentai', 0, 'pcs', 'Barang'),
  ('kemasan_bakar', 0, 'pcs', 'Barang'),
  ('saus_sambal', 0, 'pcs', 'Saus'),
  ('saus_mentai', 0, 'pcs', 'Saus'),
  ('chili_oil', 0, 'pcs', 'Saus'),
  ('mayones', 0, 'pcs', 'Saus'),
  ('saus_tomat', 0, 'pcs', 'Saus'),
  ('plastik_besar', 0, 'pcs', 'Barang'),
  ('plastik_kecil', 0, 'pcs', 'Barang')
ON CONFLICT (nama_bahan) DO UPDATE
SET jumlah = 0,
    satuan = EXCLUDED.satuan,
    kategori = EXCLUDED.kategori,
    updated_at = now();

-- Force every remaining stock row to zero too, including any custom stock items.
UPDATE public.stok_bahan
SET jumlah = 0,
    updated_at = now();

-- Keep core product categories clean.
INSERT INTO public.product_categories (id, name, sort_order)
VALUES
  ('mix', 'Mix', 0),
  ('kukus_kecil', 'Kukus Kecil', 1),
  ('kukus_besar', 'Kukus Besar', 2),
  ('mentai', 'Mentai Series', 3),
  ('bakaran', 'Bakaran', 100)
ON CONFLICT (id) DO UPDATE
SET name = EXCLUDED.name,
    sort_order = EXCLUDED.sort_order,
    updated_at = now();

COMMIT;

-- Quick verification after running:
-- SELECT COUNT(*) AS transaksi_count FROM public.transaksi;
-- SELECT COUNT(*) AS detail_count FROM public.detail_transaksi;
-- SELECT COUNT(*) AS restock_log_count FROM public.restock_log;
-- SELECT nama_bahan, jumlah, satuan, kategori FROM public.stok_bahan ORDER BY kategori, nama_bahan;
