-- ============================================================
-- 003: RPC Functions — Transaksi Atomik
-- ============================================================

-- FUNCTION: buat_transaksi (Req 4, 6)
-- Optimized: uses set-based operations & bulk inserts via CTEs
-- to handle large transactions (>10 items) without PG lock/timeout.
CREATE OR REPLACE FUNCTION public.buat_transaksi(
    p_user_id UUID,
    p_items JSONB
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

    -- Phase 1: Validate all products & accumulate stock deductions in one pass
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

    -- Phase 2: Validate & lock stock (single pass over aggregated deductions)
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

    -- Phase 3: Bulk deduct stock
    UPDATE public.stok_bahan AS s
    SET jumlah = s.jumlah - (v_pengurangan->>s.nama_bahan)::INTEGER,
        updated_at = now()
    WHERE s.nama_bahan IN (SELECT jsonb_object_keys(v_pengurangan));

    -- Phase 4: Insert transaksi header
    INSERT INTO public.transaksi (user_id, total_harga, status)
    VALUES (p_user_id, v_total_harga, 'aktif')
    RETURNING id INTO v_transaksi_id;

    -- Phase 5: Bulk insert detail_transaksi + detail_mix via CTE
    WITH items_expanded AS (
        SELECT
            (item->>'produk_id')::INTEGER AS produk_id,
            (item->>'qty')::INTEGER AS qty,
            item->'mix_items' AS mix_items,
            p.harga,
            p.varian
        FROM jsonb_array_elements(p_items) AS item
        JOIN public.produk p ON p.id = (item->>'produk_id')::INTEGER
    ),
    inserted_details AS (
        INSERT INTO public.detail_transaksi (transaksi_id, produk_id, qty, harga_satuan, subtotal)
        SELECT
            v_transaksi_id,
            ie.produk_id,
            ie.qty,
            ie.harga,
            ie.harga * ie.qty
        FROM items_expanded ie
        RETURNING id, produk_id
    )
    INSERT INTO public.detail_mix (detail_transaksi_id, nama_bahan)
    SELECT
        id_detail.id,
        bahan.value
    FROM inserted_details id_detail
    JOIN items_expanded ie ON ie.produk_id = id_detail.produk_id AND ie.varian = 'mix'
    CROSS JOIN LATERAL jsonb_array_elements_text(ie.mix_items) AS bahan(value);

    RETURN jsonb_build_object('transaksi_id', v_transaksi_id, 'total_harga', v_total_harga, 'status', 'success');
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;


-- FUNCTION: batal_transaksi (Req 4 AC6, Req 7)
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
BEGIN
    SELECT * INTO v_transaksi FROM public.transaksi WHERE id = p_transaksi_id FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Transaksi tidak ditemukan'; END IF;

    SELECT role INTO v_user_role FROM public.users WHERE id = p_user_id;
    IF v_user_role = 'pekerja' AND v_transaksi.user_id != p_user_id THEN
        RAISE EXCEPTION 'Anda tidak memiliki akses untuk membatalkan transaksi ini';
    END IF;

    IF v_transaksi.status = 'dibatalkan' THEN
        RAISE EXCEPTION 'Transaksi sudah dibatalkan sebelumnya';
    END IF;

    FOR v_detail IN
        SELECT dt.*, p.tipe, p.varian FROM public.detail_transaksi dt
        JOIN public.produk p ON dt.produk_id = p.id WHERE dt.transaksi_id = p_transaksi_id
    LOOP
        IF v_detail.varian = 'mix' THEN
            FOR v_bahan IN SELECT nama_bahan FROM public.detail_mix WHERE detail_transaksi_id = v_detail.id
            LOOP
                UPDATE public.stok_bahan SET jumlah = jumlah + v_detail.qty, updated_at = now() WHERE nama_bahan = v_bahan;
            END LOOP;
        ELSE
            v_pengurangan := CASE WHEN v_detail.tipe = 'mentai' THEN 6 ELSE 4 END * v_detail.qty;
            UPDATE public.stok_bahan SET jumlah = jumlah + v_pengurangan, updated_at = now() WHERE nama_bahan = v_detail.varian;
        END IF;
    END LOOP;

    UPDATE public.transaksi SET status = 'dibatalkan', updated_at = now() WHERE id = p_transaksi_id;

    RETURN jsonb_build_object('transaksi_id', p_transaksi_id, 'status', 'dibatalkan', 'message', 'Transaksi berhasil dibatalkan');
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;


-- FUNCTION: edit_transaksi (Req 7 AC5)
CREATE OR REPLACE FUNCTION public.edit_transaksi(
    p_transaksi_id INTEGER,
    p_user_id UUID,
    p_items JSONB
) RETURNS JSONB AS $$
DECLARE
    v_transaksi RECORD;
    v_detail RECORD;
    v_bahan TEXT;
    v_faktor INTEGER;
    v_new_total INTEGER := 0;
    v_item JSONB;
    v_produk RECORD;
    v_pengurangan JSONB := '{}';
BEGIN
    -- Lock & validate
    SELECT * INTO v_transaksi FROM public.transaksi WHERE id = p_transaksi_id AND user_id = p_user_id FOR UPDATE;
    IF NOT FOUND THEN RAISE EXCEPTION 'Transaksi tidak ditemukan atau bukan milik Anda'; END IF;
    IF v_transaksi.status = 'dibatalkan' THEN RAISE EXCEPTION 'Tidak bisa mengedit transaksi yang sudah dibatalkan'; END IF;

    -- Rollback stok lama
    FOR v_detail IN
        SELECT dt.*, p.tipe, p.varian FROM public.detail_transaksi dt
        JOIN public.produk p ON dt.produk_id = p.id WHERE dt.transaksi_id = p_transaksi_id
    LOOP
        IF v_detail.varian = 'mix' THEN
            FOR v_bahan IN SELECT nama_bahan FROM public.detail_mix WHERE detail_transaksi_id = v_detail.id
            LOOP
                UPDATE public.stok_bahan SET jumlah = jumlah + v_detail.qty, updated_at = now() WHERE nama_bahan = v_bahan;
            END LOOP;
        ELSE
            v_faktor := CASE WHEN v_detail.tipe = 'mentai' THEN 6 ELSE 4 END;
            UPDATE public.stok_bahan SET jumlah = jumlah + (v_faktor * v_detail.qty), updated_at = now() WHERE nama_bahan = v_detail.varian;
        END IF;
    END LOOP;

    -- Hapus detail lama (CASCADE ke detail_mix)
    DELETE FROM public.detail_transaksi WHERE transaksi_id = p_transaksi_id;

    -- Hitung pengurangan stok baru
    FOR v_item IN SELECT * FROM jsonb_array_elements(p_items)
    LOOP
        SELECT * INTO v_produk FROM public.produk WHERE id = (v_item->>'produk_id')::INTEGER AND is_active = true;
        IF NOT FOUND THEN RAISE EXCEPTION 'Produk tidak ditemukan'; END IF;

        v_new_total := v_new_total + (v_produk.harga * (v_item->>'qty')::INTEGER);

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
            v_faktor := CASE WHEN v_produk.tipe = 'mentai' THEN 6 ELSE 4 END;
            v_pengurangan := jsonb_set(v_pengurangan, ARRAY[v_produk.varian],
                to_jsonb(COALESCE((v_pengurangan->>v_produk.varian)::INTEGER, 0) + (v_faktor * (v_item->>'qty')::INTEGER)));
        END IF;
    END LOOP;

    -- Validasi stok baru
    FOR v_bahan IN SELECT jsonb_object_keys(v_pengurangan)
    LOOP
        DECLARE v_stok INTEGER; v_butuh INTEGER;
        BEGIN
            SELECT jumlah INTO v_stok FROM public.stok_bahan WHERE nama_bahan = v_bahan FOR UPDATE;
            v_butuh := (v_pengurangan->>v_bahan)::INTEGER;
            IF v_stok < v_butuh THEN
                RAISE EXCEPTION 'Stok % tidak mencukupi (tersedia: % pcs, dibutuhkan: % pcs)', v_bahan, v_stok, v_butuh;
            END IF;
        END;
    END LOOP;

    -- Kurangi stok baru
    FOR v_bahan IN SELECT jsonb_object_keys(v_pengurangan)
    LOOP
        UPDATE public.stok_bahan SET jumlah = jumlah - (v_pengurangan->>v_bahan)::INTEGER, updated_at = now() WHERE nama_bahan = v_bahan;
    END LOOP;

    -- Insert detail baru
    FOR v_item IN SELECT * FROM jsonb_array_elements(p_items)
    LOOP
        DECLARE v_detail_id INTEGER;
        BEGIN
            SELECT * INTO v_produk FROM public.produk WHERE id = (v_item->>'produk_id')::INTEGER;
            INSERT INTO public.detail_transaksi (transaksi_id, produk_id, qty, harga_satuan, subtotal)
            VALUES (p_transaksi_id, (v_item->>'produk_id')::INTEGER, (v_item->>'qty')::INTEGER,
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

    -- Update total harga transaksi
    UPDATE public.transaksi SET total_harga = v_new_total, updated_at = now() WHERE id = p_transaksi_id;

    RETURN jsonb_build_object('transaksi_id', p_transaksi_id, 'total_harga', v_new_total, 'status', 'success');
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
