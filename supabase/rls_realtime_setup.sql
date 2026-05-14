-- ============================================================
-- RLS & REALTIME SETUP
-- Jalankan di Supabase Dashboard → SQL Editor
-- ============================================================
-- Script ini idempotent (aman dijalankan berkali-kali).
-- Existing policies yang sudah benar TIDAK disentuh.
-- ============================================================

-- ============================================================
-- STEP 1: Tambah Policy yang Kurang
-- ============================================================

-- ── produk: Owner bisa INSERT produk baru ──
DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename='produk' AND policyname='produk_insert_owner') THEN
    CREATE POLICY produk_insert_owner ON public.produk
      FOR INSERT TO authenticated
      WITH CHECK (
        EXISTS (SELECT 1 FROM public.users WHERE id = auth.uid() AND role = 'owner')
      );
  END IF;
END $$;

-- ── produk: Owner bisa DELETE produk ──
DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename='produk' AND policyname='produk_delete_owner') THEN
    CREATE POLICY produk_delete_owner ON public.produk
      FOR DELETE TO authenticated
      USING (
        EXISTS (SELECT 1 FROM public.users WHERE id = auth.uid() AND role = 'owner')
      );
  END IF;
END $$;

-- ── stok_bahan: Owner bisa INSERT stok baru (seed) ──
DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename='stok_bahan' AND policyname='stok_insert_owner') THEN
    CREATE POLICY stok_insert_owner ON public.stok_bahan
      FOR INSERT TO authenticated
      WITH CHECK (
        EXISTS (SELECT 1 FROM public.users WHERE id = auth.uid() AND role = 'owner')
      );
  END IF;
END $$;

-- ── users: User bisa update data sendiri, owner bisa update siapa saja ──
DO $$ BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_policies WHERE tablename='users' AND policyname='users_update_self_or_owner') THEN
    CREATE POLICY users_update_self_or_owner ON public.users
      FOR UPDATE TO authenticated
      USING (
        auth.uid() = id
        OR EXISTS (SELECT 1 FROM public.users WHERE id = auth.uid() AND role = 'owner')
      )
      WITH CHECK (
        auth.uid() = id
        OR EXISTS (SELECT 1 FROM public.users WHERE id = auth.uid() AND role = 'owner')
      );
  END IF;
END $$;

-- ============================================================
-- STEP 2: Fix transaksi_update (tambah akses owner)
-- ============================================================

-- Drop policy lama yang hanya izinkan user sendiri
DROP POLICY IF EXISTS transaksi_update ON public.transaksi;

-- Buat ulang: user sendiri ATAU owner bisa update (cancel)
CREATE POLICY transaksi_update ON public.transaksi
  FOR UPDATE TO authenticated
  USING (
    user_id = auth.uid()
    OR EXISTS (SELECT 1 FROM public.users WHERE id = auth.uid() AND role = 'owner')
  )
  WITH CHECK (
    user_id = auth.uid()
    OR EXISTS (SELECT 1 FROM public.users WHERE id = auth.uid() AND role = 'owner')
  );

-- ============================================================
-- STEP 3: Enable RLS pada SEMUA tabel
-- ============================================================

ALTER TABLE public.users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.produk ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.stok_bahan ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.transaksi ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.detail_transaksi ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.detail_mix ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.restock_log ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.stok_rusak ENABLE ROW LEVEL SECURITY;

-- ============================================================
-- STEP 4: Enable Realtime pada tabel dashboard
-- ============================================================

-- Set REPLICA IDENTITY FULL agar Realtime bisa kirim data lengkap
-- pada event UPDATE dan DELETE
ALTER TABLE public.stok_bahan REPLICA IDENTITY FULL;
ALTER TABLE public.transaksi REPLICA IDENTITY FULL;
ALTER TABLE public.produk REPLICA IDENTITY FULL;

-- Enable Realtime via supabase_realtime publication
-- (Tambahkan tabel ke publication jika belum ada)
DO $$
BEGIN
  -- Cek apakah publication supabase_realtime ada
  IF EXISTS (SELECT 1 FROM pg_publication WHERE pubname = 'supabase_realtime') THEN
    -- Tambahkan tabel satu-per-satu (skip jika sudah ada)
    BEGIN
      ALTER PUBLICATION supabase_realtime ADD TABLE public.stok_bahan;
    EXCEPTION WHEN duplicate_object THEN
      RAISE NOTICE 'stok_bahan sudah ada di publication';
    END;
    
    BEGIN
      ALTER PUBLICATION supabase_realtime ADD TABLE public.transaksi;
    EXCEPTION WHEN duplicate_object THEN
      RAISE NOTICE 'transaksi sudah ada di publication';
    END;
    
    BEGIN
      ALTER PUBLICATION supabase_realtime ADD TABLE public.produk;
    EXCEPTION WHEN duplicate_object THEN
      RAISE NOTICE 'produk sudah ada di publication';
    END;
  END IF;
END $$;

-- ============================================================
-- STEP 5: VERIFIKASI
-- ============================================================

-- Cek RLS status semua tabel
SELECT 
  schemaname, 
  tablename, 
  rowsecurity as rls_enabled
FROM pg_tables 
WHERE schemaname = 'public' 
ORDER BY tablename;

-- Cek semua policies
SELECT tablename, policyname, cmd
FROM pg_policies 
WHERE schemaname = 'public' 
ORDER BY tablename, policyname;

-- Cek Realtime publication
SELECT * FROM pg_publication_tables 
WHERE pubname = 'supabase_realtime';
