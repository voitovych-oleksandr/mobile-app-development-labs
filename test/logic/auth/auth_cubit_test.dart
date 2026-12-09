import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_labs/domain/errors/domain_exception.dart';
import 'package:mobile_labs/domain/models/user.dart';
import 'package:mobile_labs/logic/auth/auth_cubit.dart';
import 'package:mobile_labs/logic/auth/auth_state.dart';

import '../../fakes/fake_auth_repository.dart';
import '../../fakes/fake_network_service.dart';

const String _email = 'test@example.com';
const String _password = 'powerplan1';
const String _offline = 'Немає інтернету. Вхід недоступний.';

void main() {
  late FakeAuthRepository repo;
  late FakeNetworkService network;

  AuthCubit buildCubit() =>
      AuthCubit(authRepository: repo, networkService: network);

  setUp(() {
    repo = FakeAuthRepository();
    network = FakeNetworkService();
  });

  tearDown(() => network.close());

  test('initial state takes current user from repository', () async {
    repo.user = const User(email: _email, name: 'Oleksandr');
    final AuthCubit cubit = buildCubit();
    expect(cubit.state.user?.email, _email);
    await cubit.close();
  });

  group('signIn', () {
    blocTest<AuthCubit, AuthState>(
      'shows field errors and does not call repository',
      build: buildCubit,
      act: (AuthCubit cubit) => cubit.signIn(email: 'bad', password: '1'),
      expect: () => <Matcher>[
        isA<AuthState>()
            .having((AuthState s) => s.fieldErrors.email, 'email', isNotNull)
            .having(
              (AuthState s) => s.fieldErrors.password,
              'password',
              isNotNull,
            ),
      ],
      verify: (AuthCubit cubit) => expect(repo.signInCalls, 0),
    );

    blocTest<AuthCubit, AuthState>(
      'offline: fails without calling repository',
      build: buildCubit,
      setUp: () => network.online = false,
      act: (AuthCubit cubit) =>
          cubit.signIn(email: _email, password: _password),
      expect: () => const <AuthState>[
        AuthState(status: AuthStatus.loading),
        AuthState(status: AuthStatus.failure, message: _offline),
      ],
      verify: (AuthCubit cubit) => expect(repo.signInCalls, 0),
    );

    blocTest<AuthCubit, AuthState>(
      'success emits authenticated with user',
      build: buildCubit,
      act: (AuthCubit cubit) =>
          cubit.signIn(email: _email, password: _password),
      expect: () => <Matcher>[
        isA<AuthState>().having(
          (AuthState s) => s.status,
          'status',
          AuthStatus.loading,
        ),
        isA<AuthState>()
            .having(
              (AuthState s) => s.status,
              'status',
              AuthStatus.authenticated,
            )
            .having((AuthState s) => s.user?.email, 'email', _email),
      ],
      verify: (AuthCubit cubit) => expect(repo.signInCalls, 1),
    );

    blocTest<AuthCubit, AuthState>(
      'repository error becomes failure message',
      build: () {
        repo.signInError = const DomainException('Невірний email або пароль');
        return buildCubit();
      },
      act: (AuthCubit cubit) =>
          cubit.signIn(email: _email, password: _password),
      expect: () => const <AuthState>[
        AuthState(status: AuthStatus.loading),
        AuthState(
          status: AuthStatus.failure,
          message: 'Невірний email або пароль',
        ),
      ],
    );
  });
}
