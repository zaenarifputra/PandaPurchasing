class RouteConstants {
  // Private constructor
  RouteConstants._();

  // Auth Routes
  static const String splash = '/';
  static const String login = '/login';
  static const String register = '/register';
  static const String forgotPassword = '/forgot-password';
  static const String resetPassword = '/reset-password';

  // Owner Routes (Placeholder - akan dikerjakan tim lain)
  static const String dashboardOwner = '/dashboard/owner';
  static const String monitoring = '/dashboard/owner/monitoring';
  static const String monitoringDetail = '/dashboard/owner/monitoring/detail';
  static const String restock = '/dashboard/owner/restock';
  static const String stokRusak = '/dashboard/owner/stok-rusak';
  static const String stokRusakHistory = '/dashboard/owner/stok-rusak/riwayat';
  static const String manajemenProduk = '/dashboard/owner/manajemen-produk';
  static const String transaction = '/dashboard/owner/transaction';
  static const String pengaturan = '/dashboard/owner/pengaturan';
  static const String lupaPasswordOwner = '/dashboard/owner/lupa-password';
  static const String ubahPasswordOwner = '/dashboard/owner/ubah-password';
  static const String notifikasi = '/dashboard/owner/notifikasi';

  // Pekerja Routes (Placeholder - akan dikerjakan tim lain)
  static const String dashboardPekerja = '/dashboard/pekerja';
  static const String kasir = '/dashboard/pekerja/kasir';
  static const String paymentMethod = '/dashboard/pekerja/kasir/payment-method';
  static const String transactionSuccess = '/dashboard/pekerja/kasir/success';
  static const String riwayat = '/dashboard/pekerja/riwayat';

  // Shared Routes
  static const String notifications = '/notifications';
  static const String profile = '/profile';
}
