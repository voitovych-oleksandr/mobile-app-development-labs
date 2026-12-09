import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_labs/domain/models/outage_draft.dart';
import 'package:mobile_labs/domain/models/outage_slot.dart';
import 'package:mobile_labs/domain/repositories/outage_repository.dart';
import 'package:mobile_labs/logic/outages/outages_cubit.dart';
import 'package:mobile_labs/logic/outages/outages_state.dart';

class _Repo implements OutageRepository {
  int writes = 0;

  @override
  Future<List<OutageSlot>> getAll() async => <OutageSlot>[];

  @override
  Future<void> add(OutageSlot slot) async {
    writes++;
  }

  @override
  Future<void> update(OutageSlot slot) async {
    writes++;
  }

  @override
  Future<void> delete(String id) async {}
}

void main() {
  late _Repo repo;

  OutagesCubit buildCubit() => OutagesCubit(repository: repo);

  setUp(() {
    repo = _Repo();
  });

  blocTest<OutagesCubit, OutagesState>(
    'non-numeric hours: actionError, repository not called',
    build: buildCubit,
    act: (OutagesCubit cubit) =>
        cubit.save(const OutageDraft(start: 'abc', end: '12')),
    expect: () => const <OutagesState>[
      OutagesState(actionError: 'Введіть години цілими числами'),
    ],
    verify: (_) => expect(repo.writes, 0),
  );

  blocTest<OutagesCubit, OutagesState>(
    'end before start: actionError, repository not called',
    build: buildCubit,
    act: (OutagesCubit cubit) =>
        cubit.save(const OutageDraft(start: '12', end: '8')),
    expect: () => const <OutagesState>[
      OutagesState(
        actionError: 'Кінець відключення має бути пізніше за початок',
      ),
    ],
    verify: (_) => expect(repo.writes, 0),
  );

  blocTest<OutagesCubit, OutagesState>(
    'new valid draft calls add',
    build: buildCubit,
    act: (OutagesCubit cubit) =>
        cubit.save(const OutageDraft(start: '8', end: '12')),
    expect: () => const <OutagesState>[
      OutagesState(status: OutagesStatus.loaded, outages: <OutageSlot>[]),
    ],
    verify: (_) => expect(repo.writes, 1),
  );

  blocTest<OutagesCubit, OutagesState>(
    'existing draft with id calls update',
    build: buildCubit,
    act: (OutagesCubit cubit) =>
        cubit.save(const OutageDraft(id: '1', start: '8', end: '12')),
    expect: () => const <OutagesState>[
      OutagesState(status: OutagesStatus.loaded, outages: <OutageSlot>[]),
    ],
    verify: (_) => expect(repo.writes, 1),
  );
}
