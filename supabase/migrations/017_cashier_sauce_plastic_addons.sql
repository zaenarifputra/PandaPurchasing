-- ============================================================
-- 017: Cashier sauce and plastic add-ons stock deduction
-- ============================================================
-- Kasir dapat memilih saus per item dan plastik per transaksi.
-- Keduanya disimpan sebagai catatan detail transaksi dan dikurangi dari
-- stok_bahan melalui payload item.extra_stock.

INSERT INTO public.stok_bahan (nama_bahan, jumlah, satuan, kategori)
VALUES
  ('saus_sambal', 0, 'pcs', 'Saus'),
  ('saus_mentai', 0, 'pcs', 'Saus'),
  ('chili_oil', 0, 'pcs', 'Saus'),
  ('mayones', 0, 'pcs', 'Saus'),
  ('saus_tomat', 0, 'pcs', 'Saus'),
  ('plastik_besar', 0, 'pcs', 'Barang'),
  ('plastik_kecil', 0, 'pcs', 'Barang')
ON CONFLICT (nama_bahan) DO UPDATE
SET satuan = EXCLUDED.satuan,
    kategori = EXCLUDED.kategori,
    updated_at = now();

CREATE OR REPLACE FUNCTION public.buat_transaksi(
    p_user_id UUID,
    p_items JSONB,
    p_metode_pembayaran TEXT DEFAULT 'tunai'
) RETURNS JSONB AS $$
DECLARE
    v_transaksi_id INTEGER;
    v_total_harga INTEGER := 0;
    v_item JSONB;
    v_extra JSONB;
    v_produk RECORD;
    v_pengurangan JSONB := '{}';
    v_bahan TEXT;
    v_qty INTEGER;
    v_extra_qty INTEGER;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM public.users WHERE id = p_user_id AND is_active = true) THEN
        RAISE EXCEPTION 'User tidak valid atau tidak aktif';
    END IF;

    FOR v_item IN SELECT * FROM jsonb_array_elements(p_items)
    LOOP
        v_qty := COALESCE((v_item->>'qty')::INTEGER, 0);
        IF v_qty <= 0 THEN
            RAISE EXCEPTION 'Qty transaksi tidak valid';
        END IF;

        SELECT * INTO v_produk FROM public.produk
        WHERE id = (v_item->>'produk_id')::INTEGER AND is_active = true;
        IF NOT FOUND THEN RAISE EXCEPTION 'Produk tidak ditemukan'; END IF;

        v_total_harga := v_total_harga + (v_produk.harga * v_qty);

        IF v_produk.varian = 'mix' THEN
            IF COALESCE(jsonb_array_length(v_item->'mix_items'), 0) != 4 THEN
                RAISE EXCEPTION 'Mix harus terdiri dari tepat 4 bahan berbeda';
            END IF;
            FOR v_bahan IN SELECT jsonb_array_elements_text(v_item->'mix_items')
            LOOP
                v_pengurangan := jsonb_set(
                    v_pengurangan,
                    ARRAY[v_bahan],
                    to_jsonb(COALESCE((v_pengurangan->>v_bahan)::INTEGER, 0) + v_qty),
                    true
                );
            END LOOP;
        ELSE
            DECLARE v_faktor INTEGER;
            BEGIN
                v_faktor := CASE WHEN v_produk.tipe = 'mentai' THEN 6 ELSE 4 END;
                v_pengurangan := jsonb_set(
                    v_pengurangan,
                    ARRAY[v_produk.varian],
                    to_jsonb(COALESCE((v_pengurangan->>v_produk.varian)::INTEGER, 0) + (v_faktor * v_qty)),
                    true
                );
            END;
        END IF;

        IF (v_item ? 'extra_stock') AND jsonb_typeof(v_item->'extra_stock') = 'array' THEN
            FOR v_extra IN SELECT * FROM jsonb_array_elements(v_item->'extra_stock')
            LOOP
                v_bahan := NULLIF(TRIM(v_extra->>'nama_bahan'), '');
                v_extra_qty := COALESCE((v_extra->>'qty')::INTEGER, 0);
                IF v_bahan IS NULL OR v_extra_qty <= 0 THEN
                    RAISE EXCEPTION 'Data stok tambahan tidak valid';
                END IF;

                v_pengurangan := jsonb_set(
                    v_pengurangan,
                    ARRAY[v_bahan],
                    to_jsonb(COALESCE((v_pengurangan->>v_bahan)::INTEGER, 0) + v_extra_qty),
                    true
                );
            END LOOP;
        END IF;
    END LOOP;

    FOR v_bahan IN SELECT jsonb_object_keys(v_pengurangan)
    LOOP
        DECLARE
            v_stok_tersedia INTEGER;
            v_stok_dibutuhkan INTEGER;
        BEGIN
            SELECT jumlah INTO v_stok_tersedia
            FROM public.stok_bahan
            WHERE nama_bahan = v_bahan
            FOR UPDATE;

            v_stok_dibutuhkan := (v_pengurangan->>v_bahan)::INTEGER;
            IF v_stok_tersedia IS NULL THEN
                RAISE EXCEPTION 'Stok % belum tersedia', v_bahan;
            END IF;
            IF v_stok_tersedia < v_stok_dibutuhkan THEN
                RAISE EXCEPTION 'Stok % tidak mencukupi (tersedia: % pcs, dibutuhkan: % pcs)', v_bahan, v_stok_tersedia, v_stok_dibutuhkan;
            END IF;
        END;
    END LOOP;

    FOR v_bahan IN SELECT jsonb_object_keys(v_pengurangan)
    LOOP
        UPDATE public.stok_bahan
        SET jumlah = jumlah - (v_pengurangan->>v_bahan)::INTEGER,
            updated_at = now()
        WHERE nama_bahan = v_bahan;
    END LOOP;

    INSERT INTO public.transaksi (user_id, total_harga, status, metode_pembayaran)
    VALUES (p_user_id, v_total_harga, 'aktif', p_metode_pembayaran)
    RETURNING id INTO v_transaksi_id;

    FOR v_item IN SELECT * FROM jsonb_array_elements(p_items)
    LOOP
        DECLARE v_detail_id INTEGER;
        BEGIN
            SELECT * INTO v_produk FROM public.produk WHERE id = (v_item->>'produk_id')::INTEGER;
            INSERT INTO public.detail_transaksi (transaksi_id, produk_id, qty, harga_satuan, subtotal, catatan)
            VALUES (
                v_transaksi_id,
                (v_item->>'produk_id')::INTEGER,
                (v_item->>'qty')::INTEGER,
                v_produk.harga,
                v_produk.harga * (v_item->>'qty')::INTEGER,
                v_item->>'catatan'
            )
            RETURNING id INTO v_detail_id;

            IF v_produk.varian = 'mix' THEN
                FOR v_bahan IN SELECT jsonb_array_elements_text(v_item->'mix_items')
                LOOP
                    INSERT INTO public.detail_mix (detail_transaksi_id, nama_bahan)
                    VALUES (v_detail_id, v_bahan);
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

CREATE OR REPLACE FUNCTION public.batal_transaksi(
    p_transaksi_id INTEGER,
    p_user_id UUID
) RETURNS JSONB AS $$
DECLARE
    v_transaksi RECORD;
    v_detail RECORD;
    v_bahan TEXT;
    v_pengurangan INTEGER;
    v_user_role TEXT;
    v_catatan TEXT;
BEGIN
    SELECT * INTO v_transaksi
    FROM public.transaksi
    WHERE id = p_transaksi_id
    FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Transaksi tidak ditemukan'; END IF;

    SELECT role INTO v_user_role FROM public.users WHERE id = p_user_id;
    IF v_user_role = 'pekerja' AND v_transaksi.user_id != p_user_id THEN
        RAISE EXCEPTION 'Anda tidak memiliki akses untuk membatalkan transaksi ini';
    END IF;

    IF v_transaksi.status = 'dibatalkan' THEN
        RAISE EXCEPTION 'Transaksi sudah dibatalkan sebelumnya';
    END IF;

    FOR v_detail IN
        SELECT dt.*, p.tipe, p.varian
        FROM public.detail_transaksi dt
        JOIN public.produk p ON dt.produk_id = p.id
        WHERE dt.transaksi_id = p_transaksi_id
    LOOP
        IF v_detail.varian = 'mix' THEN
            FOR v_bahan IN SELECT nama_bahan FROM public.detail_mix WHERE detail_transaksi_id = v_detail.id
            LOOP
                UPDATE public.stok_bahan
                SET jumlah = jumlah + v_detail.qty,
                    updated_at = now()
                WHERE nama_bahan = v_bahan;
            END LOOP;
        ELSE
            v_pengurangan := CASE WHEN v_detail.tipe = 'mentai' THEN 6 ELSE 4 END * v_detail.qty;
            UPDATE public.stok_bahan
            SET jumlah = jumlah + v_pengurangan,
                updated_at = now()
            WHERE nama_bahan = v_detail.varian;
        END IF;

        v_catatan := lower(COALESCE(v_detail.catatan, ''));
        IF v_catatan LIKE '%saus: saus sambal%' THEN
            UPDATE public.stok_bahan SET jumlah = jumlah + v_detail.qty, updated_at = now() WHERE nama_bahan = 'saus_sambal';
        END IF;
        IF v_catatan LIKE '%saus: saus mentai%' THEN
            UPDATE public.stok_bahan SET jumlah = jumlah + v_detail.qty, updated_at = now() WHERE nama_bahan = 'saus_mentai';
        END IF;
        IF v_catatan LIKE '%saus: chili oil%' THEN
            UPDATE public.stok_bahan SET jumlah = jumlah + v_detail.qty, updated_at = now() WHERE nama_bahan = 'chili_oil';
        END IF;
        IF v_catatan LIKE '%saus: mayones%' THEN
            UPDATE public.stok_bahan SET jumlah = jumlah + v_detail.qty, updated_at = now() WHERE nama_bahan = 'mayones';
        END IF;
        IF v_catatan LIKE '%saus: saus tomat%' THEN
            UPDATE public.stok_bahan SET jumlah = jumlah + v_detail.qty, updated_at = now() WHERE nama_bahan = 'saus_tomat';
        END IF;
        IF v_catatan LIKE '%plastik: plastik besar%' THEN
            UPDATE public.stok_bahan SET jumlah = jumlah + 1, updated_at = now() WHERE nama_bahan = 'plastik_besar';
        END IF;
        IF v_catatan LIKE '%plastik: plastik kecil%' THEN
            UPDATE public.stok_bahan SET jumlah = jumlah + 1, updated_at = now() WHERE nama_bahan = 'plastik_kecil';
        END IF;
    END LOOP;

    UPDATE public.transaksi
    SET status = 'dibatalkan',
        updated_at = now()
    WHERE id = p_transaksi_id;

    RETURN jsonb_build_object(
        'transaksi_id', p_transaksi_id,
        'status', 'dibatalkan',
        'message', 'Transaksi berhasil dibatalkan'
    );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

GRANT EXECUTE ON FUNCTION public.buat_transaksi(UUID, JSONB, TEXT) TO authenticated;
GRANT EXECUTE ON FUNCTION public.batal_transaksi(INTEGER, UUID) TO authenticated;
