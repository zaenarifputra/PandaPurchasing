import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../core/constants/route_constants.dart';
import '../../../providers/auth_provider.dart';
import 'profile_bottom_sheet.dart';

final ownerNotificationBadgeProvider =
    StateNotifierProvider<OwnerNotificationBadgeNotifier, bool>(
      (ref) => OwnerNotificationBadgeNotifier(ref),
    );

class OwnerNotificationBadgeNotifier extends StateNotifier<bool> {
  final Ref _ref;
  RealtimeChannel? _channel;
  bool _isListening = false;

  OwnerNotificationBadgeNotifier(this._ref) : super(false);

  void startListening() {
    if (_isListening) return;
    _isListening = true;

    _channel = Supabase.instance.client
        .channel('owner_global_notification_badge')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'transaksi',
          callback: (_) => markUnread(),
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'stok_rusak',
          callback: (_) => markUnread(),
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'restock_log',
          callback: (_) => markUnread(),
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'produk',
          callback: (_) => markUnread(),
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'product_categories',
          callback: (_) => markUnread(),
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'stok_bahan',
          callback: (_) => markUnread(),
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'app_notifications',
          callback: (_) => markUnread(),
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'users',
          callback: (payload) {
            final currentUser = _ref.read(currentUserProvider);
            final changedUserId = payload.newRecord['id']?.toString();
            if (currentUser != null && changedUserId == currentUser.id) {
              _ref.read(authProvider.notifier).refreshCurrentUser();
            }
          },
        );

    _channel?.subscribe();
  }

  void markUnread() {
    if (!mounted) return;
    state = true;
  }

  void clear() {
    if (!mounted) return;
    state = false;
  }

  @override
  void dispose() {
    _channel?.unsubscribe();
    super.dispose();
  }
}

/// AppBar bersama untuk semua layar Owner.
///
/// Fitur:
/// - Logo panda (klik → ProfileBottomSheet)
/// - Judul halaman
/// - Ikon notifikasi dengan badge unread (klik → NotificationScreen)
class OwnerAppBar extends ConsumerStatefulWidget
    implements PreferredSizeWidget {
  final String title;
  final int unreadCount;
  final List<Widget>? extraActions;
  final PreferredSizeWidget? bottom;

  const OwnerAppBar({
    super.key,
    required this.title,
    this.unreadCount = 0,
    this.extraActions,
    this.bottom,
  });

  static const Color _primaryRed = Color(0xFFB71C1C);

  @override
  Size get preferredSize =>
      Size.fromHeight(kToolbarHeight + (bottom?.preferredSize.height ?? 0.0));

  @override
  ConsumerState<OwnerAppBar> createState() => _OwnerAppBarState();
}

class _OwnerAppBarState extends ConsumerState<OwnerAppBar> {
  static const Color _primaryRed = OwnerAppBar._primaryRed;

  @override
  void initState() {
    super.initState();
    ref.read(ownerNotificationBadgeProvider.notifier).startListening();
  }

  @override
  Widget build(BuildContext context) {
    final showBadge =
        widget.unreadCount > 0 || ref.watch(ownerNotificationBadgeProvider);

    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      bottom: widget.bottom,
      title: Row(
        children: [
          // ── Logo Panda (klik → ProfileBottomSheet) ──
          GestureDetector(
            onTap: () => ProfileBottomSheet.show(context),
            child: Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: _primaryRed, width: 2),
                boxShadow: [
                  BoxShadow(
                    color: _primaryRed.withValues(alpha: 0.12),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Padding(
                padding: EdgeInsets.all(1.w),
                child: ClipOval(
                  child: Image.asset(
                    'assets/images/image-profile.png',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: 12.w),

          // ── Judul halaman ──
          Text(
            widget.title,
            style: GoogleFonts.lexend(
              fontSize: 17.sp,
              fontWeight: FontWeight.w700,
              color: _primaryRed,
            ),
          ),
        ],
      ),
      actions: [
        // Extra actions jika ada
        if (widget.extraActions != null) ...widget.extraActions!,

        // ── Ikon Notifikasi dengan Badge ──
        GestureDetector(
          onTap: () {
            ref.read(ownerNotificationBadgeProvider.notifier).clear();
            context.push(RouteConstants.notifikasi);
          },
          child: Padding(
            padding: EdgeInsets.only(right: 16.w),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 40.w,
                  height: 40.w,
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.notifications_outlined,
                    color: Colors.grey[700],
                    size: 22.sp,
                  ),
                ),

                // Badge unread count
                if (showBadge)
                  Positioned(
                    top: 8.h,
                    right: 8.w,
                    child: Container(
                      width: 10.w,
                      height: 10.w,
                      decoration: BoxDecoration(
                        color: _primaryRed,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 1.5),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
