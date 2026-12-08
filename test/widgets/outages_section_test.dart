import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_labs/domain/errors/domain_exception.dart';
import 'package:mobile_labs/domain/models/outage_slot.dart';
import 'package:mobile_labs/widgets/outages_section.dart';

const OutageSlot _slot = OutageSlot(id: '1', startHour: 8, endHour: 12);

Widget _host(Future<List<OutageSlot>> future, {VoidCallback? onRetry}) {
  return MaterialApp(
    home: Scaffold(
      body: SingleChildScrollView(
        child: OutagesSection(
          future: future,
          onAdd: () {},
          onRetry: onRetry ?? () {},
          onEdit: (OutageSlot slot) {},
          onDelete: (OutageSlot slot) {},
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('спінер, поки запит триває', (WidgetTester tester) async {
    final Completer<List<OutageSlot>> pending = Completer<List<OutageSlot>>();
    await tester.pumpWidget(_host(pending.future));

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('після успіху показує відключення', (WidgetTester tester) async {
    final Completer<List<OutageSlot>> done = Completer<List<OutageSlot>>();
    await tester.pumpWidget(_host(done.future));

    done.complete(<OutageSlot>[_slot]);
    await tester.pump();

    expect(find.text('8:00 – 12:00'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('помилка з сервера: текст і повторити', (
    WidgetTester tester,
  ) async {
    final Completer<List<OutageSlot>> failed = Completer<List<OutageSlot>>();
    bool retried = false;
    await tester.pumpWidget(
      _host(
        failed.future,
        onRetry: () {
          retried = true;
        },
      ),
    );

    failed.completeError(
      const DomainException('Сервер недоступний. Перевірте інтернет.'),
    );
    await tester.pump();

    expect(
      find.text('Сервер недоступний. Перевірте інтернет.'),
      findsOneWidget,
    );
    await tester.tap(find.text('Повторити'));
    expect(retried, isTrue);
  });

  testWidgets('інша помилка: загальне повідомлення', (
    WidgetTester tester,
  ) async {
    final Completer<List<OutageSlot>> failed = Completer<List<OutageSlot>>();
    await tester.pumpWidget(_host(failed.future));

    failed.completeError(StateError('збій'));
    await tester.pump();

    expect(find.text('Не вдалося завантажити відключення.'), findsOneWidget);
  });
}
