import 'package:flutter/material.dart';

/// Tipe notifikasi Pekerja
enum NotificationType { restock, order, shift, schedule }

/// Style tombol aksi pada notifikasi
enum ActionStyle { solidRed, outlineRed, solidDark }

/// Model untuk satu item notifikasi Pekerja.
class PekerjaNotification {
  final String id;
  final int? dbId;
  final String title;
  final String description;
  final DateTime? createdAt;
  final String timeAgo;
  final NotificationType type;
  final String? actionLabel;
  final ActionStyle? actionStyle;
  final bool isRead;

  const PekerjaNotification({
    required this.id,
    this.dbId,
    required this.title,
    required this.description,
    this.createdAt,
    required this.timeAgo,
    required this.type,
    this.actionLabel,
    this.actionStyle,
    this.isRead = false,
  });

  /// Icon sesuai tipe notifikasi
  IconData get icon {
    switch (type) {
      case NotificationType.restock:
        return Icons.shopping_bag_outlined;
      case NotificationType.order:
        return Icons.shopping_cart_outlined;
      case NotificationType.shift:
        return Icons.access_time;
      case NotificationType.schedule:
        return Icons.cleaning_services_outlined;
    }
  }

  /// Warna icon background sesuai tipe
  Color get iconBackgroundColor {
    switch (type) {
      case NotificationType.restock:
        return const Color(0xFFFEE2E2); // merah muda
      case NotificationType.order:
        return const Color(0xFFD1FAE5); // hijau muda
      case NotificationType.shift:
        return const Color(0xFFE5E7EB); // abu muda
      case NotificationType.schedule:
        return const Color(0xFFF3F4F6); // abu sangat muda
    }
  }

  /// Warna icon sesuai tipe
  Color get iconColor {
    switch (type) {
      case NotificationType.restock:
        return const Color(0xFFEF4444);
      case NotificationType.order:
        return const Color(0xFF059669);
      case NotificationType.shift:
        return const Color(0xFF374151);
      case NotificationType.schedule:
        return const Color(0xFF6B7280);
    }
  }
}
