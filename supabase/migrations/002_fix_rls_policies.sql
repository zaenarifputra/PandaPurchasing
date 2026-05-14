-- ============================================================
-- 002: Fix RLS Policies - Remove Infinite Recursion
-- ============================================================

-- DISABLE RLS untuk semua tabel (untuk development/testing)
-- Jika Anda ingin enable RLS untuk production, gunakan policies yang benar

-- 1. Disable RLS untuk tabel users
ALTER TABLE public.users DISABLE ROW LEVEL SECURITY;

-- 2. Disable RLS untuk tabel produk
ALTER TABLE public.produk DISABLE ROW LEVEL SECURITY;

-- 3. Disable RLS untuk tabel stok_bahan
ALTER TABLE public.stok_bahan DISABLE ROW LEVEL SECURITY;

-- 4. Disable RLS untuk tabel transaksi
ALTER TABLE public.transaksi DISABLE ROW LEVEL SECURITY;

-- 5. Disable RLS untuk tabel detail_transaksi
ALTER TABLE public.detail_transaksi DISABLE ROW LEVEL SECURITY;

-- 6. Disable RLS untuk tabel detail_mix
ALTER TABLE public.detail_mix DISABLE ROW LEVEL SECURITY;

-- 7. Disable RLS untuk tabel restock_log
ALTER TABLE public.restock_log DISABLE ROW LEVEL SECURITY;

-- 8. Disable RLS untuk tabel stok_rusak
ALTER TABLE public.stok_rusak DISABLE ROW LEVEL SECURITY;

-- Drop existing policies jika ada (untuk menghindari infinite recursion)
DROP POLICY IF EXISTS "Users can read own data" ON public.users;
DROP POLICY IF EXISTS "Users can update own data" ON public.users;
DROP POLICY IF EXISTS "Enable read access for all users" ON public.users;
DROP POLICY IF EXISTS "Enable insert for authenticated users only" ON public.users;
DROP POLICY IF EXISTS "Enable update for users based on id" ON public.users;

-- CATATAN:
-- Untuk production, Anda bisa enable RLS dan buat policies yang benar
-- Contoh policies yang TIDAK menyebabkan infinite recursion:

-- ENABLE ROW LEVEL SECURITY untuk production (uncomment jika diperlukan)
-- ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;

-- Policy untuk users (tanpa infinite recursion)
-- CREATE POLICY "Allow authenticated users to read users"
--   ON public.users FOR SELECT
--   TO authenticated
--   USING (true);

-- CREATE POLICY "Allow users to update own data"
--   ON public.users FOR UPDATE
--   TO authenticated
--   USING (auth.uid() = id);

-- CREATE POLICY "Allow service role full access"
--   ON public.users FOR ALL
--   TO service_role
--   USING (true);
