-- ============================================================
-- 016: Align app notification access for owner and pekerja
-- ============================================================
-- Karyawan screens read app_notifications for product/stock/restock updates,
-- while owner screens manage read/delete state. Keep writes owner-only, but
-- allow authenticated users to read the notification feed.

ALTER TABLE public.app_notifications ENABLE ROW LEVEL SECURITY;

GRANT SELECT, INSERT, UPDATE, DELETE ON public.app_notifications TO authenticated;
GRANT USAGE, SELECT ON SEQUENCE public.app_notifications_id_seq TO authenticated;

DROP POLICY IF EXISTS app_notifications_owner_all ON public.app_notifications;
DROP POLICY IF EXISTS app_notifications_select_authenticated ON public.app_notifications;
DROP POLICY IF EXISTS app_notifications_insert_owner ON public.app_notifications;
DROP POLICY IF EXISTS app_notifications_update_owner ON public.app_notifications;
DROP POLICY IF EXISTS app_notifications_delete_owner ON public.app_notifications;

CREATE POLICY app_notifications_select_authenticated
  ON public.app_notifications
  FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY app_notifications_insert_owner
  ON public.app_notifications
  FOR INSERT
  TO authenticated
  WITH CHECK (public.is_owner(auth.uid()));

CREATE POLICY app_notifications_update_owner
  ON public.app_notifications
  FOR UPDATE
  TO authenticated
  USING (public.is_owner(auth.uid()))
  WITH CHECK (public.is_owner(auth.uid()));

CREATE POLICY app_notifications_delete_owner
  ON public.app_notifications
  FOR DELETE
  TO authenticated
  USING (public.is_owner(auth.uid()));

ALTER TABLE public.app_notifications REPLICA IDENTITY FULL;

DO $app_notifications_realtime$
BEGIN
  BEGIN
    ALTER PUBLICATION supabase_realtime ADD TABLE public.app_notifications;
  EXCEPTION
    WHEN duplicate_object THEN
      NULL;
    WHEN undefined_object THEN
      NULL;
  END;
END;
$app_notifications_realtime$;
