import 'package:equatable/equatable.dart';
import 'package:mobile_labs/domain/models/user.dart';

enum AuthStatus {
  initial,
  loading,
  authenticated,
  unauthenticated,
  registered,
  failure,
}

class AuthFieldErrors extends Equatable {
  const AuthFieldErrors({
    this.name,
    this.email,
    this.password,
    this.confirmPassword,
  });

  final String? name;
  final String? email;
  final String? password;
  final String? confirmPassword;

  bool get hasAny =>
      name != null ||
      email != null ||
      password != null ||
      confirmPassword != null;

  @override
  List<Object?> get props => <Object?>[name, email, password, confirmPassword];
}

class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.message,
    this.fieldErrors = const AuthFieldErrors(),
  });

  final AuthStatus status;
  final User? user;
  final String? message;
  final AuthFieldErrors fieldErrors;

  bool get isLoading => status == AuthStatus.loading;

  @override
  List<Object?> get props => <Object?>[status, user, message, fieldErrors];
}
