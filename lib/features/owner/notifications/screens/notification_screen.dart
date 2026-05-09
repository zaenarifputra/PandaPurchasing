import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:go_router/go_router.dart';

/// Model notifikasi
class NotificationItem {
  final String id;
  final String title;
  final String description;
  final String time;
  final NotifType type;
  bool isRead;

  NotificationItem({
    required this.id,
    required this.title,
    required this.description,
    required this.time,
    required this.type,
    this.isRead = false,
  });
}

enum NotifType { stokKritis, transaksi, restock, sistem }

extension NotifTypeExt on NotifType {
  IconData get icon {
    switch (this) {
      case NotifType.stokKritis:
        return Icons.inventory_2_outlined;
      case NotifType.transaksi:
        return Icons.receipt_long_outlined;
      case NotifType.restock:
        return Icons.add_shopping_cart_outlined;
      case NotifType.sistem:
        return Icons.notifications_outlined;
    }
  }

  Color get bgColor {
    switch (this) {
      case NotifType.stokKritis:
        return const Color(0xFFB71C1C);
      case NotifType.transaksi:
        return const Color(0xFF1565C0);
      case NotifType.restock:
        return const Color(0xFF2E7D32);
      case NotifType.sistem:
        return const Color(0xFF757575);
    }
  }
}

/// Data notifikasi mock
final _mockNotifications = [
  // TODAY
  NotificationItem(
    id: 'n1',
    title: 'Stok Kritis: Nori',
    description: 'Stok Nori tinggal 20 pcs. Segera lakukan restock.',
    time: '10:45 AM',
    type: NotifType.stokKritis,
  ),
  NotificationItem(
    id: 'n2',
    title: 'Transaksi Baru #0042',
    description: 'Siti mencatat transaksi senilai Rp 47.000',
    time: '10:12 AM',
    type: NotifType.transaksi,
    isRead: true,
  ),
  NotificationItem(
    id: 'n3',
    title: 'Restock Berhasil',
    description: 'Ayam Original +10 kg berhasil dicatat oleh Owner.',
    time: '09:30 AM',
    type: NotifType.restock,
    isRead: true,
  ),
  // YESTERDAY
  NotificationItem(
    id: 'n4',
    title: 'Target Harian Tercapai',
    description: 'Pendapatan hari kemarin mencapai Rp 1.500.000.',
    time: 'Oct 26',
    type: NotifType.transaksi,
    isRead: true,
  ),
  NotificationItem(
    id: 'n5',
    title: 'Stok Kritis: Ayam Udang',
    description: 'Stok Ayam Udang tinggal 20 pcs.',
    time: 'Oct 26',
    type: NotifType.stokKritis,
    isRead: true,
  ),
  NotificationItem(
    id: 'n6',
    title: 'Pembaruan Sistem Selesai',
    description: 'Aplikasi telah diperbarui ke versi terbaru.',
    time: 'Oct 26',
    type: NotifType.sistem,
    isRead: true,
  ),
];

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  late final List<NotificationItem> _notifications;

  static const Color _primaryRed = Color(0xFFB71C1C);
  static const Color _textPrimary = Color(0xFF201A1A);
  static const Color _textSecondary = Color(0xFF534341);

  @override
  void initState() {
    super.initState();
    // Deep copy agar state perubahan read tidak mempengaruhi global
    _notifications = _mockNotifications
        .map(
          (n) => NotificationItem(
            id: n.id,
            title: n.title,
            description: n.description,
            time: n.time,
            type: n.type,
            isRead: n.isRead,
          ),
        )
        .toList();
  }

  List<NotificationItem> get _todayNotifs =>
      _notifications.take(3).toList();

  List<NotificationItem> get _yesterdayNotifs =>
      _notifications.skip(3).toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.white,
        shadowColor: Colors.black.withValues(alpha: 0.08),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: _primaryRed),
          onPressed: () => context.pop(),
        ),
        title: Text(
          'Notifikasi',
          style: GoogleFonts.lexend(
            fontSize: 18.sp,
            fontWeight: FontWeight.w700,
            color: _primaryRed,
          ),
        ),
      ),
      body: ListView(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        children: [
          if (_todayNotifs.isNotEmpty) ...[
            _buildSectionLabel('HARI INI'),
            ..._todayNotifs.map(
              (n) => _buildNotifCard(n),
            ),
            SizedBox(height: 8.h),
          ],
          if (_yesterdayNotifs.isNotEmpty) ...[
            _buildSectionLabel('KEMARIN'),
            ..._yesterdayNotifs.map(
              (n) => _buildNotifCard(n),
            ),
            SizedBox(height: 20.h),
          ],

          // Empty state hint
          Center(
            child: Column(
              children: [
                SizedBox(height: 32.h),
                Icon(
                  Icons.notifications_none_rounded,
                  size: 40.sp,
                  color: Colors.grey[300],
                ),
                SizedBox(height: 8.h),
                Text(
                  'Tidak ada notifikasi lagi untuk hari ini',
                  style: GoogleFonts.lexend(
                    fontSize: 12.sp,
                    color: Colors.grey[400],
                  ),
                ),
                SizedBox(height: 32.h),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 10.h),
      child: Text(
        label,
        style: GoogleFonts.lexend(
          fontSize: 11.sp,
          fontWeight: FontWeight.w700,
          color: Colors.grey[500],
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildNotifCard(NotificationItem notif) {
    return GestureDetector(
      onTap: () {
        setState(() => notif.isRead = true);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: EdgeInsets.only(bottom: 8.h),
        padding: EdgeInsets.all(14.w),
        decoration: BoxDecoration(
          color: notif.isRead ? Colors.white : const Color(0xFFFFF7F9),
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color:
                notif.isRead ? Colors.grey[200]! : const Color(0xFFFFCDD2),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon circle
            Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                color: notif.type.bgColor,
                shape: BoxShape.circle,
              ),
              child: Icon(notif.type.icon, color: Colors.white, size: 20.sp),
            ),
            SizedBox(width: 12.w),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          notif.title,
                          style: GoogleFonts.lexend(
                            fontSize: 13.sp,
                            fontWeight: notif.isRead
                                ? FontWeight.w500
                                : FontWeight.w700,
                            color: _textPrimary,
                          ),
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Text(
                        notif.time,
                        style: GoogleFonts.lexend(
                          fontSize: 11.sp,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    notif.description,
                    style: GoogleFonts.lexend(
                      fontSize: 12.sp,
                      color: _textSecondary,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),

            // Unread indicator
            if (!notif.isRead) ...[
              SizedBox(width: 8.w),
              Container(
                width: 8.w,
                height: 8.w,
                margin: EdgeInsets.only(top: 4.h),
                decoration: const BoxDecoration(
                  color: Color(0xFFB71C1C),
                  shape: BoxShape.circle,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
