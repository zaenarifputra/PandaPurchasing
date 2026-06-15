-- ============================================================
-- 019: Fix worker registration for users.name compatibility
-- ============================================================
-- Some deployed client databases have a NOT NULL public.users.name column
-- alongside nama_lengkap. Keep both fields populated so worker registration
-- works across old and new schemas.

CREATE EXTENSION IF NOT EXISTS pgcrypto;

ALTER TABLE public.users
  ADD COLUMN IF NOT EXISTS email TEXT,
  ADD COLUMN IF NOT EXISTS no_telepon TEXT,
  ADD COLUMN IF NOT EXISTS name TEXT;

UPDATE public.users
SET name = COALESCE(
  NULLIF(trim(name), ''),
  NULLIF(trim(nama_lengkap), ''),
  NULLIF(trim(username), ''),
  id::TEXT
);

ALTER TABLE public.users
  ALTER COLUMN name SET NOT NULL;

CREATE UNIQUE INDEX IF NOT EXISTS users_no_telepon_unique
  ON public.users (no_telepon)
  WHERE no_telepon IS NOT NULL;

CREATE OR REPLACE FUNCTION public.handle_new_auth_user()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $handle_new_auth_user$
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
    NULLIF(trim(NEW.raw_user_meta_data ->> 'nama_lengkap'), ''),
    NULLIF(trim(NEW.raw_user_meta_data ->> 'name'), ''),
    v_username
  );

  INSERT INTO public.users (
    id,
    username,
    password_hash,
    role,
    nama_lengkap,
    name,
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
    v_name,
    true,
    lower(NEW.email),
    NEW.raw_user_meta_data ->> 'no_telepon'
  )
  ON CONFLICT (id) DO UPDATE SET
    username = EXCLUDED.username,
    role = EXCLUDED.role,
    nama_lengkap = EXCLUDED.nama_lengkap,
    name = EXCLUDED.name,
    email = EXCLUDED.email,
    no_telepon = EXCLUDED.no_telepon,
    updated_at = now();

  RETURN NEW;
END;
$handle_new_auth_user$;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_auth_user();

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
  v_name TEXT := trim(p_nama_lengkap);
  v_email TEXT := lower(trim(p_email));
  v_phone TEXT := NULLIF(trim(p_no_telepon), '');
  v_identity_id_type TEXT;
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

  IF v_name IS NULL OR length(v_name) < 2 THEN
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
      'nama_lengkap', v_name,
      'name', v_name,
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

  SELECT udt_name
  INTO v_identity_id_type
  FROM information_schema.columns
  WHERE table_schema = 'auth'
    AND table_name = 'identities'
    AND column_name = 'id';

  IF v_identity_id_type = 'uuid' THEN
    EXECUTE $sql$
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
        $1::uuid,
        $1::uuid,
        $2::text,
        jsonb_build_object('sub', $1::text, 'email', $2::text),
        'email',
        now(),
        now(),
        now()
      )
      ON CONFLICT (provider, provider_id) DO NOTHING
    $sql$ USING v_user_id, v_email;
  ELSE
    EXECUTE $sql$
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
        $1::text,
        $1::uuid,
        $2::text,
        jsonb_build_object('sub', $1::text, 'email', $2::text),
        'email',
        now(),
        now(),
        now()
      )
      ON CONFLICT (provider, provider_id) DO NOTHING
    $sql$ USING v_user_id, v_email;
  END IF;

  INSERT INTO public.users (
    id,
    username,
    password_hash,
    role,
    nama_lengkap,
    name,
    is_active,
    email,
    no_telepon
  )
  VALUES (
    v_user_id,
    v_username,
    'managed_by_supabase_auth',
    'pekerja',
    v_name,
    v_name,
    true,
    v_email,
    v_phone
  )
  ON CONFLICT (id) DO UPDATE SET
    username = EXCLUDED.username,
    password_hash = EXCLUDED.password_hash,
    role = EXCLUDED.role,
    nama_lengkap = EXCLUDED.nama_lengkap,
    name = EXCLUDED.name,
    is_active = EXCLUDED.is_active,
    email = EXCLUDED.email,
    no_telepon = EXCLUDED.no_telepon,
    updated_at = now()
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
AS $create_pekerja$
DECLARE
  v_user public.users;
  v_is_owner BOOLEAN;
  v_name TEXT := trim(p_nama_lengkap);
BEGIN
  IF auth.uid() IS NULL THEN
    RAISE EXCEPTION 'Authentication required';
  END IF;

  SELECT EXISTS (
    SELECT 1
    FROM public.users
    WHERE id = auth.uid()
      AND role = 'owner'
      AND is_active = true
  ) INTO v_is_owner;

  IF auth.uid() <> p_id AND NOT v_is_owner THEN
    RAISE EXCEPTION 'Only owner or the new user can create this profile';
  END IF;

  IF v_name IS NULL OR v_name = '' THEN
    v_name := lower(trim(p_username));
  END IF;

  INSERT INTO public.users (
    id,
    username,
    password_hash,
    role,
    nama_lengkap,
    name,
    is_active,
    email,
    no_telepon
  )
  VALUES (
    p_id,
    lower(trim(p_username)),
    COALESCE(p_password_hash, 'managed_by_supabase_auth'),
    'pekerja',
    v_name,
    v_name,
    COALESCE(p_is_active, true),
    lower(NULLIF(trim(p_email), '')),
    NULLIF(trim(p_no_telepon), '')
  )
  ON CONFLICT (id) DO UPDATE SET
    username = EXCLUDED.username,
    password_hash = EXCLUDED.password_hash,
    role = EXCLUDED.role,
    nama_lengkap = EXCLUDED.nama_lengkap,
    name = EXCLUDED.name,
    is_active = EXCLUDED.is_active,
    email = EXCLUDED.email,
    no_telepon = EXCLUDED.no_telepon,
    updated_at = now()
  RETURNING * INTO v_user;

  RETURN v_user;
END;
$create_pekerja$;

REVOKE ALL ON FUNCTION public.create_pekerja(
  UUID,
  TEXT,
  TEXT,
  TEXT,
  TEXT,
  BOOLEAN,
  TEXT,
  TEXT
) FROM PUBLIC;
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
