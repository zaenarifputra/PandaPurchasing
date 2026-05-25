import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provider untuk mengontrol visibility halaman notifikasi.
/// true = tampilkan notifikasi, false = tampilkan tab biasa.
final showNotifikasiProvider = StateProvider<bool>((ref) => false);

/// Provider untuk mengontrol visibility halaman settings.
final showSettingsProvider = StateProvider<bool>((ref) => false);

/// Provider tanda merah lonceng notifikasi pekerja.
/// Dibuat global supaya status terbaca sama di Dashboard, Kasir, Riwayat, dan Produk.
final pekerjaNotificationBadgeProvider = StateProvider<bool>((ref) => false);

/// Provider untuk memastikan notifikasi selamat datang hanya muncul sekali per sesi login.
final hasShownWelcomeProvider = StateProvider<bool>((ref) => false);

/// Provider untuk mengontrol index tab aktif pada shell pekerja.
/// 0 = Dashboard, 1 = Transaksi, 2 = Riwayat, 3 = Produk
final pekerjaShellIndexProvider = StateProvider<int>((ref) => 0);
