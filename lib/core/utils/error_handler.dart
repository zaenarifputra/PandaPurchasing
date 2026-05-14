import '../exceptions/app_exception.dart';

class ErrorHandler {
  /// Convert any error to user-friendly message
  static String getErrorMessage(dynamic error) {
    if (error is AppException) {
      return error.message;
    }

    if (error is FormatException) {
      return 'Format data tidak valid';
    }

    // Default error message
    return 'Terjadi kesalahan. Silakan coba lagi.';
  }

  /// Check if error is network related
  static bool isNetworkError(dynamic error) {
    return error is NetworkException;
  }

  /// Check if error requires retry
  static bool shouldRetry(dynamic error) {
    return error is NetworkException || error is TimeoutException;
  }
}
