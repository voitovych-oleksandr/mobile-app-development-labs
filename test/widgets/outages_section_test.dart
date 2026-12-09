import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_labs/domain/errors/domain_exception.dart';
import 'package:mobile_labs/domain/models/outage_slot.dart';
import 'package:mobile_labs/domain/repositories/outage_repository.dart';
import 'package:mobile_labs/logic/outages/outages_cubit.dart';
import 'package:mobile_labs/widgets/outages_section.dart';

const OutageSlot _slot = OutageSlot(id: '1', startHour: 8, endHour: 12);

class _Repo implements OutageRepository {
  _Repo({this.items = const <OutageSlot>[], this.error, this.hang = false});

  final List<OutageSlot> items;
  final Object? error;
  final bool hang;
  int getAllCalls = 0;

  @override
  Future<List<OutageSlot>> getAll() async {
    getAllCalls++;
    if (hang) await Completer<void>().future;
    final Object? e = error;
    if (e != null) throw e;
    return items;
  }

  @override
  Future<void> add(OutageSlot slot) async {}

  @override
  Future<void> update(OutageSlot slot) async {}

  @override
  Future<void> delete(String id) async {}
}

Widget _host(OutagesCubit cubit) {
  return BlocProvider<OutagesCubit>.value(
    value: cubit,
    child: const MaterialApp(
      home: Scaffold(body: SingleChildScrollView(child: OutagesSection())),
    ),
  );
}

void main() {
  testWidgets('спінер, поки запит триває', (WidgetTester tester) async {
    final OutagesCubit cubit = OutagesCubit(repository: _Repo(hang: true));
    unawaited(cubit.load());
    await tester.pumpWidget(_host(cubit));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('після успіху показує відключення', (WidgetTester tester) async {
    final OutagesCubit cubit = OutagesCubit(
      repository: _Repo(items: <OutageSlot>[_slot]),
    );
    await tester.pumpWidget(_host(cubit));
    await cubit.load();
    await tester.pump();

    expect(find.text('8:00 – 12:00'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('помилка з сервера: текст і повторити', (
    WidgetTester tester,
  ) async {
    final _Repo repo = _Repo(
      error: const DomainException('Сервер недоступний. Перевірте інтернет.'),
    );
    final OutagesCubit cubit = OutagesCubit(repository: repo);
    await tester.pumpWidget(_host(cubit));
    await cubit.load();
    await tester.pump();

    expect(
      find.text('Сервер недоступний. Перевірте інтернет.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Повторити'));
    await tester.pump();
    expect(repo.getAllCalls, 2);
  });

  testWidgets('інша помилка: загальне повідомлення', (
    WidgetTester tester,
  ) async {
    final OutagesCubit cubit = OutagesCubit(
      repository: _Repo(error: StateError('збій')),
    );
    await tester.pumpWidget(_host(cubit));
    await cubit.load();
    await tester.pump();

    expect(find.text('Не вдалося завантажити відключення.'), findsOneWidget);
  });
}
