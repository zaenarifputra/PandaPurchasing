-- ============================================================
-- 007: Worker registration profile sync
-- ============================================================
-- Idempotent migration for registering workers from the app.
-- It keeps public.users synced with Supabase Auth users and provides
-- a SECURITY DEFINER RPC that bypasses RLS safely.

ALTER TABLE public.users
  ADD COLUMN IF NOT EXISTS no_telepon TEXT;

CREATE EXTENSION IF NOT EXISTS pgcrypto;

UPDATE auth.users
SET confirmation_token = COALESCE(confirmation_token, ''),
    email_change = COALESCE(email_change, ''),
    email_change_token_new = COALESCE(email_change_token_new, ''),
    recovery_token = COALESCE(recovery_token, '')
WHERE confirmation_token IS NULL
   OR email_change IS NULL
   OR email_change_token_new IS NULL
   OR recovery_token IS NULL;

CREATE UNIQUE INDEX IF NOT EXISTS users_no_telepon_unique
  ON public.users (no_telepon)
  WHERE no_telepon IS NOT NULL;

DROP FUNCTION IF EXISTS public.get_user_by_username(TEXT);

CREATE OR REPLACE FUNCTION public.get_user_by_username(
  p_username TEXT
)
RETURNS public.users
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $get_user_by_username$
DECLARE
  v_user public.users;
BEGIN
  SELECT *
  INTO v_user
  FROM public.users
  WHERE username = lower(trim(p_username))
    AND is_active = true
  LIMIT 1;

  IF v_user.id IS NULL THEN
    RAISE EXCEPTION 'Username tidak ditemukan';
  END IF;

  RETURN v_user;
END;
$get_user_by_username$;

GRANT EXECUTE ON FUNCTION public.get_user_by_username(
  TEXT
) TO anon, authenticated;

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
AS $$
DECLARE
  v_owner BOOLEAN;
  v_user_id UUID := gen_random_uuid();
  v_username TEXT := lower(trim(p_username));
  v_email TEXT := lower(trim(p_email));
  v_profile public.users;
BEGIN
  IF auth.uid() IS NOT NULL THEN
    SELECT EXISTS (
      SELECT 1 FROM public.users
      WHERE id = auth.uid() AND role = 'owner' AND is_active = true
    ) INTO v_owner;

    IF NOT v_owner THEN
      RAISE EXCEPTION 'Only owner can register workers';
    END IF;
  END IF;

  IF v_username IS NULL OR v_username = '' THEN
    RAISE EXCEPTION 'Username wajib diisi';
  END IF;

  IF v_email IS NULL OR v_email = '' THEN
    RAISE EXCEPTION 'Email wajib diisi';
  END IF;

  IF EXISTS (SELECT 1 FROM auth.users WHERE lower(email) = v_email) THEN
    RAISE EXCEPTION 'Email sudah terdaftar';
  END IF;

  IF EXISTS (SELECT 1 FROM public.users WHERE username = v_username) THEN
    RAISE EXCEPTION 'Username sudah digunakan';
  END IF;

  IF p_no_telepon IS NOT NULL
     AND EXISTS (
       SELECT 1 FROM public.users
       WHERE no_telepon = NULLIF(trim(p_no_telepon), '')
     ) THEN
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
      'nama_lengkap', p_nama_lengkap,
      'no_telepon', p_no_telepon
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
    no_telepon
  )
  VALUES (
    v_user_id,
    v_username,
    'managed_by_supabase_auth',
    'pekerja',
    p_nama_lengkap,
    true,
    NULLIF(trim(p_no_telepon), '')
  )
  ON CONFLICT (id) DO UPDATE SET
    username = EXCLUDED.username,
    password_hash = EXCLUDED.password_hash,
    role = EXCLUDED.role,
    nama_lengkap = EXCLUDED.nama_lengkap,
    is_active = EXCLUDED.is_active,
    no_telepon = EXCLUDED.no_telepon,
    updated_at = now()
  RETURNING * INTO v_profile;

  RETURN v_profile;
END;
$$;

GRANT USAGE ON SCHEMA public TO anon, authenticated;

GRANT EXECUTE ON FUNCTION public.create_auth_pekerja(
  TEXT,
  TEXT,
  TEXT,
  TEXT,
  TEXT
) TO anon, authenticated;

CREATE OR REPLACE FUNCTION public.create_pekerja(
  p_id UUID,
  p_username TEXT,
  p_nama_lengkap TEXT,
  p_password_hash TEXT DEFAULT 'managed_by_supabase_auth',
  p_role TEXT DEFAULT 'pekerja',
  p_is_active BOOLEAN DEFAULT true,
  p_email TEXT DEFAULT NULL,
  p_no_telepon TEXT DEFAULT NULL
)
RETURNS public.users
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_user public.users;
  v_is_owner BOOLEAN;
BEGIN
  IF auth.uid() IS NULL THEN
    RAISE EXCEPTION 'Authentication required';
  END IF;

  SELECT EXISTS (
    SELECT 1 FROM public.users
    WHERE id = auth.uid() AND role = 'owner' AND is_active = true
  ) INTO v_is_owner;

  IF auth.uid() <> p_id AND NOT v_is_owner THEN
    RAISE EXCEPTION 'Only owner or the new user can create this profile';
  END IF;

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
    p_id,
    lower(trim(p_username)),
    COALESCE(p_password_hash, 'managed_by_supabase_auth'),
    'pekerja',
    p_nama_lengkap,
    COALESCE(p_is_active, true),
    lower(NULLIF(trim(p_email), '')),
    NULLIF(trim(p_no_telepon), '')
  )
  ON CONFLICT (id) DO UPDATE SET
    username = EXCLUDED.username,
    nama_lengkap = EXCLUDED.nama_lengkap,
    role = EXCLUDED.role,
    is_active = EXCLUDED.is_active,
    email = EXCLUDED.email,
    no_telepon = EXCLUDED.no_telepon,
    updated_at = now()
  RETURNING * INTO v_user;

  RETURN v_user;
END;
$$;

GRANT EXECUTE ON FUNCTION public.create_pekerja(
  UUID,
  TEXT,
  TEXT,
  TEXT,
  TEXT,
  BOOLEAN,
  TEXT,
  TEXT
) TO authenticated;

CREATE OR REPLACE FUNCTION public.handle_new_auth_user()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_username TEXT;
  v_name TEXT;
BEGIN
  v_username := COALESCE(
    NEW.raw_user_meta_data ->> 'username',
    split_part(NEW.email, '@', 1),
    NEW.id::TEXT
  );

  v_name := COALESCE(
    NEW.raw_user_meta_data ->> 'nama_lengkap',
    v_username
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
    NEW.id,
    lower(trim(v_username)),
    'managed_by_supabase_auth',
    COALESCE(NEW.raw_user_meta_data ->> 'role', 'pekerja'),
    v_name,
    true,
    lower(NEW.email),
    NEW.raw_user_meta_data ->> 'no_telepon'
  )
  ON CONFLICT (id) DO NOTHING;

  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_auth_user();

ALTER TABLE public.users REPLICA IDENTITY FULL;
ALTER TABLE public.transaksi REPLICA IDENTITY FULL;
ALTER TABLE public.restock_log REPLICA IDENTITY FULL;
ALTER TABLE public.stok_rusak REPLICA IDENTITY FULL;
ALTER TABLE public.produk REPLICA IDENTITY FULL;

DO $$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_publication WHERE pubname = 'supabase_realtime') THEN
    BEGIN
      ALTER PUBLICATION supabase_realtime ADD TABLE public.users;
    EXCEPTION WHEN duplicate_object THEN
      RAISE NOTICE 'users already exists in supabase_realtime publication';
    END;

    BEGIN
      ALTER PUBLICATION supabase_realtime ADD TABLE public.transaksi;
    EXCEPTION WHEN duplicate_object THEN
      RAISE NOTICE 'transaksi already exists in supabase_realtime publication';
    END;

    BEGIN
      ALTER PUBLICATION supabase_realtime ADD TABLE public.restock_log;
    EXCEPTION WHEN duplicate_object THEN
      RAISE NOTICE 'restock_log already exists in supabase_realtime publication';
    END;

    BEGIN
      ALTER PUBLICATION supabase_realtime ADD TABLE public.stok_rusak;
    EXCEPTION WHEN duplicate_object THEN
      RAISE NOTICE 'stok_rusak already exists in supabase_realtime publication';
    END;

    BEGIN
      ALTER PUBLICATION supabase_realtime ADD TABLE public.produk;
    EXCEPTION WHEN duplicate_object THEN
      RAISE NOTICE 'produk already exists in supabase_realtime publication';
    END;
  END IF;
END $$;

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
  IF p_new_password IS NULL OR length(p_new_password) < 8 THEN
    RAISE EXCEPTION 'Password minimal 8 karakter';
  END IF;

  IF NOT EXISTS (
    SELECT 1 FROM public.users
    WHERE id = p_user_id AND is_active = true
  ) THEN
    RAISE EXCEPTION 'Akun tidak ditemukan';
  END IF;

  UPDATE auth.users
  SET encrypted_password = crypt(p_new_password, gen_salt('bf')),
      updated_at = now()
  WHERE id = p_user_id;
END;
$reset_user_password_direct$;

GRANT EXECUTE ON FUNCTION public.reset_user_password_direct(
  UUID,
  TEXT
) TO anon, authenticated;

CREATE OR REPLACE FUNCTION public.get_user_by_phone_for_reset(
  p_no_telepon TEXT
)
RETURNS public.users
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $get_user_by_phone_for_reset$
DECLARE
  v_user public.users;
BEGIN
  SELECT *
  INTO v_user
  FROM public.users
  WHERE no_telepon = p_no_telepon
    AND is_active = true
  LIMIT 1;

  IF v_user.id IS NULL THEN
    RAISE EXCEPTION 'Nomor HP tidak ditemukan';
  END IF;

  RETURN v_user;
END;
$get_user_by_phone_for_reset$;

GRANT EXECUTE ON FUNCTION public.get_user_by_phone_for_reset(
  TEXT
) TO anon, authenticated;

ALTER TABLE public.produk ADD COLUMN IF NOT EXISTS deskripsi TEXT;

DO $drop_produk_varian_checks$
DECLARE
  v_constraint RECORD;
BEGIN
  FOR v_constraint IN
    SELECT conname
    FROM pg_constraint
    WHERE conrelid = 'public.produk'::regclass
      AND contype = 'c'
      AND pg_get_constraintdef(oid) ILIKE '%varian%'
  LOOP
    EXECUTE format('ALTER TABLE public.produk DROP CONSTRAINT IF EXISTS %I', v_constraint.conname);
  END LOOP;
END;
$drop_produk_varian_checks$;

CREATE TABLE IF NOT EXISTS public.app_notifications (
  id BIGSERIAL PRIMARY KEY,
  type TEXT NOT NULL,
  title TEXT NOT NULL,
  message TEXT NOT NULL,
  source_table TEXT,
  source_id TEXT,
  created_by UUID REFERENCES public.users(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

ALTER TABLE public.app_notifications ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.app_notifications REPLICA IDENTITY FULL;

DROP POLICY IF EXISTS app_notifications_select_owner ON public.app_notifications;
DROP POLICY IF EXISTS app_notifications_insert_owner ON public.app_notifications;
DROP POLICY IF EXISTS app_notifications_delete_owner ON public.app_notifications;

CREATE POLICY app_notifications_select_owner ON public.app_notifications
  FOR SELECT TO authenticated
  USING (
    EXISTS (SELECT 1 FROM public.users WHERE id = auth.uid() AND role = 'owner')
  );

CREATE POLICY app_notifications_insert_owner ON public.app_notifications
  FOR INSERT TO authenticated
  WITH CHECK (
    EXISTS (SELECT 1 FROM public.users WHERE id = auth.uid() AND role = 'owner')
  );

CREATE POLICY app_notifications_delete_owner ON public.app_notifications
  FOR DELETE TO authenticated
  USING (
    EXISTS (SELECT 1 FROM public.users WHERE id = auth.uid() AND role = 'owner')
  );

GRANT SELECT, INSERT, DELETE ON public.app_notifications TO authenticated;
GRANT USAGE, SELECT ON SEQUENCE public.app_notifications_id_seq TO authenticated;

DO $app_notifications_realtime$
BEGIN
  IF EXISTS (SELECT 1 FROM pg_publication WHERE pubname = 'supabase_realtime') THEN
    BEGIN
      ALTER PUBLICATION supabase_realtime ADD TABLE public.app_notifications;
    EXCEPTION WHEN duplicate_object THEN
      NULL;
    END;
  END IF;
END;
$app_notifications_realtime$;
