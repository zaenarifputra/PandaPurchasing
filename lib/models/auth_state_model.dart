import 'package:freezed_annotation/freezed_annotation.dart';
import 'user_model.dart';

part 'auth_state_model.freezed.dart';

/// Auth State Model
///
/// Model untuk mengelola state authentication menggunakan Freezed.
/// Menggunakan union types untuk represent berbagai state:
/// - initial: State awal
/// - loading: Sedang proses (login, register, dll)
/// - authenticated: User sudah login
/// - unauthenticated: User belum login
/// - error: Terjadi error
@freezed
class AuthState with _$AuthState {
  const factory AuthState.initial() = AuthStateInitial;
  const factory AuthState.loading() = AuthStateLoading;
  const factory AuthState.authenticated(UserModel user) =
      AuthStateAuthenticated;
  const factory AuthState.unauthenticated() = AuthStateUnauthenticated;
  const factory AuthState.error(String message) = AuthStateError;
}
