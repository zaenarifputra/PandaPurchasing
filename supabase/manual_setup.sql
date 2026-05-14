-- ============================================================
-- MANUAL SETUP: Jalankan di Supabase Dashboard → SQL Editor
-- ============================================================
-- Jalankan SEMUA query di bawah ini SEKALIGUS.
-- Script ini idempotent (aman dijalankan berkali-kali).
-- ============================================================

-- ============================================================
-- STEP 1: Seed Owner ke auth.users
-- UUID harus sama dengan yang ada di public.users
-- ============================================================

-- Hapus owner lama dari auth jika ada (untuk re-seed)
DELETE FROM auth.identities WHERE user_id = '4d35758e-e6bb-4592-8788-28ff879a9ce0';
DELETE FROM auth.users WHERE id = '4d35758e-e6bb-4592-8788-28ff879a9ce0';

-- Insert owner ke auth.users
INSERT INTO auth.users (
    id,
    instance_id,
    email,
    encrypted_password,
    email_confirmed_at,
    raw_app_meta_data,
    raw_user_meta_data,
    aud,
    role,
    created_at,
    updated_at,
    confirmation_token,
    recovery_token
) VALUES (
    '4d35758e-e6bb-4592-8788-28ff879a9ce0',
    '00000000-0000-0000-0000-000000000000',
    'owner@pandapurchasing.com',
    crypt('123456', gen_salt('bf')),
    now(),
    '{"provider": "email", "providers": ["email"]}',
    '{"role": "owner", "nama_lengkap": "Owner Panda Purchasing"}',
    'authenticated',
    'authenticated',
    now(),
    now(),
    '',
    ''
);

-- Insert identity (required oleh Supabase Auth)
INSERT INTO auth.identities (
    id, user_id, provider_id, identity_data, provider, last_sign_in_at, created_at, updated_at
) VALUES (
    '4d35758e-e6bb-4592-8788-28ff879a9ce0',
    '4d35758e-e6bb-4592-8788-28ff879a9ce0',
    'owner@pandapurchasing.com',
    '{"sub": "4d35758e-e6bb-4592-8788-28ff879a9ce0", "email": "owner@pandapurchasing.com"}',
    'email',
    now(), now(), now()
);

-- ============================================================
-- STEP 2: Tambah kolom metode_pembayaran ke tabel transaksi
-- ============================================================

ALTER TABLE public.transaksi 
ADD COLUMN IF NOT EXISTS metode_pembayaran TEXT 
DEFAULT 'tunai' 
CHECK (metode_pembayaran IN ('tunai', 'qris'));

-- ============================================================
-- STEP 3: Update RPC buat_transaksi untuk support metode_pembayaran
-- ============================================================

CREATE OR REPLACE FUNCTION public.buat_transaksi(
    p_user_id UUID,
    p_items JSONB,
    p_metode_pembayaran TEXT DEFAULT 'tunai'
) RETURNS JSONB AS $$
DECLARE
    v_transaksi_id INTEGER;
    v_total_harga INTEGER := 0;
    v_item JSONB;
    v_produk RECORD;
    v_pengurangan JSONB := '{}';
    v_bahan TEXT;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM public.users WHERE id = p_user_id AND is_active = true) THEN
        RAISE EXCEPTION 'User tidak valid atau tidak aktif';
    END IF;

    FOR v_item IN SELECT * FROM jsonb_array_elements(p_items)
    LOOP
        SELECT * INTO v_produk FROM public.produk
        WHERE id = (v_item->>'produk_id')::INTEGER AND is_active = true;
        IF NOT FOUND THEN RAISE EXCEPTION 'Produk tidak ditemukan'; END IF;

        v_total_harga := v_total_harga + (v_produk.harga * (v_item->>'qty')::INTEGER);

        IF v_produk.varian = 'mix' THEN
            IF jsonb_array_length(v_item->'mix_items') != 4 THEN
                RAISE EXCEPTION 'Mix harus terdiri dari tepat 4 bahan berbeda';
            END IF;
            FOR v_bahan IN SELECT jsonb_array_elements_text(v_item->'mix_items')
            LOOP
                v_pengurangan := jsonb_set(v_pengurangan, ARRAY[v_bahan],
                    to_jsonb(COALESCE((v_pengurangan->>v_bahan)::INTEGER, 0) + (v_item->>'qty')::INTEGER));
            END LOOP;
        ELSE
            DECLARE v_faktor INTEGER;
            BEGIN
                v_faktor := CASE WHEN v_produk.tipe = 'mentai' THEN 6 ELSE 4 END;
                v_pengurangan := jsonb_set(v_pengurangan, ARRAY[v_produk.varian],
                    to_jsonb(COALESCE((v_pengurangan->>v_produk.varian)::INTEGER, 0) + (v_faktor * (v_item->>'qty')::INTEGER)));
            END;
        END IF;
    END LOOP;

    -- Validate & lock stock
    FOR v_bahan IN SELECT jsonb_object_keys(v_pengurangan)
    LOOP
        DECLARE v_stok_tersedia INTEGER; v_stok_dibutuhkan INTEGER;
        BEGIN
            SELECT jumlah INTO v_stok_tersedia FROM public.stok_bahan WHERE nama_bahan = v_bahan FOR UPDATE;
            v_stok_dibutuhkan := (v_pengurangan->>v_bahan)::INTEGER;
            IF v_stok_tersedia < v_stok_dibutuhkan THEN
                RAISE EXCEPTION 'Stok % tidak mencukupi (tersedia: % pcs, dibutuhkan: % pcs)', v_bahan, v_stok_tersedia, v_stok_dibutuhkan;
            END IF;
        END;
    END LOOP;

    -- Deduct stock
    FOR v_bahan IN SELECT jsonb_object_keys(v_pengurangan)
    LOOP
        UPDATE public.stok_bahan SET jumlah = jumlah - (v_pengurangan->>v_bahan)::INTEGER, updated_at = now() WHERE nama_bahan = v_bahan;
    END LOOP;

    -- Insert transaksi (dengan metode_pembayaran)
    INSERT INTO public.transaksi (user_id, total_harga, status, metode_pembayaran)
    VALUES (p_user_id, v_total_harga, 'aktif', p_metode_pembayaran)
    RETURNING id INTO v_transaksi_id;

    -- Insert detail
    FOR v_item IN SELECT * FROM jsonb_array_elements(p_items)
    LOOP
        DECLARE v_detail_id INTEGER;
        BEGIN
            SELECT * INTO v_produk FROM public.produk WHERE id = (v_item->>'produk_id')::INTEGER;
            INSERT INTO public.detail_transaksi (transaksi_id, produk_id, qty, harga_satuan, subtotal)
            VALUES (v_transaksi_id, (v_item->>'produk_id')::INTEGER, (v_item->>'qty')::INTEGER,
                    v_produk.harga, v_produk.harga * (v_item->>'qty')::INTEGER)
            RETURNING id INTO v_detail_id;

            IF v_produk.varian = 'mix' THEN
                FOR v_bahan IN SELECT jsonb_array_elements_text(v_item->'mix_items')
                LOOP
                    INSERT INTO public.detail_mix (detail_transaksi_id, nama_bahan) VALUES (v_detail_id, v_bahan);
                END LOOP;
            END IF;
        END;
    END LOOP;

    RETURN jsonb_build_object(
        'transaksi_id', v_transaksi_id, 
        'total_harga', v_total_harga, 
        'metode_pembayaran', p_metode_pembayaran,
        'status', 'success'
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ============================================================
-- STEP 4: Update password_hash di public.users
-- (Supaya konsisten — password hash sekarang dikelola Supabase Auth)
-- ============================================================

UPDATE public.users 
SET password_hash = 'managed_by_supabase_auth'
WHERE username = 'owner';

-- ============================================================
-- VERIFIKASI: Jalankan query ini untuk memastikan setup berhasil
-- ============================================================

-- Cek user di auth.users
SELECT id, email, role FROM auth.users WHERE email = 'owner@pandapurchasing.com';

-- Cek kolom metode_pembayaran
SELECT column_name, data_type, column_default 
FROM information_schema.columns 
WHERE table_name = 'transaksi' AND column_name = 'metode_pembayaran';

-- Cek user di public.users
SELECT id, username, role, nama_lengkap, is_active FROM public.users;
