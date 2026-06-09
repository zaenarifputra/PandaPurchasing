-- ============================================================
-- 015: Restrict phone-based password reset lookup to workers
-- ============================================================
-- The free forgot-password flow is owner-assisted and intended only for
-- pekerja accounts. Owner passwords should not be discoverable through this
-- public phone lookup.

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
  v_digits TEXT := regexp_replace(COALESCE(p_no_telepon, ''), '[^0-9]', '', 'g');
  v_phone TEXT;
BEGIN
  IF v_digits = '' THEN
    RAISE EXCEPTION 'Nomor HP tidak ditemukan';
  END IF;

  IF left(v_digits, 2) = '62' THEN
    v_phone := '+' || v_digits;
  ELSIF left(v_digits, 1) = '0' THEN
    v_phone := '+62' || substring(v_digits FROM 2);
  ELSE
    v_phone := '+62' || v_digits;
  END IF;

  SELECT *
  INTO v_user
  FROM public.users
  WHERE role = 'pekerja'
    AND is_active = true
    AND (
      no_telepon = v_phone
      OR regexp_replace(COALESCE(no_telepon, ''), '[^0-9]', '', 'g') = v_digits
    )
  LIMIT 1;

  IF v_user.id IS NULL THEN
    RAISE EXCEPTION 'Nomor HP pekerja tidak ditemukan';
  END IF;

  RETURN v_user;
END;
$get_user_by_phone_for_reset$;

REVOKE ALL ON FUNCTION public.get_user_by_phone_for_reset(TEXT) FROM PUBLIC;
GRANT EXECUTE ON FUNCTION public.get_user_by_phone_for_reset(TEXT)
  TO anon, authenticated;
