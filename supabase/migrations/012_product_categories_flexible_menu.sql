-- Flexible owner-managed product categories.

DO $drop_produk_tipe_checks$
DECLARE
  v_constraint RECORD;
BEGIN
  FOR v_constraint IN
    SELECT conname
    FROM pg_constraint
    WHERE conrelid = 'public.produk'::regclass
      AND contype = 'c'
      AND pg_get_constraintdef(oid) ILIKE '%tipe%'
  LOOP
    EXECUTE format(
      'ALTER TABLE public.produk DROP CONSTRAINT IF EXISTS %I',
      v_constraint.conname
    );
  END LOOP;
END;
$drop_produk_tipe_checks$;

CREATE TABLE IF NOT EXISTS public.product_categories (
  id TEXT PRIMARY KEY,
  name TEXT NOT NULL UNIQUE,
  sort_order INTEGER NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

ALTER TABLE public.app_notifications
  ADD COLUMN IF NOT EXISTS is_read BOOLEAN NOT NULL DEFAULT false;

INSERT INTO public.product_categories (id, name, sort_order) VALUES
  ('mix', 'Mix', 0),
  ('kukus_kecil', 'Kukus Kecil', 1),
  ('kukus_besar', 'Kukus Besar', 2),
  ('mentai', 'Mentai Series', 3)
ON CONFLICT (id) DO UPDATE SET
  name = EXCLUDED.name,
  sort_order = EXCLUDED.sort_order,
  updated_at = now();

INSERT INTO public.product_categories (id, name, sort_order)
SELECT DISTINCT
  tipe,
  initcap(replace(tipe, '_', ' ')),
  100
FROM public.produk
WHERE tipe IS NOT NULL
ON CONFLICT (id) DO NOTHING;

ALTER TABLE public.product_categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.product_categories REPLICA IDENTITY FULL;

DROP POLICY IF EXISTS "Authenticated users can read product categories"
  ON public.product_categories;
CREATE POLICY "Authenticated users can read product categories"
  ON public.product_categories
  FOR SELECT
  TO authenticated
  USING (true);

DROP POLICY IF EXISTS "Owners can manage product categories"
  ON public.product_categories;
CREATE POLICY "Owners can manage product categories"
  ON public.product_categories
  FOR ALL
  TO authenticated
  USING (
    EXISTS (
      SELECT 1
      FROM public.users u
      WHERE u.id = auth.uid()
        AND u.role = 'owner'
        AND u.is_active = true
    )
  )
  WITH CHECK (
    EXISTS (
      SELECT 1
      FROM public.users u
      WHERE u.id = auth.uid()
        AND u.role = 'owner'
        AND u.is_active = true
    )
  );

DO $product_categories_realtime$
BEGIN
  BEGIN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.product_categories;
  EXCEPTION
    WHEN duplicate_object THEN
      NULL;
    WHEN undefined_object THEN
      NULL;
  END;
END;
$product_categories_realtime$;
