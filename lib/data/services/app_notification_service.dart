import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AppNotificationService {
  AppNotificationService({SupabaseClient? client})
    : _client = client ?? Supabase.instance.client;

  final SupabaseClient _client;

  Future<List<Map<String, dynamic>>> getNotifications() async {
    final response = await _client
        .from('app_notifications')
        .select()
        .order('created_at', ascending: false)
        .limit(100);
    return List<Map<String, dynamic>>.from(response);
  }

  Future<bool> createNotification({
    required String type,
    required String title,
    required String message,
    String? sourceTable,
    String? sourceId,
  }) async {
    try {
      await _client.from('app_notifications').insert({
        'type': type,
        'title': title,
        'message': message,
        'source_table': sourceTable,
        'source_id': sourceId,
        'created_by': _client.auth.currentUser?.id,
      });
      return true;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Gagal membuat app notification: $e');
      }
      return false;
    }
  }

  Future<void> deleteNotifications(List<int> ids) async {
    if (ids.isEmpty) return;
    await _client.from('app_notifications').delete().inFilter('id', ids);
  }

  Future<void> deleteAllNotifications() async {
    await _client.from('app_notifications').delete().neq('id', 0);
  }

  Future<void> markAllAsRead() async {
    await _client
        .from('app_notifications')
        .update({'is_read': true})
        .neq('id', 0);
  }
}
