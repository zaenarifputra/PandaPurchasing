-- ============================================================
-- 010: Add catatan column to detail_transaksi & Update RPC buat_transaksi
-- ============================================================

-- Alter table to add catatan column
ALTER TABLE public.detail_transaksi ADD COLUMN IF NOT EXISTS catatan TEXT;

-- Update RPC buat_transaksi to store catatan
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

    -- Insert transaksi
    INSERT INTO public.transaksi (user_id, total_harga, status, metode_pembayaran)
    VALUES (p_user_id, v_total_harga, 'aktif', p_metode_pembayaran)
    RETURNING id INTO v_transaksi_id;

    -- Insert detail
    FOR v_item IN SELECT * FROM jsonb_array_elements(p_items)
    LOOP
        DECLARE v_detail_id INTEGER;
        BEGIN
            SELECT * INTO v_produk FROM public.produk WHERE id = (v_item->>'produk_id')::INTEGER;
            INSERT INTO public.detail_transaksi (transaksi_id, produk_id, qty, harga_satuan, subtotal, catatan)
            VALUES (v_transaksi_id, (v_item->>'produk_id')::INTEGER, (v_item->>'qty')::INTEGER,
                    v_produk.harga, v_produk.harga * (v_item->>'qty')::INTEGER, v_item->>'catatan')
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
