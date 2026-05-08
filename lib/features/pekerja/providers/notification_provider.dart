import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/notification_model.dart';

/// Dummy data notifikasi pekerja sesuai Figma
final _dummyNotifications = <PekerjaNotification>[
  const PekerjaNotification(
    id: 'n1',
    title: 'Segera restock ayam',
    description:
        'Stok bahan baku ayam fillet kritis. Sisa 2kg di chiller utama.',
    timeAgo: '2m ago',
    type: NotificationType.restock,
    actionLabel: 'Pesan Sekarang',
    actionStyle: ActionStyle.solidRed,
  ),
  const PekerjaNotification(
    id: 'n2',
    title: 'Pesanan baru masuk',
    description: 'Order #8892 - 4x Paket Ayam Geprek, 2x Es Teh Manis.',
    timeAgo: '15m ago',
    type: NotificationType.order,
    actionLabel: 'Lihat Detail',
    actionStyle: ActionStyle.outlineRed,
  ),
  const PekerjaNotification(
    id: 'n3',
    title: 'Shift selesai',
    description:
        'Waktu kerja Anda hari ini telah berakhir. Jangan lupa checkout.',
    timeAgo: '1h ago',
    type: NotificationType.shift,
    actionLabel: 'Checkout',
    actionStyle: ActionStyle.solidDark,
  ),
  const PekerjaNotification(
    id: 'n4',
    title: 'Jadwal Kebersihan',
    description: 'Pengecekan area dapur dan area cuci piring berkala.',
    timeAgo: '3h ago',
    type: NotificationType.schedule,
  ),
];

/// Provider: semua notifikasi pekerja
final pekerjaNotificationsProvider =
    Provider<List<PekerjaNotification>>((ref) {
  return _dummyNotifications;
});
