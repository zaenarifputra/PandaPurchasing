import 'package:flutter/material.dart';
import '../../../core/theme/app_text_styles.dart';

/// Show Auth Error Dialog
///
/// Menampilkan error dialog yang bersih tanpa technical details.
/// Digunakan untuk semua auth screens (login, register, forgot password, dll).
void showAuthErrorDialog(
  BuildContext context,
  String message, {
  VoidCallback? onDismiss,
}) {
  // Extract clean error message
  String cleanMessage = _cleanErrorMessage(message);

  showDialog(
    context: context,
    barrierDismissible: true,
    builder:
        (dialogContext) => Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Icon
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.red[50],
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.error_outline,
                    color: Colors.red[700],
                    size: 40,
                  ),
                ),
                const SizedBox(height: 20),
                // Title
                Text(
                  'Terjadi Kesalahan',
                  style: AppTextStyles.heading2.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                // Content
                Text(
                  cleanMessage,
                  style: AppTextStyles.bodyMedium.copyWith(
                    color: Colors.grey[600],
                    fontSize: 14,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 24),
                // Button
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(dialogContext);
                      onDismiss?.call();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red[600],
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      'OK',
                      style: AppTextStyles.labelSemiBold.copyWith(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
  );
}

/// Clean error message from technical details
String _cleanErrorMessage(String message) {
  String cleanMessage = message;

  // Remove technical prefixes
  if (message.contains('Exception:')) {
    cleanMessage = message.split('Exception:').last.trim();
  }
  if (message.contains('Login gagal:')) {
    cleanMessage = message.split('Login gagal:').last.trim();
  }
  if (message.contains('Registrasi gagal:')) {
    cleanMessage = message.split('Registrasi gagal:').last.trim();
  }
  if (message.contains('Reset password gagal:')) {
    cleanMessage = message.split('Reset password gagal:').last.trim();
  }
  if (message.contains('Gagal mengirim email:')) {
    cleanMessage = message.split('Gagal mengirim email:').last.trim();
  }

  // Simplify common error messages
  if (cleanMessage.contains('Invalid login credentials') ||
      cleanMessage.contains('Username atau password salah')) {
    cleanMessage = 'Username atau password salah';
  } else if (cleanMessage.contains('Username tidak ditemukan')) {
    cleanMessage = 'Username tidak ditemukan';
  } else if (cleanMessage.contains('tidak aktif')) {
    cleanMessage = 'Akun Anda tidak aktif. Hubungi admin.';
  } else if (cleanMessage.contains('Username sudah digunakan')) {
    cleanMessage = 'Username sudah digunakan. Silakan pilih username lain.';
  } else if (cleanMessage.contains('Nomor HP sudah terdaftar')) {
    cleanMessage = 'Nomor HP sudah terdaftar. Silakan gunakan nomor HP lain.';
  } else if (cleanMessage.contains('PostgrestException') ||
      cleanMessage.contains('code:') ||
      cleanMessage.contains('hint:') ||
      cleanMessage.contains('details:') ||
      cleanMessage.contains('42P17') ||
      cleanMessage.contains('infinite recursion')) {
    cleanMessage =
        'Terjadi kesalahan sistem. Silakan coba lagi atau hubungi admin.';
  }

  return cleanMessage;
}
