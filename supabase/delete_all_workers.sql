-- ============================================================
-- DELETE ALL WORKER ACCOUNTS
-- Jalankan di Supabase Dashboard > SQL Editor.
-- Script ini hanya menghapus user dengan role = 'pekerja'.
-- Owner tidak dihapus.
-- ============================================================

BEGIN;

CREATE TEMP TABLE tmp_workers_to_delete ON COMMIT DROP AS
SELECT id, username, email, no_telepon
FROM public.users
WHERE role = 'pekerja';

DO $validate_delete_workers$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM public.users WHERE role = 'owner') THEN
    RAISE EXCEPTION 'Tidak ada owner. Batalkan hapus karyawan.';
  END IF;
END;
$validate_delete_workers$;

-- Pindahkan referensi data historis ke salah satu owner agar FK tidak gagal.
-- Catatan: riwayat transaksi/log lama tidak hilang, tapi nama pembuatnya akan
-- mengikuti owner pengganti setelah akun pekerja dihapus.
UPDATE public.transaksi
SET user_id = (SELECT id FROM public.users WHERE role = 'owner' ORDER BY created_at LIMIT 1)
WHERE user_id IN (SELECT id FROM tmp_workers_to_delete);

UPDATE public.restock_log
SET user_id = (SELECT id FROM public.users WHERE role = 'owner' ORDER BY created_at LIMIT 1)
WHERE user_id IN (SELECT id FROM tmp_workers_to_delete);

UPDATE public.stok_rusak
SET user_id = (SELECT id FROM public.users WHERE role = 'owner' ORDER BY created_at LIMIT 1)
WHERE user_id IN (SELECT id FROM tmp_workers_to_delete);

DO $clear_optional_worker_references$
BEGIN
  IF to_regclass('public.app_notifications') IS NOT NULL
     AND EXISTS (
       SELECT 1
       FROM information_schema.columns
       WHERE table_schema = 'public'
         AND table_name = 'app_notifications'
         AND column_name = 'created_by'
     ) THEN
    UPDATE public.app_notifications
    SET created_by = NULL
    WHERE created_by IN (SELECT id FROM tmp_workers_to_delete);
  END IF;
END;
$clear_optional_worker_references$;

-- Hapus data auth Supabase agar karyawan lama tidak bisa login lagi.
DO $delete_worker_auth_rows$
BEGIN
  IF to_regclass('auth.identities') IS NOT NULL THEN
    DELETE FROM auth.identities
    WHERE user_id::text IN (SELECT id::text FROM tmp_workers_to_delete);
  END IF;

  IF to_regclass('auth.sessions') IS NOT NULL THEN
    DELETE FROM auth.sessions
    WHERE user_id::text IN (SELECT id::text FROM tmp_workers_to_delete);
  END IF;

  IF to_regclass('auth.refresh_tokens') IS NOT NULL
     AND EXISTS (
       SELECT 1
       FROM information_schema.columns
       WHERE table_schema = 'auth'
         AND table_name = 'refresh_tokens'
         AND column_name = 'user_id'
     ) THEN
    DELETE FROM auth.refresh_tokens
    WHERE user_id::text IN (SELECT id::text FROM tmp_workers_to_delete);
  END IF;
END;
$delete_worker_auth_rows$;

DELETE FROM auth.users
WHERE id IN (SELECT id FROM tmp_workers_to_delete);

DELETE FROM public.users
WHERE id IN (SELECT id FROM tmp_workers_to_delete);

COMMIT;

-- Verifikasi: harus hanya tersisa owner atau role non-pekerja lain jika ada.
SELECT id, username, role, nama_lengkap, email, no_telepon
FROM public.users
ORDER BY role, username;
