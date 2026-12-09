import 'package:mobile_labs/domain/errors/domain_exception.dart';
import 'package:mobile_labs/domain/models/user.dart';
import 'package:mobile_labs/domain/repositories/auth_repository.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({this.user, this.signInError, this.registerError});

  User? user;
  DomainException? signInError;
  DomainException? registerError;
  int signInCalls = 0;
  int signOutCalls = 0;

  @override
  User? get currentUser => user;

  @override
  Future<User?> restoreSession() async => user;

  @override
  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final DomainException? error = registerError;
    if (error != null) throw error;
  }

  @override
  Future<User> signIn({required String email, required String password}) async {
    signInCalls++;
    final DomainException? error = signInError;
    if (error != null) throw error;
    final User signedIn = User(email: email, name: 'Oleksandr');
    user = signedIn;
    return signedIn;
  }

  @override
  Future<void> signOut() async {
    signOutCalls++;
    user = null;
  }
}
