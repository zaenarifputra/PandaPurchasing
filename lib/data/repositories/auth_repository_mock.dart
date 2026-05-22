import 'auth_repository.dart';
import '../../models/user_model.dart';

/// Mock Auth Repository
///
/// Repository dummy untuk testing UI tanpa backend.
/// Return data dummy untuk semua operations.
class AuthRepositoryMock implements AuthRepository {
  // Dummy users database
  final List<Map<String, dynamic>> _dummyUsers = [
    {
      'id': '1',
      'username': 'owner',
      'namaLengkap': 'Owner Panda',
      'email': 'owner@panda.com',
      'noTelepon': '081234567890',
      'role': 'owner',
      'isActive': true,
      'createdAt': null,
      'updatedAt': null,
    },
    {
      'id': '2',
      'username': 'pekerja1',
      'namaLengkap': 'Pekerja Satu',
      'email': 'pekerja1@panda.com',
      'noTelepon': '081234567891',
      'role': 'pekerja',
      'isActive': true,
      'createdAt': null,
      'updatedAt': null,
    },
    {
      'id': '3',
      'username': 'pekerja2',
      'namaLengkap': 'Pekerja Dua',
      'email': 'pekerja2@panda.com',
      'noTelepon': '081234567892',
      'role': 'pekerja',
      'isActive': true,
      'createdAt': null,
      'updatedAt': null,
    },
  ];

  // Simulated logged in user
  UserModel? _currentUser;

  @override
  Future<UserModel> login(String username, String password) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));

    // Find user by username
    final userData = _dummyUsers.firstWhere(
      (user) => user['username'] == username,
      orElse: () => throw Exception('Username tidak ditemukan'),
    );

    // Simulate password check (accept any password for demo)
    if (password.isEmpty) {
      throw Exception('Password tidak boleh kosong');
    }

    // Create user model
    _currentUser = UserModel.fromJson(userData);
    return _currentUser!;
  }

  @override
  Future<UserModel> registerPekerja({
    required String namaLengkap,
    required String username,
    required String password,
    String? email,
    String? noTelepon,
  }) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));

    // Check if username exists
    final exists = _dummyUsers.any((user) => user['username'] == username);
    if (exists) {
      throw Exception('Username sudah digunakan');
    }

    // Create new user
    final newUser = {
      'id': DateTime.now().millisecondsSinceEpoch.toString(),
      'username': username,
      'namaLengkap': namaLengkap,
      'email': email,
      'noTelepon': noTelepon,
      'role': 'pekerja',
      'isActive': true,
      'createdAt': null,
      'updatedAt': null,
    };

    // Add to dummy database
    _dummyUsers.add(newUser);

    // Create user model
    _currentUser = UserModel.fromJson(newUser);
    return _currentUser!;
  }

  @override
  Future<void> sendPasswordResetEmail(String email) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));

    // Check if email exists
    final exists = _dummyUsers.any((user) => user['email'] == email);
    if (!exists) {
      throw Exception('Email tidak ditemukan');
    }

    // Simulate success (no actual email sent)
    return;
  }

  @override
  Future<void> resetPassword({
    required String token,
    required String newPassword,
  }) async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 1));

    // Simulate success
    return;
  }

  @override
  Future<UserModel> findUserByPhone(String noTelepon) async {
    await Future.delayed(const Duration(milliseconds: 500));
    final digits = noTelepon.replaceAll(RegExp(r'[^0-9]'), '');
    final userData = _dummyUsers.firstWhere((user) {
      final phone = user['noTelepon']?.toString() ?? '';
      return phone.replaceAll(RegExp(r'[^0-9]'), '') == digits;
    }, orElse: () => throw Exception('Nomor HP tidak ditemukan'));

    return UserModel.fromJson(userData);
  }

  @override
  Future<void> resetPasswordByUserId({
    required String userId,
    required String newPassword,
  }) async {
    await Future.delayed(const Duration(milliseconds: 500));
    if (!_dummyUsers.any((user) => user['id'] == userId)) {
      throw Exception('Akun tidak ditemukan');
    }
  }

  @override
  Future<void> logout() async {
    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 500));

    // Clear current user
    _currentUser = null;
  }

  @override
  Future<bool> isLoggedIn() async {
    // Check if user is logged in
    return _currentUser != null;
  }

  @override
  Future<UserModel?> getCurrentUser() async {
    return _currentUser;
  }

  @override
  Future<void> refreshToken() async {
    // Simulate token refresh
    await Future.delayed(const Duration(milliseconds: 500));
  }
}
