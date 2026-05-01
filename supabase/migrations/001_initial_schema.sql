-- ============================================================
-- 001: Panda Purchasing — Tabel, Indexes, Triggers
-- ============================================================

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- 1. TABEL: users
CREATE TABLE public.users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    username TEXT UNIQUE NOT NULL,
    password_hash TEXT NOT NULL,
    role TEXT NOT NULL CHECK (role IN ('owner', 'pekerja')),
    nama_lengkap TEXT NOT NULL,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMPTZ DEFAULT now(),
    updated_at TIMESTAMPTZ DEFAULT now()
);

-- 2. TABEL: produk
CREATE TABLE public.produk (
    id SERIAL PRIMARY KEY,
    tipe TEXT NOT NULL CHECK (tipe IN ('kukus_kecil', 'kukus_besar', 'mentai')),
    varian TEXT NOT NULL CHECK (varian IN ('ayam_ori', 'ayam_udang', 'smokebeef', 'keju', 'nori', 'lumpia', 'mix')),
    harga INTEGER NOT NULL CHECK (harga > 0),
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMPTZ DEFAULT now(),
    updated_at TIMESTAMPTZ DEFAULT now(),
    UNIQUE (tipe, varian)
);

-- 3. TABEL: stok_bahan
CREATE TABLE public.stok_bahan (
    id SERIAL PRIMARY KEY,
    nama_bahan TEXT UNIQUE NOT NULL CHECK (nama_bahan IN ('ayam_ori', 'ayam_udang', 'smokebeef', 'keju', 'nori', 'lumpia')),
    jumlah INTEGER NOT NULL DEFAULT 0 CHECK (jumlah >= 0),
    updated_at TIMESTAMPTZ DEFAULT now()
);

-- 4. TABEL: transaksi
CREATE TABLE public.transaksi (
    id SERIAL PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES public.users(id),
    total_harga INTEGER NOT NULL CHECK (total_harga > 0),
    status TEXT NOT NULL DEFAULT 'aktif' CHECK (status IN ('aktif', 'dibatalkan')),
    created_at TIMESTAMPTZ DEFAULT now(),
    updated_at TIMESTAMPTZ DEFAULT now()
);

-- 5. TABEL: detail_transaksi
CREATE TABLE public.detail_transaksi (
    id SERIAL PRIMARY KEY,
    transaksi_id INTEGER NOT NULL REFERENCES public.transaksi(id) ON DELETE CASCADE,
    produk_id INTEGER NOT NULL REFERENCES public.produk(id),
    qty INTEGER NOT NULL DEFAULT 1 CHECK (qty > 0),
    harga_satuan INTEGER NOT NULL CHECK (harga_satuan > 0),
    subtotal INTEGER NOT NULL CHECK (subtotal > 0),
    created_at TIMESTAMPTZ DEFAULT now()
);

-- 6. TABEL: detail_mix
CREATE TABLE public.detail_mix (
    id SERIAL PRIMARY KEY,
    detail_transaksi_id INTEGER NOT NULL REFERENCES public.detail_transaksi(id) ON DELETE CASCADE,
    nama_bahan TEXT NOT NULL CHECK (nama_bahan IN ('ayam_ori', 'ayam_udang', 'smokebeef', 'keju', 'nori', 'lumpia'))
);

-- 7. TABEL: restock_log
CREATE TABLE public.restock_log (
    id SERIAL PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES public.users(id),
    nama_bahan TEXT NOT NULL CHECK (nama_bahan IN ('ayam_ori', 'ayam_udang', 'smokebeef', 'keju', 'nori', 'lumpia')),
    jumlah_tambah INTEGER NOT NULL CHECK (jumlah_tambah > 0),
    stok_sebelum INTEGER NOT NULL CHECK (stok_sebelum >= 0),
    stok_sesudah INTEGER NOT NULL CHECK (stok_sesudah >= 0),
    created_at TIMESTAMPTZ DEFAULT now()
);

-- 8. TABEL: stok_rusak
CREATE TABLE public.stok_rusak (
    id SERIAL PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES public.users(id),
    nama_bahan TEXT NOT NULL CHECK (nama_bahan IN ('ayam_ori', 'ayam_udang', 'smokebeef', 'keju', 'nori', 'lumpia')),
    jumlah_rusak INTEGER NOT NULL CHECK (jumlah_rusak > 0),
    stok_sebelum INTEGER NOT NULL CHECK (stok_sebelum >= 0),
    stok_sesudah INTEGER NOT NULL CHECK (stok_sesudah >= 0),
    keterangan TEXT,
    created_at TIMESTAMPTZ DEFAULT now()
);

-- INDEXES
CREATE INDEX idx_transaksi_user_id ON public.transaksi(user_id);
CREATE INDEX idx_transaksi_created_at ON public.transaksi(created_at);
CREATE INDEX idx_transaksi_status ON public.transaksi(status);
CREATE INDEX idx_detail_transaksi_transaksi_id ON public.detail_transaksi(transaksi_id);
CREATE INDEX idx_detail_transaksi_produk_id ON public.detail_transaksi(produk_id);
CREATE INDEX idx_detail_mix_detail_transaksi_id ON public.detail_mix(detail_transaksi_id);
CREATE INDEX idx_restock_log_user_id ON public.restock_log(user_id);
CREATE INDEX idx_restock_log_created_at ON public.restock_log(created_at);
CREATE INDEX idx_stok_rusak_user_id ON public.stok_rusak(user_id);
CREATE INDEX idx_stok_rusak_created_at ON public.stok_rusak(created_at);

-- TRIGGER: Auto-update updated_at
CREATE OR REPLACE FUNCTION public.update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = now();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_users_updated_at
    BEFORE UPDATE ON public.users
    FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

CREATE TRIGGER trg_produk_updated_at
    BEFORE UPDATE ON public.produk
    FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

CREATE TRIGGER trg_stok_bahan_updated_at
    BEFORE UPDATE ON public.stok_bahan
    FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();

CREATE TRIGGER trg_transaksi_updated_at
    BEFORE UPDATE ON public.transaksi
    FOR EACH ROW EXECUTE FUNCTION public.update_updated_at_column();
