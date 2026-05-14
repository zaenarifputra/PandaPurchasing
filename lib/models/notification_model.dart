import 'package:freezed_annotation/freezed_annotation.dart';

part 'notification_model.freezed.dart';
part 'notification_model.g.dart';

/// Notification Type Enum
enum NotificationType {
  @JsonValue('stock_alert')
  stockAlert('Stock Alert'),
  @JsonValue('transaction')
  transaction('Transaction'),
  @JsonValue('system')
  system('System'),
  @JsonValue('restock')
  restock('Restock'),
  @JsonValue('order')
  order('Order'),
  @JsonValue('shift')
  shift('Shift'),
  @JsonValue('schedule')
  schedule('Schedule');

  final String displayName;
  const NotificationType(this.displayName);
}

/// Notification Priority Enum
enum NotificationPriority {
  @JsonValue('low')
  low('Low'),
  @JsonValue('normal')
  normal('Normal'),
  @JsonValue('high')
  high('High'),
  @JsonValue('urgent')
  urgent('Urgent');

  final String displayName;
  const NotificationPriority(this.displayName);
}

/// App Notification Model
@freezed
class AppNotification with _$AppNotification {
  const factory AppNotification({
    required String id,
    required String userId,
    required String title,
    required String message,
    required NotificationType type,
    required DateTime createdAt,
    @Default(NotificationPriority.normal) NotificationPriority priority,
    @Default(false) bool isRead,
    String? actionUrl, // untuk navigation
    Map<String, dynamic>? metadata, // additional data
  }) = _AppNotification;

  factory AppNotification.fromJson(Map<String, dynamic> json) =>
      _$AppNotificationFromJson(json);
}

/// Helper extension untuk AppNotification
extension AppNotificationX on AppNotification {
  /// Get time ago string
  String get timeAgo {
    final now = DateTime.now();
    final difference = now.difference(createdAt);

    if (difference.inDays > 0) {
      return '${difference.inDays} hari yang lalu';
    } else if (difference.inHours > 0) {
      return '${difference.inHours} jam yang lalu';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} menit yang lalu';
    } else {
      return 'Baru saja';
    }
  }

  /// Check if notification is urgent
  bool get isUrgent => priority == NotificationPriority.urgent;

  /// Check if notification is today
  bool get isToday {
    final now = DateTime.now();
    return createdAt.year == now.year &&
        createdAt.month == now.month &&
        createdAt.day == now.day;
  }
}
