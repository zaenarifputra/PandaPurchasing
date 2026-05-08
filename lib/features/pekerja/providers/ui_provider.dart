import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Provider untuk mengontrol visibility halaman notifikasi.
/// true = tampilkan notifikasi, false = tampilkan tab biasa.
final showNotifikasiProvider = StateProvider<bool>((ref) => false);
