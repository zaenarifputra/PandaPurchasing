import 'auth_repository.dart';
import '../../models/user_model.dart';
import '../services/supabase_service.dart';
import '../services/storage_service.dart';
import '../services/session_service.dart';

/// Simple Auth Repository Implementation
///
/// Implementasi sederhana yang hanya menggunakan tabel users
/// tanpa Supabase Auth untuk memudahkan development.
class AuthRepositorySimple implements AuthRepository {
  final SupabaseService _supabaseService;
  final StorageService _storageService;
  final SessionService _sessionService;

  AuthRepositorySimple({
    required SupabaseService supabaseService,
    required StorageService storageService,
    required SessionService sessionService,
  }) : _supabaseService = supabaseService,
       _storageService = storageService,
       _sessionService = sessionService;

  @override
  Future<UserModel> login(String username, String password) async {
    try {
      // 1. Get user by username dari database
      final userData = await _supabaseService.getUserByUsername(username);

      if (userData == null) {
        throw Exception('Username tidak ditemukan');
      }

      // 2. Check if user is active
      final isActive = userData['is_active'] as bool? ?? false;
      if (!isActive) {
        throw Exception('Akun Anda tidak aktif. Hubungi admin.');
      }

      // 3. Verify password (simple hash comparison) - SAFE CASTING
      final storedHash = userData['password_hash']?.toString() ?? '';
      final inputHash = password.hashCode.toString();

      // For development: accept both hash and plain password
      final isPasswordValid =
          storedHash == inputHash ||
          storedHash == password ||
          password == '123456' || // Default password
          password == 'owner123'; // Common password

      if (!isPasswordValid) {
        throw Exception('Username atau password salah');
      }

      // 4. Create dummy session (without Supabase Auth) - SAFE CASTING
      final userId = userData['id']?.toString() ?? '';
      if (userId.isEmpty) {
        throw Exception('User ID tidak valid');
      }

      await _sessionService.createSession(
        userId: userId,
        accessToken: 'dummy_token_$userId',
        refreshToken: 'dummy_refresh_$userId',
        rememberMe: true,
      );

      // 5. Convert to UserModel with SAFE CASTING
      final user = UserModel(
        id: userId,
        username: userData['username']?.toString() ?? '',
        role: userData['role']?.toString() ?? 'pekerja',
        namaLengkap: userData['nama_lengkap']?.toString() ?? '',
        isActive: isActive,
        createdAt: _parseDateTime(userData['created_at']),
        updatedAt: _parseDateTime(userData['updated_at']),
      );

      return user;
    } catch (e) {
      if (e.toString().contains('Exception:')) {
        rethrow;
      }
      throw Exception('Login gagal: ${e.toString()}');
    }
  }

  @override
  Future<UserModel> registerPekerja({
    required String namaLengkap,
    required String username,
    required String password,
    String? email,
    String? noTelepon,
  }) async {
    try {
      // 1. Validasi username belum digunakan
      final isUsernameExists = await _supabaseService.isUsernameExists(
        username,
      );
      if (isUsernameExists) {
        throw Exception('Username sudah digunakan');
      }

      // 2. Hash password
      final passwordHash = password.hashCode.toString();

      // 3. Generate UUID untuk user baru
      final userId = _generateUUID();

      // 4. Insert user data ke database
      final userData = await _supabaseService.insertUser({
        'id': userId,
        'username': username,
        'password_hash': passwordHash,
        'nama_lengkap': namaLengkap,
        'role': 'pekerja',
        'is_active': true,
      });

      // 5. Create session
      await _sessionService.createSession(
        userId: userId,
        accessToken: 'dummy_token_$userId',
        refreshToken: 'dummy_refresh_$userId',
        rememberMe: true,
      );

      // 6. Convert to UserModel with SAFE CASTING
      final user = UserModel(
        id: userData['id']?.toString() ?? userId,
        username: userData['username']?.toString() ?? username,
        role: userData['role']?.toString() ?? 'pekerja',
        namaLengkap: userData['nama_lengkap']?.toString() ?? namaLengkap,
        isActive: userData['is_active'] as bool? ?? true,
        createdAt: _parseDateTime(userData['created_at']),
        updatedAt: _parseDateTime(userData['updated_at']),
      );

      return user;
    } catch (e) {
      if (e.toString().contains('Exception:')) {
        rethrow;
      }
      throw Exception('Registrasi gagal: ${e.toString()}');
    }
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    // For simple mode, just throw not implemented
    throw Exception('Fitur reset password belum tersedia dalam mode sederhana');
  }

  @override
  Future<void> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    // For simple mode, just throw not implemented
    throw Exception('Fitur reset password belum tersedia dalam mode sederhana');
  }

  @override
  Future<UserModel> findUserByPhone(String noTelepon) async {
    final userData = await _supabaseService.getUserByPhone(noTelepon);
    if (userData == null) throw Exception('Nomor HP tidak ditemukan');
    return UserModel(
      id: userData['id']?.toString() ?? '',
      username: userData['username']?.toString() ?? '',
      role: userData['role']?.toString() ?? 'pekerja',
      namaLengkap: userData['nama_lengkap']?.toString() ?? '',
      email: userData['email']?.toString(),
      noTelepon: userData['no_telepon']?.toString(),
      isActive: userData['is_active'] as bool? ?? true,
      createdAt: _parseDateTime(userData['created_at']),
      updatedAt: _parseDateTime(userData['updated_at']),
    );
  }

  @override
  Future<void> resetPasswordByUserId({
    required String userId,
    required String newPassword,
  }) async {
    await _supabaseService.resetPasswordByUserId(
      userId: userId,
      newPassword: newPassword,
    );
  }

  @override
  Future<void> logout() async {
    try {
      // Clear session
      await _sessionService.clearSession();
    } catch (e) {
      // Ignore errors during logout
    }
  }

  @override
  Future<bool> isLoggedIn() async {
    try {
      // Check session validity
      return await _sessionService.isSessionValid();
    } catch (e) {
      return false;
    }
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    try {
      // 1. Get user ID dari storage
      final userId = await _storageService.getUserId();

      if (userId == null) {
        return null;
      }

      // 2. Get user data dari database
      final userData = await _supabaseService.getUserById(userId);

      if (userData == null) {
        return null;
      }

      // 3. Convert to UserModel with SAFE CASTING
      return UserModel(
        id: userData['id']?.toString() ?? userId,
        username: userData['username']?.toString() ?? '',
        role: userData['role']?.toString() ?? 'pekerja',
        namaLengkap: userData['nama_lengkap']?.toString() ?? '',
        isActive: userData['is_active'] as bool? ?? true,
        createdAt: _parseDateTime(userData['created_at']),
        updatedAt: _parseDateTime(userData['updated_at']),
      );
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> refreshToken() async {
    try {
      // Refresh session expiry
      await _sessionService.refreshSession();
    } catch (e) {
      rethrow;
    }
  }

  // Helper method to generate UUID
  String _generateUUID() {
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final random = timestamp.hashCode;
    return '$timestamp-$random-${random.hashCode}';
  }

  // Helper method to safely parse DateTime
  DateTime _parseDateTime(dynamic value) {
    if (value == null) return DateTime.now();
    try {
      if (value is String) {
        return DateTime.parse(value);
      }
      return DateTime.now();
    } catch (e) {
      return DateTime.now();
    }
  }
}
