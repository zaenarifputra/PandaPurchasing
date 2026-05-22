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

-- Produk custom dan log notifikasi aplikasi
ALTER TABLE public.produk ADD COLUMN IF NOT EXISTS deskripsi TEXT;

DO $$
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
END $$;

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

-- ============================================================
-- STEP 4: Enable Realtime pada tabel dashboard
-- ============================================================

-- Set REPLICA IDENTITY FULL agar Realtime bisa kirim data lengkap
-- pada event UPDATE dan DELETE
ALTER TABLE public.stok_bahan REPLICA IDENTITY FULL;
ALTER TABLE public.transaksi REPLICA IDENTITY FULL;
ALTER TABLE public.produk REPLICA IDENTITY FULL;
ALTER TABLE public.restock_log REPLICA IDENTITY FULL;
ALTER TABLE public.stok_rusak REPLICA IDENTITY FULL;
ALTER TABLE public.users REPLICA IDENTITY FULL;
ALTER TABLE public.app_notifications REPLICA IDENTITY FULL;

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

    BEGIN
      ALTER PUBLICATION supabase_realtime ADD TABLE public.restock_log;
    EXCEPTION WHEN duplicate_object THEN
      RAISE NOTICE 'restock_log sudah ada di publication';
    END;

    BEGIN
      ALTER PUBLICATION supabase_realtime ADD TABLE public.stok_rusak;
    EXCEPTION WHEN duplicate_object THEN
      RAISE NOTICE 'stok_rusak sudah ada di publication';
    END;

    BEGIN
      ALTER PUBLICATION supabase_realtime ADD TABLE public.users;
    EXCEPTION WHEN duplicate_object THEN
      RAISE NOTICE 'users sudah ada di publication';
    END;

    BEGIN
      ALTER PUBLICATION supabase_realtime ADD TABLE public.app_notifications;
    EXCEPTION WHEN duplicate_object THEN
      RAISE NOTICE 'app_notifications sudah ada di publication';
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
