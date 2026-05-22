-- ============================================================
-- 008: Auto-notify on critical stock (≤ 20)
-- ============================================================

-- FUNCTION: check_stok_kritis_trigger
-- Automatically inserts a 'stok_kritis' notification into app_notifications
-- whenever stok_bahan.jumlah drops to 20 or below (crossing the threshold).
CREATE OR REPLACE FUNCTION public.check_stok_kritis_trigger()
RETURNS TRIGGER AS $$
BEGIN
    -- Only fire when stock crosses below/at the threshold
    IF NEW.jumlah <= 20 AND (OLD.jumlah IS NULL OR OLD.jumlah > 20) THEN
        INSERT INTO public.app_notifications (type, title, message, source_table, source_id)
        VALUES (
            'stok_kritis',
            'Stok Kritis: ' || REPLACE(INITCAP(REPLACE(NEW.nama_bahan, '_', ' ')), ' ', ' '),
            'Stok ' || REPLACE(INITCAP(REPLACE(NEW.nama_bahan, '_', ' ')), ' ', ' ')
                || ' tinggal ' || NEW.jumlah || ' pcs. Segera lakukan restock!',
            'stok_bahan',
            NEW.id::TEXT
        );
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- TRIGGER: tr_check_stok_kritis
-- Fires after any update to the jumlah column on stok_bahan.
DROP TRIGGER IF EXISTS tr_check_stok_kritis ON public.stok_bahan;
CREATE TRIGGER tr_check_stok_kritis
    AFTER UPDATE OF jumlah ON public.stok_bahan
    FOR EACH ROW
    EXECUTE FUNCTION public.check_stok_kritis_trigger();
