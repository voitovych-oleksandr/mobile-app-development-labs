import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_labs/domain/errors/domain_exception.dart';
import 'package:mobile_labs/logic/auth/auth_cubit.dart';
import 'package:mobile_labs/logic/auth/auth_state.dart';

import '../../fakes/fake_auth_repository.dart';
import '../../fakes/fake_network_service.dart';

const String _email = 'test@example.com';
const String _password = 'powerplan1';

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

  group('register', () {
    blocTest<AuthCubit, AuthState>(
      'mismatched confirm shows field error',
      build: buildCubit,
      act: (AuthCubit cubit) => cubit.register(
        name: 'Oleksandr',
        email: _email,
        password: _password,
        confirm: 'other123',
      ),
      expect: () => <Matcher>[
        isA<AuthState>().having(
          (AuthState s) => s.fieldErrors.confirmPassword,
          'confirm',
          isNotNull,
        ),
      ],
    );

    blocTest<AuthCubit, AuthState>(
      'success emits registered',
      build: buildCubit,
      act: (AuthCubit cubit) => cubit.register(
        name: 'Oleksandr',
        email: _email,
        password: _password,
        confirm: _password,
      ),
      expect: () => const <AuthState>[
        AuthState(status: AuthStatus.loading),
        AuthState(status: AuthStatus.registered),
      ],
    );

    blocTest<AuthCubit, AuthState>(
      'repository error becomes failure message',
      build: () {
        repo.registerError = const DomainException('Email уже зайнятий');
        return buildCubit();
      },
      act: (AuthCubit cubit) => cubit.register(
        name: 'Oleksandr',
        email: _email,
        password: _password,
        confirm: _password,
      ),
      expect: () => const <AuthState>[
        AuthState(status: AuthStatus.loading),
        AuthState(status: AuthStatus.failure, message: 'Email уже зайнятий'),
      ],
    );
  });

  blocTest<AuthCubit, AuthState>(
    'signOut emits unauthenticated and clears user',
    build: buildCubit,
    act: (AuthCubit cubit) => cubit.signOut(),
    expect: () => const <AuthState>[
      AuthState(status: AuthStatus.unauthenticated),
    ],
    verify: (AuthCubit cubit) => expect(repo.signOutCalls, 1),
  );
}
