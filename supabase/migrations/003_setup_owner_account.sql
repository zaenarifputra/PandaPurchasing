-- ============================================================
-- 003: Setup Owner Account - Complete Setup
-- ============================================================

-- STEP 1: Disable RLS untuk menghindari infinite recursion
ALTER TABLE public.users DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.produk DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.stok_bahan DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.transaksi DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.detail_transaksi DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.detail_mix DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.restock_log DISABLE ROW LEVEL SECURITY;
ALTER TABLE public.stok_rusak DISABLE ROW LEVEL SECURITY;

-- Drop policies yang menyebabkan infinite recursion
DROP POLICY IF EXISTS "Users can read own data" ON public.users;
DROP POLICY IF EXISTS "Users can update own data" ON public.users;
DROP POLICY IF EXISTS "Enable read access for all users" ON public.users;
DROP POLICY IF EXISTS "Enable insert for authenticated users only" ON public.users;
DROP POLICY IF EXISTS "Enable update for users based on id" ON public.users;

-- STEP 2: Update existing owner user dengan UUID yang benar
-- UUID dari tabel users: 4d35758e-e6bb-4592-8788-28ff879a9ce0
UPDATE public.users
SET 
  password_hash = '123456',
  role = 'owner',
  nama_lengkap = 'Owner Panda Purchasing',
  is_active = true,
  updated_at = now()
WHERE username = 'owner';

-- STEP 3: Jika owner belum ada, insert (skip jika sudah ada)
INSERT INTO public.users (id, username, password_hash, role, nama_lengkap, is_active, created_at, updated_at)
VALUES (
  '4d35758e-e6bb-4592-8788-28ff879a9ce0',
  'owner',
  '123456',
  'owner',
  'Owner Panda Purchasing',
  true,
  now(),
  now()
)
ON CONFLICT (username) DO NOTHING;

-- STEP 4: Verify data
SELECT 
  id,
  username,
  role,
  nama_lengkap,
  is_active,
  created_at
FROM public.users
WHERE username = 'owner';

-- ============================================================
-- CATATAN PENTING:
-- ============================================================
-- Setelah menjalankan script ini, Anda perlu:
--
-- 1. Buat user di Supabase Auth dengan:
--    - Email: owner@pandapurchasing.local
--    - Password: owner123 (atau password pilihan Anda)
--    - Auto Confirm: YES
--
-- 2. PENTING: Pastikan UUID user di Supabase Auth sama dengan:
--    4d35758e-e6bb-4592-8788-28ff879a9ce0
--
--    Jika UUID berbeda, update tabel users dengan UUID baru:
--    UPDATE public.users 
--    SET id = 'UUID_BARU_DARI_AUTH'
--    WHERE username = 'owner';
--
-- 3. Login di aplikasi dengan:
--    Username: owner
--    Password: owner123 (atau password yang Anda set di Auth)
--
-- ============================================================
