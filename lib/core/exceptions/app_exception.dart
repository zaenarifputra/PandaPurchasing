/// Base exception class
class AppException implements Exception {
  final String message;
  final String? code;
  final dynamic originalError;

  AppException(this.message, {this.code, this.originalError});

  @override
  String toString() => message;
}

/// Network related exceptions
class NetworkException extends AppException {
  NetworkException([String? message])
    : super(message ?? 'Tidak ada koneksi internet', code: 'NETWORK_ERROR');
}

/// Server related exceptions
class ServerException extends AppException {
  ServerException([String? message])
    : super(message ?? 'Terjadi kesalahan pada server', code: 'SERVER_ERROR');
}

/// Validation exceptions
class ValidationException extends AppException {
  ValidationException(String message)
    : super(message, code: 'VALIDATION_ERROR');
}

/// Authentication exceptions
class AuthException extends AppException {
  AuthException(String message) : super(message, code: 'AUTH_ERROR');
}

/// Not found exceptions
class NotFoundException extends AppException {
  NotFoundException(String message) : super(message, code: 'NOT_FOUND');
}

/// Permission exceptions
class PermissionException extends AppException {
  PermissionException([String? message])
    : super(message ?? 'Anda tidak memiliki akses', code: 'PERMISSION_DENIED');
}

/// Timeout exceptions
class TimeoutException extends AppException {
  TimeoutException([String? message])
    : super(message ?? 'Koneksi timeout', code: 'TIMEOUT');
}
