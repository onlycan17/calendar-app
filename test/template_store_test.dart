import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:living_calendar/src/data/app_database.dart';
import 'package:living_calendar/src/data/database_provider.dart';
import 'package:living_calendar/src/features/ambient_display/domain/ambient_settings.dart';
import 'package:living_calendar/src/features/ambient_display/presentation/sheets/template_store_sheet.dart';

void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  Future<void> pumpStoreSheet(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [appDatabaseProvider.overrideWithValue(database)],
        child: MaterialApp(
          home: Scaffold(
            body: AmbientTemplateStoreSheet(
              settings: const AmbientSettings.defaults(),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('every template card exposes its name as a semantic label', (
    tester,
  ) async {
    await pumpStoreSheet(tester);

    expect(find.text('Photo Frame'), findsOneWidget);
    expect(find.byTooltip('Photo Frame 적용 중'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Moonlit Lake'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('Moonlit Lake'), findsOneWidget);
    expect(find.byTooltip('Moonlit Lake 적용하기'), findsOneWidget);
  });
}
