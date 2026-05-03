-- ============================================================
-- 002: RLS — Enable + GRANT Privileges + Policies
-- ============================================================

ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.produk ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.stok_bahan ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.transaksi ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.detail_transaksi ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.detail_mix ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.restock_log ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.stok_rusak ENABLE ROW LEVEL SECURITY;

-- GRANT TABLE PRIVILEGES
GRANT SELECT ON public.users TO authenticated;
GRANT SELECT, UPDATE ON public.produk TO authenticated;
GRANT SELECT, UPDATE ON public.stok_bahan TO authenticated;
GRANT SELECT, INSERT, UPDATE ON public.transaksi TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.detail_transaksi TO authenticated;
GRANT SELECT, INSERT, DELETE ON public.detail_mix TO authenticated;
GRANT SELECT, INSERT ON public.restock_log TO authenticated;
GRANT SELECT, INSERT ON public.stok_rusak TO authenticated;

-- GRANT USAGE pada sequences (agar SERIAL/auto-increment bisa INSERT)
GRANT USAGE, SELECT ON SEQUENCE public.produk_id_seq TO authenticated;
GRANT USAGE, SELECT ON SEQUENCE public.stok_bahan_id_seq TO authenticated;
GRANT USAGE, SELECT ON SEQUENCE public.transaksi_id_seq TO authenticated;
GRANT USAGE, SELECT ON SEQUENCE public.detail_transaksi_id_seq TO authenticated;
GRANT USAGE, SELECT ON SEQUENCE public.detail_mix_id_seq TO authenticated;
GRANT USAGE, SELECT ON SEQUENCE public.restock_log_id_seq TO authenticated;
GRANT USAGE, SELECT ON SEQUENCE public.stok_rusak_id_seq TO authenticated;

GRANT SELECT ON public.produk TO anon;

-- === USERS ===
CREATE POLICY "users_select_own" ON public.users
    FOR SELECT USING (auth.uid() = id);
CREATE POLICY "users_select_owner" ON public.users
    FOR SELECT USING (
        EXISTS (SELECT 1 FROM public.users WHERE id = auth.uid() AND role = 'owner')
    );

-- === PRODUK ===
CREATE POLICY "produk_select_all" ON public.produk
    FOR SELECT USING (true);
CREATE POLICY "produk_update_owner" ON public.produk
    FOR UPDATE USING (
        EXISTS (SELECT 1 FROM public.users WHERE id = auth.uid() AND role = 'owner')
    );

-- === STOK BAHAN ===
CREATE POLICY "stok_select_authenticated" ON public.stok_bahan
    FOR SELECT USING (auth.role() = 'authenticated');
CREATE POLICY "stok_update_authenticated" ON public.stok_bahan
    FOR UPDATE USING (auth.role() = 'authenticated');

-- === TRANSAKSI ===
CREATE POLICY "transaksi_select" ON public.transaksi
    FOR SELECT USING (
        user_id = auth.uid() OR
        EXISTS (SELECT 1 FROM public.users WHERE id = auth.uid() AND role = 'owner')
    );
CREATE POLICY "transaksi_insert" ON public.transaksi
    FOR INSERT WITH CHECK (user_id = auth.uid());
CREATE POLICY "transaksi_update_own" ON public.transaksi
    FOR UPDATE USING (user_id = auth.uid());
CREATE POLICY "transaksi_update_owner" ON public.transaksi
    FOR UPDATE USING (
        EXISTS (SELECT 1 FROM public.users WHERE id = auth.uid() AND role = 'owner')
    );

-- === DETAIL TRANSAKSI ===
CREATE POLICY "detail_transaksi_select" ON public.detail_transaksi
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM public.transaksi t
            WHERE t.id = detail_transaksi.transaksi_id
            AND (t.user_id = auth.uid() OR EXISTS (SELECT 1 FROM public.users WHERE id = auth.uid() AND role = 'owner'))
        )
    );
CREATE POLICY "detail_transaksi_insert" ON public.detail_transaksi
    FOR INSERT WITH CHECK (
        EXISTS (SELECT 1 FROM public.transaksi WHERE id = detail_transaksi.transaksi_id AND user_id = auth.uid())
    );
CREATE POLICY "detail_transaksi_update" ON public.detail_transaksi
    FOR UPDATE USING (
        EXISTS (SELECT 1 FROM public.transaksi t WHERE t.id = detail_transaksi.transaksi_id AND t.user_id = auth.uid())
    );
CREATE POLICY "detail_transaksi_delete" ON public.detail_transaksi
    FOR DELETE USING (
        EXISTS (SELECT 1 FROM public.transaksi t WHERE t.id = detail_transaksi.transaksi_id AND t.user_id = auth.uid())
    );

-- === DETAIL MIX ===
CREATE POLICY "detail_mix_select" ON public.detail_mix
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM public.detail_transaksi dt
            JOIN public.transaksi t ON dt.transaksi_id = t.id
            WHERE dt.id = detail_mix.detail_transaksi_id
            AND (t.user_id = auth.uid() OR EXISTS (SELECT 1 FROM public.users WHERE id = auth.uid() AND role = 'owner'))
        )
    );
CREATE POLICY "detail_mix_insert" ON public.detail_mix
    FOR INSERT WITH CHECK (
        EXISTS (
            SELECT 1 FROM public.detail_transaksi dt
            JOIN public.transaksi t ON dt.transaksi_id = t.id
            WHERE dt.id = detail_mix.detail_transaksi_id AND t.user_id = auth.uid()
        )
    );
CREATE POLICY "detail_mix_delete" ON public.detail_mix
    FOR DELETE USING (
        EXISTS (
            SELECT 1 FROM public.detail_transaksi dt
            JOIN public.transaksi t ON dt.transaksi_id = t.id
            WHERE dt.id = detail_mix.detail_transaksi_id AND t.user_id = auth.uid()
        )
    );

-- === RESTOCK LOG ===
CREATE POLICY "restock_log_select_owner" ON public.restock_log
    FOR SELECT USING (EXISTS (SELECT 1 FROM public.users WHERE id = auth.uid() AND role = 'owner'));
CREATE POLICY "restock_log_insert_owner" ON public.restock_log
    FOR INSERT WITH CHECK (EXISTS (SELECT 1 FROM public.users WHERE id = auth.uid() AND role = 'owner'));

-- === STOK RUSAK ===
CREATE POLICY "stok_rusak_select_owner" ON public.stok_rusak
    FOR SELECT USING (EXISTS (SELECT 1 FROM public.users WHERE id = auth.uid() AND role = 'owner'));
CREATE POLICY "stok_rusak_insert_owner" ON public.stok_rusak
    FOR INSERT WITH CHECK (EXISTS (SELECT 1 FROM public.users WHERE id = auth.uid() AND role = 'owner'));
