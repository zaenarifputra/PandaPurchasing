-- ============================================================
-- 002: Seed Data - Initial Products and Stock
-- ============================================================

-- Initialize Stock Bahan (Semua bahan dimulai dengan stok 0)
INSERT INTO public.stok_bahan (nama_bahan, jumlah) VALUES
    ('ayam_ori', 0),
    ('ayam_udang', 0),
    ('smokebeef', 0),
    ('keju', 0),
    ('nori', 0),
    ('lumpia', 0)
ON CONFLICT (nama_bahan) DO NOTHING;

-- Insert Products - Dimsum Kukus Kecil (Isi 4 pcs)
INSERT INTO public.produk (tipe, varian, harga, is_active) VALUES
    ('kukus_kecil', 'ayam_ori', 15000, true),
    ('kukus_kecil', 'ayam_udang', 16000, true),
    ('kukus_kecil', 'smokebeef', 17000, true),
    ('kukus_kecil', 'keju', 17000, true),
    ('kukus_kecil', 'nori', 17000, true),
    ('kukus_kecil', 'lumpia', 16000, true),
    ('kukus_kecil', 'mix', 18000, true)
ON CONFLICT (tipe, varian) DO NOTHING;

-- Insert Products - Dimsum Kukus Besar (Isi 8 pcs)
INSERT INTO public.produk (tipe, varian, harga, is_active) VALUES
    ('kukus_besar', 'ayam_ori', 28000, true),
    ('kukus_besar', 'ayam_udang', 30000, true),
    ('kukus_besar', 'smokebeef', 32000, true),
    ('kukus_besar', 'keju', 32000, true),
    ('kukus_besar', 'nori', 32000, true),
    ('kukus_besar', 'lumpia', 30000, true),
    ('kukus_besar', 'mix', 34000, true)
ON CONFLICT (tipe, varian) DO NOTHING;

-- Insert Products - Dimsum Mentai (Isi 4 pcs)
INSERT INTO public.produk (tipe, varian, harga, is_active) VALUES
    ('mentai', 'ayam_ori', 18000, true),
    ('mentai', 'ayam_udang', 19000, true),
    ('mentai', 'smokebeef', 20000, true),
    ('mentai', 'keju', 20000, true),
    ('mentai', 'nori', 20000, true),
    ('mentai', 'lumpia', 19000, true),
    ('mentai', 'mix', 21000, true)
ON CONFLICT (tipe, varian) DO NOTHING;

-- Verify data
SELECT 'Products inserted:' as info, COUNT(*) as count FROM public.produk;
SELECT 'Stock items initialized:' as info, COUNT(*) as count FROM public.stok_bahan;
