-- ============================================================
-- 004: RPC Functions — Stok (Restock + Stok Rusak)
-- ============================================================

-- FUNCTION: restock_bahan (Req 10)
CREATE OR REPLACE FUNCTION public.restock_bahan(
    p_user_id UUID,
    p_items JSONB
) RETURNS JSONB AS $$
DECLARE
    v_bahan TEXT;
    v_jumlah INTEGER;
    v_stok_sebelum INTEGER;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM public.users WHERE id = p_user_id AND role = 'owner') THEN
        RAISE EXCEPTION 'Hanya Owner yang dapat melakukan restock';
    END IF;

    FOR v_bahan, v_jumlah IN SELECT key, value::INTEGER FROM jsonb_each_text(p_items)
    LOOP
        IF v_jumlah <= 0 THEN RAISE EXCEPTION 'Jumlah restock harus lebih dari 0'; END IF;

        SELECT jumlah INTO v_stok_sebelum FROM public.stok_bahan WHERE nama_bahan = v_bahan FOR UPDATE;

        UPDATE public.stok_bahan SET jumlah = jumlah + v_jumlah, updated_at = now() WHERE nama_bahan = v_bahan;

        INSERT INTO public.restock_log (user_id, nama_bahan, jumlah_tambah, stok_sebelum, stok_sesudah)
        VALUES (p_user_id, v_bahan, v_jumlah, v_stok_sebelum, v_stok_sebelum + v_jumlah);
    END LOOP;

    RETURN jsonb_build_object('status', 'success', 'message', 'Restock berhasil');
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;


-- FUNCTION: catat_stok_rusak (Req 11)
CREATE OR REPLACE FUNCTION public.catat_stok_rusak(
    p_user_id UUID,
    p_items JSONB,
    p_keterangan TEXT DEFAULT NULL
) RETURNS JSONB AS $$
DECLARE
    v_bahan TEXT;
    v_jumlah INTEGER;
    v_stok_sebelum INTEGER;
BEGIN
    IF NOT EXISTS (SELECT 1 FROM public.users WHERE id = p_user_id AND role = 'owner') THEN
        RAISE EXCEPTION 'Hanya Owner yang dapat mencatat stok rusak';
    END IF;

    FOR v_bahan, v_jumlah IN SELECT key, value::INTEGER FROM jsonb_each_text(p_items)
    LOOP
        IF v_jumlah <= 0 THEN RAISE EXCEPTION 'Jumlah stok rusak harus lebih dari 0'; END IF;

        SELECT jumlah INTO v_stok_sebelum FROM public.stok_bahan WHERE nama_bahan = v_bahan FOR UPDATE;

        IF v_stok_sebelum < v_jumlah THEN
            RAISE EXCEPTION 'Jumlah rusak melebihi stok % (tersedia: % pcs)', v_bahan, v_stok_sebelum;
        END IF;

        UPDATE public.stok_bahan SET jumlah = jumlah - v_jumlah, updated_at = now() WHERE nama_bahan = v_bahan;

        INSERT INTO public.stok_rusak (user_id, nama_bahan, jumlah_rusak, stok_sebelum, stok_sesudah, keterangan)
        VALUES (p_user_id, v_bahan, v_jumlah, v_stok_sebelum, v_stok_sebelum - v_jumlah, p_keterangan);
    END LOOP;

    RETURN jsonb_build_object('status', 'success', 'message', 'Stok rusak berhasil dicatat');
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
