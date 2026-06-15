-- ============================================================
-- 018: Fix app notification CRUD roles
-- ============================================================
-- Owner can manage the shared notification log.
-- Pekerja can create notifications for events they perform, but should not
-- delete/update the shared log used by owner dashboards.

ALTER TABLE public.app_notifications ENABLE ROW LEVEL SECURITY;

ALTER TABLE public.app_notifications
  ADD COLUMN IF NOT EXISTS created_by UUID;

GRANT SELECT, INSERT, UPDATE, DELETE ON public.app_notifications TO authenticated;
GRANT USAGE, SELECT ON SEQUENCE public.app_notifications_id_seq TO authenticated;

DROP POLICY IF EXISTS app_notifications_owner_all ON public.app_notifications;
DROP POLICY IF EXISTS app_notifications_select_authenticated ON public.app_notifications;
DROP POLICY IF EXISTS app_notifications_insert_owner ON public.app_notifications;
DROP POLICY IF EXISTS app_notifications_insert_authenticated_own ON public.app_notifications;
DROP POLICY IF EXISTS app_notifications_update_owner ON public.app_notifications;
DROP POLICY IF EXISTS app_notifications_delete_owner ON public.app_notifications;

CREATE POLICY app_notifications_select_authenticated
  ON public.app_notifications
  FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY app_notifications_insert_authenticated_own
  ON public.app_notifications
  FOR INSERT
  TO authenticated
  WITH CHECK (
    public.is_owner(auth.uid())
    OR created_by = auth.uid()
  );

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
