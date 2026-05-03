-- ============================================================
-- 005: Seed Data — Produk + Stok Bahan (Req 2, 3)
-- ============================================================

-- 19 produk sesuai requirements
INSERT INTO public.produk (tipe, varian, harga) VALUES
    ('kukus_kecil', 'ayam_ori',   15000),
    ('kukus_kecil', 'ayam_udang', 16000),
    ('kukus_kecil', 'smokebeef',  16000),
    ('kukus_kecil', 'keju',       16000),
    ('kukus_kecil', 'nori',       16000),
    ('kukus_kecil', 'lumpia',     16000),
    ('kukus_kecil', 'mix',        16000),
    ('kukus_besar', 'ayam_ori',   16000),
    ('kukus_besar', 'ayam_udang', 17000),
    ('kukus_besar', 'smokebeef',  17000),
    ('kukus_besar', 'keju',       17000),
    ('kukus_besar', 'nori',       17000),
    ('kukus_besar', 'lumpia',     17000),
    ('kukus_besar', 'mix',        17000),
    ('mentai',      'ayam_ori',   30000),
    ('mentai',      'ayam_udang', 30000),
    ('mentai',      'smokebeef',  30000),
    ('mentai',      'keju',       30000),
    ('mentai',      'nori',       30000);

-- 6 bahan baku dengan stok awal 0
INSERT INTO public.stok_bahan (nama_bahan, jumlah) VALUES
    ('ayam_ori',   0),
    ('ayam_udang', 0),
    ('smokebeef',  0),
    ('keju',       0),
    ('nori',       0),
    ('lumpia',     0);
