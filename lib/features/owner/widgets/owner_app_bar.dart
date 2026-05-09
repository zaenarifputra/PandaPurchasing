import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/route_constants.dart';
import 'profile_bottom_sheet.dart';

/// AppBar bersama untuk semua layar Owner.
///
/// Fitur:
/// - Logo panda (klik → ProfileBottomSheet)
/// - Judul halaman
/// - Ikon notifikasi dengan badge unread (klik → NotificationScreen)
class OwnerAppBar extends ConsumerWidget implements PreferredSizeWidget {
  final String title;
  final int unreadCount;
  final List<Widget>? extraActions;
  final PreferredSizeWidget? bottom;

  const OwnerAppBar({
    super.key,
    required this.title,
    this.unreadCount = 1, // default 1 agar badge terlihat
    this.extraActions,
    this.bottom,
  });

  static const Color _primaryRed = Color(0xFFB71C1C);

  @override
  Size get preferredSize => Size.fromHeight(
      kToolbarHeight + (bottom?.preferredSize.height ?? 0.0));

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      surfaceTintColor: Colors.white,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      bottom: bottom,
      title: Row(
        children: [
          // ── Logo Panda (klik → ProfileBottomSheet) ──
          GestureDetector(
            onTap: () => ProfileBottomSheet.show(context),
            child: Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                color: const Color(0xFFFFF0F1),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: _primaryRed.withValues(alpha: 0.12),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: ClipOval(
                child: Padding(
                  padding: EdgeInsets.all(6.w),
                  child: Image.asset(
                    'assets/images/panda_mascot.png',
                    fit: BoxFit.contain,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: 12.w),

          // ── Judul halaman ──
          Text(
            title,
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
        if (extraActions != null) ...extraActions!,

        // ── Ikon Notifikasi dengan Badge ──
        GestureDetector(
          onTap: () => context.push(RouteConstants.notifikasi),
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
                if (unreadCount > 0)
                  Positioned(
                    top: 4.h,
                    right: 4.w,
                    child: Container(
                      width: 16.w,
                      height: 16.w,
                      decoration: const BoxDecoration(
                        color: _primaryRed,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: Text(
                          unreadCount > 9 ? '9+' : '$unreadCount',
                          style: GoogleFonts.lexend(
                            fontSize: 9.sp,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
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
