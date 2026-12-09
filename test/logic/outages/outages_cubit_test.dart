import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_labs/domain/errors/domain_exception.dart';
import 'package:mobile_labs/domain/models/outage_slot.dart';
import 'package:mobile_labs/domain/repositories/outage_repository.dart';
import 'package:mobile_labs/logic/outages/outages_cubit.dart';
import 'package:mobile_labs/logic/outages/outages_state.dart';

const OutageSlot _slot = OutageSlot(id: '1', startHour: 8, endHour: 12);

class _FakeOutageRepository implements OutageRepository {
  List<OutageSlot> items = <OutageSlot>[_slot];
  DomainException? error;
  int getAllCalls = 0;

  void _check() {
    final DomainException? e = error;
    if (e != null) throw e;
  }

  @override
  Future<List<OutageSlot>> getAll() async {
    getAllCalls++;
    _check();
    return items;
  }

  @override
  Future<void> add(OutageSlot slot) async => _check();

  @override
  Future<void> update(OutageSlot slot) async => _check();

  @override
  Future<void> delete(String id) async => _check();
}

void main() {
  late _FakeOutageRepository repo;

  OutagesCubit buildCubit() => OutagesCubit(repository: repo);

  setUp(() {
    repo = _FakeOutageRepository();
  });

  group('load', () {
    blocTest<OutagesCubit, OutagesState>(
      'emits loading then loaded with list',
      build: buildCubit,
      act: (OutagesCubit cubit) => cubit.load(),
      expect: () => <OutagesState>[
        const OutagesState(status: OutagesStatus.loading),
        const OutagesState(
          status: OutagesStatus.loaded,
          outages: <OutageSlot>[_slot],
        ),
      ],
    );

    blocTest<OutagesCubit, OutagesState>(
      'domain error becomes loadError',
      build: () {
        repo.error = const DomainException('Сервер недоступний');
        return buildCubit();
      },
      act: (OutagesCubit cubit) => cubit.load(),
      expect: () => const <OutagesState>[
        OutagesState(status: OutagesStatus.loading),
        OutagesState(
          status: OutagesStatus.failure,
          loadError: 'Сервер недоступний',
        ),
      ],
    );
  });

  group('actions', () {
    blocTest<OutagesCubit, OutagesState>(
      'successful add reloads list from repository',
      build: buildCubit,
      act: (OutagesCubit cubit) => cubit.add(_slot),
      expect: () => const <OutagesState>[
        OutagesState(
          status: OutagesStatus.loaded,
          outages: <OutageSlot>[_slot],
        ),
      ],
      verify: (_) => expect(repo.getAllCalls, 1),
    );

    blocTest<OutagesCubit, OutagesState>(
      'failed delete sets actionError and does not reload',
      build: () {
        repo.error = const DomainException('Сервер недоступний');
        return buildCubit();
      },
      act: (OutagesCubit cubit) => cubit.delete('1'),
      expect: () => const <OutagesState>[
        OutagesState(actionError: 'Сервер недоступний'),
      ],
      verify: (_) => expect(repo.getAllCalls, 0),
    );

    blocTest<OutagesCubit, OutagesState>(
      'same error twice emits twice (actionError is cleared between)',
      build: () {
        repo.error = const DomainException('Сервер недоступний');
        return buildCubit();
      },
      act: (OutagesCubit cubit) async {
        await cubit.update(_slot);
        await cubit.update(_slot);
      },
      expect: () => const <OutagesState>[
        OutagesState(actionError: 'Сервер недоступний'),
        OutagesState(),
        OutagesState(actionError: 'Сервер недоступний'),
      ],
    );
  });
}
