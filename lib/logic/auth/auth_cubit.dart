import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_labs/domain/errors/domain_exception.dart';
import 'package:mobile_labs/domain/models/user.dart';
import 'package:mobile_labs/domain/repositories/auth_repository.dart';
import 'package:mobile_labs/domain/services/network_service.dart';
import 'package:mobile_labs/domain/validators/validators.dart';
import 'package:mobile_labs/logic/auth/auth_state.dart';

const String _offlineSignInMessage = 'Немає інтернету. Вхід недоступний.';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({required this.authRepository, required this.networkService})
    : super(AuthState(user: authRepository.currentUser));

  final AuthRepository authRepository;
  final NetworkService networkService;

  Future<void> signIn({required String email, required String password}) async {
    final AuthFieldErrors errors = AuthFieldErrors(
      email: AuthValidator.email(email),
      password: AuthValidator.password(password),
    );
    if (errors.hasAny) {
      emit(AuthState(fieldErrors: errors, user: state.user));
      return;
    }

    emit(AuthState(status: AuthStatus.loading, user: state.user));
    try {
      final bool online = await networkService.isOnline();
      if (!online) {
        emit(_failure(_offlineSignInMessage));
        return;
      }
      final User user = await authRepository.signIn(
        email: email,
        password: password,
      );
      emit(AuthState(status: AuthStatus.authenticated, user: user));
    } on DomainException catch (e) {
      emit(_failure(e.message));
    }
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String confirm,
  }) async {
    final AuthFieldErrors errors = AuthFieldErrors(
      name: AuthValidator.name(name),
      email: AuthValidator.email(email),
      password: AuthValidator.password(password),
      confirmPassword: AuthValidator.confirmPassword(password, confirm),
    );
    if (errors.hasAny) {
      emit(AuthState(fieldErrors: errors, user: state.user));
      return;
    }

    emit(AuthState(status: AuthStatus.loading, user: state.user));
    try {
      await authRepository.register(
        name: name,
        email: email,
        password: password,
      );
      emit(AuthState(status: AuthStatus.registered, user: state.user));
    } on DomainException catch (e) {
      emit(_failure(e.message));
    }
  }

  Future<void> signOut() async {
    await authRepository.signOut();
    emit(const AuthState(status: AuthStatus.unauthenticated));
  }

  AuthState _failure(String text) {
    return AuthState(
      status: AuthStatus.failure,
      message: text,
      user: state.user,
    );
  }
}
