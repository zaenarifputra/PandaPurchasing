import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_model.freezed.dart';
part 'user_model.g.dart';

/// User Model
///
/// Model untuk data user (Owner dan Pekerja).
/// Menggunakan Freezed untuk immutability dan JSON serialization.
@freezed
class UserModel with _$UserModel {
  const UserModel._();

  const factory UserModel({
    required String id,
    required String username,
    required String namaLengkap,
    required String role, // 'owner' atau 'pekerja'
    String? email,
    String? noTelepon,
    @Default(true) bool isActive,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) = _UserModel;

  /// Factory untuk create dari JSON
  factory UserModel.fromJson(Map<String, dynamic> json) =>
      _$UserModelFromJson(json);

  /// Helper getter untuk check apakah user adalah owner
  bool get isOwner => role.toLowerCase() == 'owner';

  /// Helper getter untuk check apakah user adalah pekerja
  bool get isPekerja => role.toLowerCase() == 'pekerja';

  /// Helper getter untuk display name
  String get displayName => namaLengkap;

  /// Helper getter untuk initials (untuk avatar)
  String get initials {
    final names = namaLengkap.split(' ');
    if (names.length >= 2) {
      return '${names[0][0]}${names[1][0]}'.toUpperCase();
    }
    return namaLengkap.substring(0, 2).toUpperCase();
  }
}
