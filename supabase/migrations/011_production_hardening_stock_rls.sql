-- ============================================================
-- 011: Production hardening + stock-only items
-- ============================================================
-- Produk tetap untuk menu jual Dimsum. Saus/barang operasional hidup di
-- stok_bahan/restock_log/stok_rusak tanpa harga jual.

-- Allow custom stock names for sauces and operational goods.
DO $drop_stock_name_checks$
DECLARE
  v_constraint RECORD;
BEGIN
  FOR v_constraint IN
    SELECT conrelid::regclass AS table_name, conname
    FROM pg_constraint
    WHERE conrelid IN (
      'public.stok_bahan'::regclass,
      'public.restock_log'::regclass,
      'public.stok_rusak'::regclass
    )
      AND contype = 'c'
      AND pg_get_constraintdef(oid) ILIKE '%nama_bahan%'
  LOOP
    EXECUTE format(
      'ALTER TABLE %s DROP CONSTRAINT IF EXISTS %I',
      v_constraint.table_name,
      v_constraint.conname
    );
  END LOOP;
END;
$drop_stock_name_checks$;

ALTER TABLE public.stok_bahan
  ADD COLUMN IF NOT EXISTS satuan TEXT DEFAULT 'pcs',
  ADD COLUMN IF NOT EXISTS kategori TEXT DEFAULT 'Dimsum';

UPDATE public.stok_bahan
SET satuan = COALESCE(NULLIF(satuan, ''), 'pcs'),
    kategori = CASE
      WHEN lower(replace(nama_bahan, '_', ' ')) SIMILAR TO '%(saus|sambal|chili|cabe|mayones|mayo)%' THEN 'Saus'
      WHEN lower(replace(nama_bahan, '_', ' ')) SIMILAR TO '%(kemasan|sumpit|tusuk|plastik|box|mika|sendok|garpu|tisu|cup|gelas|label)%' THEN 'Barang'
      ELSE COALESCE(NULLIF(kategori, ''), 'Dimsum')
    END;

ALTER TABLE public.stok_bahan
  ALTER COLUMN satuan SET NOT NULL,
  ALTER COLUMN kategori SET NOT NULL;

DO $add_stock_quantity_check$
BEGIN
  IF NOT EXISTS (
    SELECT 1
    FROM pg_constraint
    WHERE conname = 'stok_bahan_jumlah_non_negative'
      AND conrelid = 'public.stok_bahan'::regclass
  ) THEN
    ALTER TABLE public.stok_bahan
      ADD CONSTRAINT stok_bahan_jumlah_non_negative
      CHECK (jumlah >= 0) NOT VALID;
  END IF;
END;
$add_stock_quantity_check$;

-- Helper functions for non-recursive RLS policies.
CREATE OR REPLACE FUNCTION public.is_owner(p_user_id UUID)
RETURNS BOOLEAN
LANGUAGE sql
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.users
    WHERE id = p_user_id
      AND role = 'owner'
      AND is_active = true
  );
$$;

CREATE OR REPLACE FUNCTION public.is_active_user(p_user_id UUID)
RETURNS BOOLEAN
LANGUAGE sql
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.users
    WHERE id = p_user_id
      AND is_active = true
  );
$$;

REVOKE ALL ON FUNCTION public.is_owner(UUID) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.is_active_user(UUID) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.is_owner(UUID) TO authenticated;
GRANT EXECUTE ON FUNCTION public.is_active_user(UUID) TO authenticated;

-- Re-enable RLS after older development migration disabled it.
ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.produk ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.stok_bahan ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.transaksi ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.detail_transaksi ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.detail_mix ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.restock_log ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.stok_rusak ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.app_notifications ENABLE ROW LEVEL SECURITY;

GRANT USAGE ON SCHEMA public TO authenticated;
GRANT SELECT ON public.users TO authenticated;
GRANT SELECT, INSERT, UPDATE ON public.produk TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.stok_bahan TO authenticated;
GRANT SELECT, INSERT, UPDATE ON public.transaksi TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.detail_transaksi TO authenticated;
GRANT SELECT, INSERT, DELETE ON public.detail_mix TO authenticated;
GRANT SELECT, INSERT, UPDATE, DELETE ON public.restock_log TO authenticated;
GRANT SELECT, INSERT, DELETE ON public.stok_rusak TO authenticated;
GRANT SELECT, INSERT, DELETE ON public.app_notifications TO authenticated;

GRANT USAGE, SELECT ON SEQUENCE public.produk_id_seq TO authenticated;
GRANT USAGE, SELECT ON SEQUENCE public.stok_bahan_id_seq TO authenticated;
GRANT USAGE, SELECT ON SEQUENCE public.transaksi_id_seq TO authenticated;
GRANT USAGE, SELECT ON SEQUENCE public.detail_transaksi_id_seq TO authenticated;
GRANT USAGE, SELECT ON SEQUENCE public.detail_mix_id_seq TO authenticated;
GRANT USAGE, SELECT ON SEQUENCE public.restock_log_id_seq TO authenticated;
GRANT USAGE, SELECT ON SEQUENCE public.stok_rusak_id_seq TO authenticated;
GRANT USAGE, SELECT ON SEQUENCE public.app_notifications_id_seq TO authenticated;

-- Drop existing policies in a deterministic way.
DO $drop_existing_policies$
DECLARE
  v_policy RECORD;
BEGIN
  FOR v_policy IN
    SELECT schemaname, tablename, policyname
    FROM pg_policies
    WHERE schemaname = 'public'
      AND tablename IN (
        'users',
        'produk',
        'stok_bahan',
        'transaksi',
        'detail_transaksi',
        'detail_mix',
        'restock_log',
        'stok_rusak',
        'app_notifications'
      )
  LOOP
    EXECUTE format(
      'DROP POLICY IF EXISTS %I ON %I.%I',
      v_policy.policyname,
      v_policy.schemaname,
      v_policy.tablename
    );
  END LOOP;
END;
$drop_existing_policies$;

-- USERS
CREATE POLICY users_select_self_or_owner ON public.users
  FOR SELECT TO authenticated
  USING (id = auth.uid() OR public.is_owner(auth.uid()));

CREATE POLICY users_update_self_or_owner ON public.users
  FOR UPDATE TO authenticated
  USING (id = auth.uid() OR public.is_owner(auth.uid()))
  WITH CHECK (id = auth.uid() OR public.is_owner(auth.uid()));

-- PRODUK: menu jual, owner manages, authenticated app users read.
CREATE POLICY produk_select_authenticated ON public.produk
  FOR SELECT TO authenticated
  USING (true);

CREATE POLICY produk_insert_owner ON public.produk
  FOR INSERT TO authenticated
  WITH CHECK (public.is_owner(auth.uid()));

CREATE POLICY produk_update_owner ON public.produk
  FOR UPDATE TO authenticated
  USING (public.is_owner(auth.uid()))
  WITH CHECK (public.is_owner(auth.uid()));

-- STOK: owner manages stock/restock, pekerja only reads for checkout visibility.
CREATE POLICY stok_select_authenticated ON public.stok_bahan
  FOR SELECT TO authenticated
  USING (true);

CREATE POLICY stok_insert_owner ON public.stok_bahan
  FOR INSERT TO authenticated
  WITH CHECK (public.is_owner(auth.uid()));

CREATE POLICY stok_update_owner ON public.stok_bahan
  FOR UPDATE TO authenticated
  USING (public.is_owner(auth.uid()))
  WITH CHECK (public.is_owner(auth.uid()));

CREATE POLICY stok_delete_owner ON public.stok_bahan
  FOR DELETE TO authenticated
  USING (public.is_owner(auth.uid()));

-- TRANSAKSI
CREATE POLICY transaksi_select_self_or_owner ON public.transaksi
  FOR SELECT TO authenticated
  USING (user_id = auth.uid() OR public.is_owner(auth.uid()));

CREATE POLICY transaksi_insert_self_or_owner ON public.transaksi
  FOR INSERT TO authenticated
  WITH CHECK (user_id = auth.uid() OR public.is_owner(auth.uid()));

CREATE POLICY transaksi_update_self_or_owner ON public.transaksi
  FOR UPDATE TO authenticated
  USING (user_id = auth.uid() OR public.is_owner(auth.uid()))
  WITH CHECK (user_id = auth.uid() OR public.is_owner(auth.uid()));

-- DETAIL TRANSAKSI
CREATE POLICY detail_transaksi_select_related ON public.detail_transaksi
  FOR SELECT TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.transaksi t
      WHERE t.id = detail_transaksi.transaksi_id
        AND (t.user_id = auth.uid() OR public.is_owner(auth.uid()))
    )
  );

CREATE POLICY detail_transaksi_insert_related ON public.detail_transaksi
  FOR INSERT TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.transaksi t
      WHERE t.id = detail_transaksi.transaksi_id
        AND (t.user_id = auth.uid() OR public.is_owner(auth.uid()))
    )
  );

CREATE POLICY detail_transaksi_update_related ON public.detail_transaksi
  FOR UPDATE TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.transaksi t
      WHERE t.id = detail_transaksi.transaksi_id
        AND (t.user_id = auth.uid() OR public.is_owner(auth.uid()))
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1 FROM public.transaksi t
      WHERE t.id = detail_transaksi.transaksi_id
        AND (t.user_id = auth.uid() OR public.is_owner(auth.uid()))
    )
  );

CREATE POLICY detail_transaksi_delete_related ON public.detail_transaksi
  FOR DELETE TO authenticated
  USING (
    EXISTS (
      SELECT 1 FROM public.transaksi t
      WHERE t.id = detail_transaksi.transaksi_id
        AND (t.user_id = auth.uid() OR public.is_owner(auth.uid()))
    )
  );

-- DETAIL MIX remains tied to transaction detail access.
CREATE POLICY detail_mix_select_related ON public.detail_mix
  FOR SELECT TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.detail_transaksi dt
      JOIN public.transaksi t ON t.id = dt.transaksi_id
      WHERE dt.id = detail_mix.detail_transaksi_id
        AND (t.user_id = auth.uid() OR public.is_owner(auth.uid()))
    )
  );

CREATE POLICY detail_mix_insert_related ON public.detail_mix
  FOR INSERT TO authenticated
  WITH CHECK (
    EXISTS (
      SELECT 1
      FROM public.detail_transaksi dt
      JOIN public.transaksi t ON t.id = dt.transaksi_id
      WHERE dt.id = detail_mix.detail_transaksi_id
        AND (t.user_id = auth.uid() OR public.is_owner(auth.uid()))
    )
  );

CREATE POLICY detail_mix_delete_related ON public.detail_mix
  FOR DELETE TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.detail_transaksi dt
      JOIN public.transaksi t ON t.id = dt.transaksi_id
      WHERE dt.id = detail_mix.detail_transaksi_id
        AND (t.user_id = auth.uid() OR public.is_owner(auth.uid()))
    )
  );

-- RESTOCK / DAMAGED STOCK / NOTIFICATIONS are owner-only.
CREATE POLICY restock_log_owner_all ON public.restock_log
  FOR ALL TO authenticated
  USING (public.is_owner(auth.uid()))
  WITH CHECK (public.is_owner(auth.uid()));

CREATE POLICY stok_rusak_owner_all ON public.stok_rusak
  FOR ALL TO authenticated
  USING (public.is_owner(auth.uid()))
  WITH CHECK (public.is_owner(auth.uid()));

CREATE POLICY app_notifications_owner_all ON public.app_notifications
  FOR ALL TO authenticated
  USING (public.is_owner(auth.uid()))
  WITH CHECK (public.is_owner(auth.uid()));

-- Public worker self-registration is allowed, but the RPC can only create
-- active pekerja accounts. Authenticated non-owner users cannot create more
-- accounts from inside the app.
CREATE OR REPLACE FUNCTION public.create_auth_pekerja(
  p_username TEXT,
  p_nama_lengkap TEXT,
  p_email TEXT,
  p_password TEXT,
  p_no_telepon TEXT DEFAULT NULL
)
RETURNS public.users
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, auth, extensions
AS $create_auth_pekerja$
DECLARE
  v_user_id UUID := gen_random_uuid();
  v_username TEXT := lower(trim(p_username));
  v_email TEXT := lower(trim(p_email));
  v_phone TEXT := NULLIF(trim(p_no_telepon), '');
  v_profile public.users;
BEGIN
  IF auth.uid() IS NOT NULL AND NOT public.is_owner(auth.uid()) THEN
    RAISE EXCEPTION 'Only owner or public registration can create worker accounts';
  END IF;

  IF v_username IS NULL OR v_username = '' THEN
    RAISE EXCEPTION 'Username wajib diisi';
  END IF;

  IF v_username !~ '^[a-z0-9_]{3,32}$' THEN
    RAISE EXCEPTION 'Username hanya boleh huruf kecil, angka, dan underscore (3-32 karakter)';
  END IF;

  IF p_nama_lengkap IS NULL OR length(trim(p_nama_lengkap)) < 2 THEN
    RAISE EXCEPTION 'Nama lengkap wajib diisi';
  END IF;

  IF v_email IS NULL OR v_email = '' THEN
    RAISE EXCEPTION 'Email login wajib diisi';
  END IF;

  IF p_password IS NULL OR length(p_password) < 8 THEN
    RAISE EXCEPTION 'Password minimal 8 karakter';
  END IF;

  IF v_phone IS NULL THEN
    RAISE EXCEPTION 'Nomor HP wajib diisi';
  END IF;

  IF EXISTS (SELECT 1 FROM auth.users WHERE lower(email) = v_email) THEN
    RAISE EXCEPTION 'Email sudah terdaftar';
  END IF;

  IF EXISTS (SELECT 1 FROM public.users WHERE username = v_username) THEN
    RAISE EXCEPTION 'Username sudah digunakan';
  END IF;

  IF EXISTS (SELECT 1 FROM public.users WHERE no_telepon = v_phone) THEN
    RAISE EXCEPTION 'Nomor HP sudah terdaftar';
  END IF;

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
    email_change,
    email_change_token_new,
    recovery_token
  )
  VALUES (
    v_user_id,
    '00000000-0000-0000-0000-000000000000',
    v_email,
    crypt(p_password, gen_salt('bf')),
    now(),
    jsonb_build_object('provider', 'email', 'providers', jsonb_build_array('email')),
    jsonb_build_object(
      'role', 'pekerja',
      'username', v_username,
      'nama_lengkap', trim(p_nama_lengkap),
      'no_telepon', v_phone
    ),
    'authenticated',
    'authenticated',
    now(),
    now(),
    '',
    '',
    '',
    ''
  );

  INSERT INTO auth.identities (
    id,
    user_id,
    provider_id,
    identity_data,
    provider,
    last_sign_in_at,
    created_at,
    updated_at
  )
  VALUES (
    v_user_id::TEXT,
    v_user_id,
    v_email,
    jsonb_build_object('sub', v_user_id::TEXT, 'email', v_email),
    'email',
    now(),
    now(),
    now()
  );

  INSERT INTO public.users (
    id,
    username,
    password_hash,
    role,
    nama_lengkap,
    is_active,
    email,
    no_telepon
  )
  VALUES (
    v_user_id,
    v_username,
    'managed_by_supabase_auth',
    'pekerja',
    trim(p_nama_lengkap),
    true,
    v_email,
    v_phone
  )
  RETURNING * INTO v_profile;

  RETURN v_profile;
END;
$create_auth_pekerja$;

REVOKE ALL ON FUNCTION public.create_auth_pekerja(
  TEXT,
  TEXT,
  TEXT,
  TEXT,
  TEXT
) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.create_auth_pekerja(
  TEXT,
  TEXT,
  TEXT,
  TEXT,
  TEXT
) TO anon, authenticated;

-- Direct password reset is no longer anonymous.
CREATE OR REPLACE FUNCTION public.reset_user_password_direct(
  p_user_id UUID,
  p_new_password TEXT
)
RETURNS VOID
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, auth, extensions
AS $reset_user_password_direct$
BEGIN
  IF auth.uid() IS NULL THEN
    RAISE EXCEPTION 'Authentication required';
  END IF;

  IF NOT (auth.uid() = p_user_id OR public.is_owner(auth.uid())) THEN
    RAISE EXCEPTION 'Only owner or the current user can reset this password';
  END IF;

  IF p_new_password IS NULL OR length(p_new_password) < 8 THEN
    RAISE EXCEPTION 'Password minimal 8 karakter';
  END IF;

  IF NOT public.is_active_user(p_user_id) THEN
    RAISE EXCEPTION 'Akun tidak ditemukan';
  END IF;

  UPDATE auth.users
  SET encrypted_password = crypt(p_new_password, gen_salt('bf')),
      updated_at = now()
  WHERE id = p_user_id;
END;
$reset_user_password_direct$;

REVOKE ALL ON FUNCTION public.reset_user_password_direct(UUID, TEXT)
  FROM PUBLIC, anon;
GRANT EXECUTE ON FUNCTION public.reset_user_password_direct(UUID, TEXT)
  TO authenticated;
