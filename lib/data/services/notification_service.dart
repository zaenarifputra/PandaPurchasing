import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_app_badger/flutter_app_badger.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/constants/storage_keys.dart';
import 'storage_service.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();

  final SupabaseClient _supabase = Supabase.instance.client;
  RealtimeChannel? _transaksiChannel;
  RealtimeChannel? _rusakChannel;
  RealtimeChannel? _restockChannel;
  RealtimeChannel? _produkChannel;
  RealtimeChannel? _appNotificationChannel;
  int _badgeCount = 0;
  bool _isEnabled = true;

  Future<void> initialize() async {
    _isEnabled =
        await StorageService().getBool(StorageKeys.notificationsEnabled) ??
        true;

    // Pengaturan icon notifikasi untuk Android (menggunakan icon aplikasi default)
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
          requestAlertPermission: true,
          requestBadgePermission: true,
          requestSoundPermission: true,
        );

    const InitializationSettings initializationSettings =
        InitializationSettings(
          android: initializationSettingsAndroid,
          iOS: initializationSettingsIOS,
        );

    await _notificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        // Logika saat notifikasi di-tap (bisa diarahkan ke layar tertentu jika diperlukan)
        _resetBadgeCount();
      },
    );

    // Minta izin untuk Android 13+
    await _notificationsPlugin
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
  }

  Future<void> showNotification({
    required String title,
    required String body,
  }) async {
    if (!_isEnabled) return;

    const AndroidNotificationDetails androidPlatformChannelSpecifics =
        AndroidNotificationDetails(
          'transaksi_channel',
          'Transaksi Baru',
          channelDescription: 'Notifikasi untuk transaksi masuk baru',
          importance: Importance.max,
          priority: Priority.high,
          showWhen: true,
        );
    const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
    );

    await _notificationsPlugin.show(
      DateTime.now().millisecond,
      title,
      body,
      platformChannelSpecifics,
    );

    _incrementBadgeCount();
  }

  void _incrementBadgeCount() {
    _badgeCount++;
    FlutterAppBadger.updateBadgeCount(_badgeCount);
  }

  void _resetBadgeCount() {
    _badgeCount = 0;
    FlutterAppBadger.removeBadge();
  }

  void listenToTransaksi(String role) {
    if (!_isEnabled) return;

    if (role != 'owner' && role != 'pekerja') return;

    // Batalkan listener sebelumnya jika ada
    _transaksiChannel?.unsubscribe();

    // Listen to new transactions
    _transaksiChannel = _supabase
        .channel('public:transaksi')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'transaksi',
          callback: (payload) {
            debugPrint('New Transaksi: $payload');
            _showTransactionNotification(payload.newRecord);
          },
        );

    _transaksiChannel?.subscribe();

    // Listen to damaged stock
    _rusakChannel?.unsubscribe();
    _rusakChannel = _supabase
        .channel('public:stok_rusak')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'stok_rusak',
          callback: (payload) {
            showNotification(
              title: 'Laporan Stok Rusak',
              body: 'Ada laporan kerusakan baru masuk.',
            );
          },
        );
    _rusakChannel?.subscribe();

    // Listen to restock
    _restockChannel?.unsubscribe();
    _restockChannel = _supabase
        .channel('public:restock_log')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'restock_log',
          callback: (payload) {
            showNotification(
              title: 'Restock Masuk',
              body: 'Ada pencatatan restock barang baru.',
            );
          },
        );
    _restockChannel?.subscribe();

    // Listen to produk (insert, update, delete)
    _produkChannel?.unsubscribe();
    _produkChannel = _supabase
        .channel('public:produk')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'produk',
          callback: (payload) {
            String action = 'diperbarui';
            if (payload.eventType == PostgresChangeEvent.insert) {
              action = 'ditambahkan';
            }
            if (payload.eventType == PostgresChangeEvent.delete) {
              action = 'dihapus';
            }
            showNotification(
              title: 'Update Produk',
              body: 'Data produk telah $action.',
            );
          },
        );
    _produkChannel?.subscribe();

    _appNotificationChannel?.unsubscribe();
    _appNotificationChannel = _supabase
        .channel('public:app_notifications_local')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'app_notifications',
          callback: (payload) {
            final record = payload.newRecord;
            if (record['type']?.toString() != 'stok') return;
            showNotification(
              title: record['title']?.toString() ?? 'Update Stok',
              body: record['message']?.toString() ?? 'Data stok diperbarui.',
            );
          },
        );
    _appNotificationChannel?.subscribe();
  }

  Future<void> _showTransactionNotification(Map<String, dynamic> data) async {
    final total = data['total_amount'] ?? data['total_harga'] ?? 0;
    var cashierName = data['cashier_name']?.toString() ?? 'Kasir';
    final userId = data['user_id']?.toString();

    if (userId != null && userId.isNotEmpty) {
      try {
        final user =
            await _supabase
                .from('users')
                .select('nama_lengkap, username')
                .eq('id', userId)
                .maybeSingle();
        cashierName =
            user?['nama_lengkap']?.toString() ??
            user?['username']?.toString() ??
            cashierName;
      } catch (_) {}
    }

    await showNotification(
      title: 'Transaksi Baru Masuk!',
      body: '$cashierName mencatat transaksi senilai Rp $total',
    );
  }

  void stopListening() {
    _transaksiChannel?.unsubscribe();
    _rusakChannel?.unsubscribe();
    _restockChannel?.unsubscribe();
    _produkChannel?.unsubscribe();
    _appNotificationChannel?.unsubscribe();
    _transaksiChannel = null;
    _rusakChannel = null;
    _restockChannel = null;
    _produkChannel = null;
    _appNotificationChannel = null;
    _resetBadgeCount();
  }

  void setEnabled(bool enabled, {String? role}) {
    _isEnabled = enabled;
    if (!enabled) {
      stopListening();
      return;
    }

    if (role != null) {
      listenToTransaksi(role);
    }
  }
}
