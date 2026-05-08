import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text_styles.dart';
import '../../../core/constants/app_dimensions.dart';

/// Enum untuk status stok
enum StockStatus { aman, kritis, habis }

/// Widget untuk menampilkan status stok bahan baku
class StockStatusCard extends StatelessWidget {
  final String itemName;
  final int currentStock;
  final int minStock;
  final StockStatus status;
  final DateTime lastUpdated;
  final String unit;

  const StockStatusCard({
    super.key,
    required this.itemName,
    required this.currentStock,
    required this.minStock,
    required this.status,
    required this.lastUpdated,
    this.unit = 'kg',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spacing16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        border: Border.all(
          color: _getStatusColor().withValues(alpha: 0.3),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: Item name & Status badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  itemName,
                  style: AppTextStyles.labelSemiBold.copyWith(fontSize: 16),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              _buildStatusBadge(),
            ],
          ),

          const SizedBox(height: AppDimensions.spacing12),

          // Stock info
          Row(
            children: [
              Icon(_getStatusIcon(), color: _getStatusColor(), size: 20),
              const SizedBox(width: 8),
              Text(
                '$currentStock $unit',
                style: AppTextStyles.heading2.copyWith(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: _getStatusColor(),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '/ $minStock $unit',
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.textSecondary,
                  fontSize: 14,
                ),
              ),
            ],
          ),

          const SizedBox(height: AppDimensions.spacing8),

          // Last updated
          Row(
            children: [
              Icon(Icons.access_time, size: 14, color: AppColors.textSecondary),
              const SizedBox(width: 4),
              Text(
                'Update: ${_formatLastUpdated(lastUpdated)}',
                style: AppTextStyles.bodyMedium.copyWith(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _getStatusColor().withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _getStatusText(),
        style: AppTextStyles.labelSemiBold.copyWith(
          fontSize: 12,
          color: _getStatusColor(),
        ),
      ),
    );
  }

  Color _getStatusColor() {
    switch (status) {
      case StockStatus.aman:
        return Colors.green;
      case StockStatus.kritis:
        return Colors.orange;
      case StockStatus.habis:
        return Colors.red;
    }
  }

  IconData _getStatusIcon() {
    switch (status) {
      case StockStatus.aman:
        return Icons.check_circle;
      case StockStatus.kritis:
        return Icons.warning;
      case StockStatus.habis:
        return Icons.cancel;
    }
  }

  String _getStatusText() {
    switch (status) {
      case StockStatus.aman:
        return 'Aman';
      case StockStatus.kritis:
        return 'Kritis';
      case StockStatus.habis:
        return 'Habis';
    }
  }

  String _formatLastUpdated(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'Baru saja';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} menit lalu';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} jam lalu';
    } else {
      return '${difference.inDays} hari lalu';
    }
  }
}
