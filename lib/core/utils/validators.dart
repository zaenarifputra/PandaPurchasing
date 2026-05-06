/// Validators
///
/// Class untuk validasi input form.
/// Berisi static methods untuk berbagai jenis validasi.
class Validators {
  Validators._();

  /// Validasi required field
  static String? required(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName tidak boleh kosong';
    }
    return null;
  }

  /// Validasi email
  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email tidak boleh kosong';
    }

    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');

    if (!emailRegex.hasMatch(value.trim())) {
      return 'Format email tidak valid';
    }

    return null;
  }

  /// Validasi username
  static String? username(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Username tidak boleh kosong';
    }

    if (value.trim().length < 3) {
      return 'Username minimal 3 karakter';
    }

    if (value.trim().length > 20) {
      return 'Username maksimal 20 karakter';
    }

    // Username hanya boleh huruf, angka, underscore, dan dash
    final usernameRegex = RegExp(r'^[a-zA-Z0-9_-]+$');
    if (!usernameRegex.hasMatch(value.trim())) {
      return 'Username hanya boleh huruf, angka, underscore, dan dash';
    }

    return null;
  }

  /// Validasi password
  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password tidak boleh kosong';
    }

    if (value.length < 8) {
      return 'Password minimal 8 karakter';
    }

    // Password harus mengandung huruf dan angka
    final hasLetter = RegExp(r'[a-zA-Z]').hasMatch(value);
    final hasNumber = RegExp(r'[0-9]').hasMatch(value);

    if (!hasLetter || !hasNumber) {
      return 'Password harus mengandung huruf dan angka';
    }

    return null;
  }

  /// Validasi konfirmasi password
  static String? confirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) {
      return 'Konfirmasi password tidak boleh kosong';
    }

    if (value != password) {
      return 'Password tidak cocok';
    }

    return null;
  }

  /// Validasi nomor telepon (opsional)
  static String? phoneNumber(String? value) {
    // Jika kosong, return null (karena opsional)
    if (value == null || value.trim().isEmpty) {
      return null;
    }

    // Hapus spasi dan dash
    final cleanValue = value.replaceAll(RegExp(r'[\s-]'), '');

    // Nomor telepon harus angka
    if (!RegExp(r'^[0-9]+$').hasMatch(cleanValue)) {
      return 'Nomor telepon hanya boleh angka';
    }

    // Nomor telepon minimal 10 digit
    if (cleanValue.length < 10) {
      return 'Nomor telepon minimal 10 digit';
    }

    // Nomor telepon maksimal 15 digit
    if (cleanValue.length > 15) {
      return 'Nomor telepon maksimal 15 digit';
    }

    return null;
  }

  /// Validasi nama lengkap
  static String? fullName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Nama lengkap tidak boleh kosong';
    }

    if (value.trim().length < 3) {
      return 'Nama lengkap minimal 3 karakter';
    }

    // Nama hanya boleh huruf dan spasi
    final nameRegex = RegExp(r'^[a-zA-Z\s]+$');
    if (!nameRegex.hasMatch(value.trim())) {
      return 'Nama hanya boleh huruf dan spasi';
    }

    return null;
  }
}
