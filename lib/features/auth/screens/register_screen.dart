import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/theme/app_colors.dart';
import '../../../providers/auth_provider.dart';

/// Register Screen
///
/// Screen untuk registrasi pekerja baru.
/// Bisa dipakai calon pekerja dari login atau owner dari menu internal.
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _namaLengkapController = TextEditingController();
  final _usernameController = TextEditingController();
  final _nomorHpController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;

  static const Color _primaryRed = Color(0xFFB71C1C);
  static const Color _textPrimary = Color(0xFF201A1A);
  static const Color _textSecondary = Color(0xFF534341);

  @override
  void dispose() {
    _namaLengkapController.dispose();
    _usernameController.dispose();
    _nomorHpController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final namaLengkap = _namaLengkapController.text.trim();
      final noTelepon = _normalizePhone(_nomorHpController.text);
      final username = _normalizeUsername(_usernameController.text);
      final isOwnerCreating = ref.read(currentUserProvider)?.isOwner ?? false;

      // Call repository directly (owner stays logged in)
      final authRepo = ref.read(authRepositoryProvider);
      await authRepo.registerPekerja(
        namaLengkap: namaLengkap,
        username: username,
        password: _passwordController.text,
        noTelepon: noTelepon,
      );

      if (!mounted) return;
      setState(() => _isLoading = false);

      _showPopUp(
        'Registrasi Berhasil!',
        isOwnerCreating
            ? 'Akun pekerja "$namaLengkap" berhasil didaftarkan.\n\nLogin nomor HP: $noTelepon\nUsername: $username'
            : 'Akun "$namaLengkap" berhasil dibuat.\n\nSilakan login menggunakan nomor HP $noTelepon atau username $username.',
        true,
        onClose: () {
          // Clear form
          _namaLengkapController.clear();
          _usernameController.clear();
          _nomorHpController.clear();
          _passwordController.clear();
          _confirmPasswordController.clear();
        },
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _isLoading = false);

      final errorMsg = e.toString().replaceAll('Exception: ', '');

      // Show specific messages for duplicate username or phone
      if (errorMsg.contains('Username sudah digunakan') ||
          errorMsg.contains('users_username_key')) {
        _showPopUp(
          'Username Sudah Digunakan',
          'Username "${_usernameController.text.trim()}" sudah dipakai oleh akun lain.\n\nSilakan gunakan username yang berbeda.',
          false,
        );
      } else if (errorMsg.contains('Nomor HP sudah terdaftar') ||
          errorMsg.contains('users_no_telepon_unique')) {
        _showPopUp(
          'Nomor HP Sudah Terdaftar',
          'Nomor HP yang Anda masukkan sudah digunakan oleh akun lain.\n\nSilakan gunakan nomor HP yang berbeda.',
          false,
        );
      } else if (errorMsg.contains('Email sudah terdaftar') ||
          errorMsg.contains('already registered')) {
        _showPopUp(
          'Akun Sudah Terdaftar',
          'Username atau email ini sudah terdaftar di sistem.\n\nSilakan gunakan username yang berbeda.',
          false,
        );
      } else if (errorMsg.contains('duplicate key') ||
          errorMsg.contains('already exists')) {
        _showPopUp(
          'Data Sudah Digunakan',
          'Username atau nomor HP yang Anda masukkan sudah terdaftar.\n\nSilakan gunakan data yang berbeda.',
          false,
        );
      } else {
        _showPopUp('Registrasi Gagal', 'Registrasi gagal: $errorMsg', false);
      }
    }
  }

  String _normalizeUsername(String value) {
    return value
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9_]+'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .replaceAll(RegExp(r'^_|_$'), '');
  }

  String _normalizePhone(String value) {
    final digits = value.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.startsWith('62')) return '+$digits';
    if (digits.startsWith('0')) return '+62${digits.substring(1)}';
    return '+62$digits';
  }

  String? _validatePhone(String? value) {
    final digits = value?.replaceAll(RegExp(r'[^0-9]'), '') ?? '';
    if (digits.isEmpty) return 'Nomor HP wajib diisi';
    if (digits.length < 9) return 'Nomor HP tidak valid';
    return null;
  }

  String? _validateUsername(String? value) {
    final username = _normalizeUsername(value ?? '');
    if (username.isEmpty) return 'Username wajib diisi';
    if (username.length < 3) return 'Username minimal 3 karakter';
    return null;
  }

  void _showPopUp(
    String title,
    String message,
    bool isSuccess, {
    VoidCallback? onClose,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (ctx) => Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Padding(
              padding: EdgeInsets.all(24.w),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isSuccess
                        ? Icons.check_circle_rounded
                        : Icons.error_outline_rounded,
                    color: isSuccess ? Colors.green[600] : _primaryRed,
                    size: 64.sp,
                  ),
                  SizedBox(height: 16.h),
                  Text(
                    title,
                    style: GoogleFonts.lexend(
                      fontSize: 18.sp,
                      fontWeight: FontWeight.w700,
                      color: _textPrimary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    message,
                    style: GoogleFonts.lexend(
                      fontSize: 14.sp,
                      color: _textSecondary,
                      height: 1.4,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 24.h),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(ctx);
                        if (onClose != null) onClose();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _primaryRed,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.r),
                        ),
                        padding: EdgeInsets.symmetric(vertical: 12.h),
                        elevation: 0,
                      ),
                      child: Text(
                        'Tutup',
                        style: GoogleFonts.lexend(
                          fontSize: 14.sp,
                          fontWeight: FontWeight.w600,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          // Header with Panda branding
          _buildHeader(),

          // Form content
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 24.w),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(height: 24.h),

                    // Title
                    Text(
                      'Registrasi Pekerja Baru',
                      style: GoogleFonts.lexend(
                        fontSize: 24.sp,
                        fontWeight: FontWeight.w700,
                        color: _primaryRed,
                      ),
                    ),
                    SizedBox(height: 8.h),
                    Text(
                      'Tambahkan anggota tim baru ke dalam sistem\noperasional Anda.',
                      style: GoogleFonts.lexend(
                        fontSize: 13.sp,
                        color: _textSecondary,
                        height: 1.5,
                      ),
                    ),
                    SizedBox(height: 24.h),

                    // Form Card
                    Container(
                      padding: EdgeInsets.all(20.w),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(color: Colors.grey[200]!),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Nama Lengkap
                          _buildLabel('Nama Lengkap'),
                          SizedBox(height: 8.h),
                          _buildTextField(
                            controller: _namaLengkapController,
                            hint: 'Masukkan nama lengkap',
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Nama lengkap wajib diisi';
                              }
                              return null;
                            },
                          ),
                          SizedBox(height: 20.h),

                          // Username
                          _buildLabel('Username'),
                          SizedBox(height: 8.h),
                          _buildTextField(
                            controller: _usernameController,
                            hint: 'contoh: zaenarif_putra',
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                RegExp(r'[a-zA-Z0-9_]'),
                              ),
                            ],
                            validator: _validateUsername,
                          ),
                          SizedBox(height: 20.h),

                          // Nomor HP
                          _buildLabel('Nomor HP'),
                          SizedBox(height: 8.h),
                          Row(
                            children: [
                              // +62 prefix
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 14.w,
                                  vertical: 16.h,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.grey[50],
                                  borderRadius: BorderRadius.circular(12.r),
                                  border: Border.all(color: Colors.grey[300]!),
                                ),
                                child: Text(
                                  '+62',
                                  style: GoogleFonts.lexend(
                                    fontSize: 14.sp,
                                    fontWeight: FontWeight.w500,
                                    color: _textPrimary,
                                  ),
                                ),
                              ),
                              SizedBox(width: 10.w),
                              Expanded(
                                child: _buildTextField(
                                  controller: _nomorHpController,
                                  hint: '8123456789',
                                  keyboardType: TextInputType.phone,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                  ],
                                  validator: _validatePhone,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 20.h),

                          // Buat Password
                          _buildLabel('Buat Password'),
                          SizedBox(height: 8.h),
                          _buildPasswordField(
                            controller: _passwordController,
                            hint: 'Minimal 8 karakter',
                            obscureText: _obscurePassword,
                            onToggle:
                                () => setState(
                                  () => _obscurePassword = !_obscurePassword,
                                ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Password wajib diisi';
                              }
                              if (value.length < 8) {
                                return 'Password minimal 8 karakter';
                              }
                              return null;
                            },
                          ),
                          SizedBox(height: 20.h),

                          // Konfirmasi Password
                          _buildLabel('Konfirmasi Password'),
                          SizedBox(height: 8.h),
                          _buildPasswordField(
                            controller: _confirmPasswordController,
                            hint: 'Minimal 8 karakter',
                            obscureText: _obscureConfirm,
                            onToggle:
                                () => setState(
                                  () => _obscureConfirm = !_obscureConfirm,
                                ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Konfirmasi password wajib diisi';
                              }
                              if (value != _passwordController.text) {
                                return 'Password tidak cocok';
                              }
                              return null;
                            },
                          ),
                          SizedBox(height: 24.h),

                          // Register Button
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton.icon(
                              onPressed: _isLoading ? null : _handleRegister,
                              icon:
                                  _isLoading
                                      ? SizedBox(
                                        width: 20.w,
                                        height: 20.w,
                                        child: const CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                      : Icon(
                                        Icons.group_add_rounded,
                                        size: 20.sp,
                                      ),
                              label: Text(
                                'Daftar Akun Pekerja',
                                style: GoogleFonts.lexend(
                                  fontSize: 16.sp,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: _primaryRed,
                                foregroundColor: Colors.white,
                                padding: EdgeInsets.symmetric(vertical: 16.h),
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12.r),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 24.h),

                    // Info Box
                    Container(
                      padding: EdgeInsets.all(16.w),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF0F1),
                        borderRadius: BorderRadius.circular(12.r),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            color: _primaryRed,
                            size: 20.sp,
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Text(
                              'Pekerja dapat login menggunakan nomor HP atau username. Password dapat diganti sendiri dari Pengaturan Profil setelah login.',
                              style: GoogleFonts.lexend(
                                fontSize: 12.sp,
                                color: _textSecondary,
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    SizedBox(height: 32.h),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 12.h,
        bottom: 16.h,
        left: 20.w,
        right: 20.w,
      ),
      decoration: const BoxDecoration(color: Color(0xFFFFF0F1)),
      child: Row(
        children: [
          // Panda mascot
          ClipOval(
            child: Image.asset(
              'assets/images/panda_mascot.png',
              width: 40.w,
              height: 40.w,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  width: 40.w,
                  height: 40.w,
                  decoration: const BoxDecoration(
                    color: _primaryRed,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.pets, color: Colors.white, size: 20.sp),
                );
              },
            ),
          ),
          SizedBox(width: 12.w),
          Text(
            'Panda Purchasing',
            style: GoogleFonts.lexend(
              fontSize: 18.sp,
              fontWeight: FontWeight.w700,
              color: _primaryRed,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.lexend(
        fontSize: 13.sp,
        fontWeight: FontWeight.w500,
        color: _textPrimary,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    TextInputType? keyboardType,
    List<TextInputFormatter>? inputFormatters,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      validator: validator,
      style: GoogleFonts.lexend(fontSize: 14.sp, color: _textPrimary),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.lexend(color: Colors.grey[400], fontSize: 14.sp),
        filled: true,
        fillColor: Colors.white,
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(color: Color(0xFFB71C1C)),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(color: Colors.red),
        ),
      ),
    );
  }

  Widget _buildPasswordField({
    required TextEditingController controller,
    required String hint,
    required bool obscureText,
    required VoidCallback onToggle,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      validator: validator,
      style: GoogleFonts.lexend(fontSize: 14.sp, color: _textPrimary),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: GoogleFonts.lexend(color: Colors.grey[400], fontSize: 14.sp),
        suffixIcon: IconButton(
          icon: Icon(
            obscureText
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
            color: Colors.grey[500],
            size: 20.sp,
          ),
          onPressed: onToggle,
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(color: Color(0xFFB71C1C)),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.r),
          borderSide: const BorderSide(color: Colors.red),
        ),
      ),
    );
  }
}
