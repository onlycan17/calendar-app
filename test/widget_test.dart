import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:living_calendar/src/data/app_database.dart';
import 'package:living_calendar/src/data/database_provider.dart';
import 'package:living_calendar/src/app.dart';
import 'package:living_calendar/src/features/ambient_display/domain/ambient_settings.dart';
import 'package:living_calendar/src/features/calendar_sync/application/calendar_sync_controller.dart';
import 'package:living_calendar/src/features/calendar_sync/domain/calendar_models.dart';
import 'package:living_calendar/src/features/media_library/application/media_library_controller.dart';
import 'package:living_calendar/src/features/settings/application/settings_controller.dart';

void main() {
  testWidgets('renders the Living Calendar shell', (WidgetTester tester) async {
    final database = AppDatabase(NativeDatabase.memory());
    addTearDown(database.close);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          mediaLibraryControllerProvider.overrideWith(
            (ref) => MediaLibraryController(database),
          ),
          calendarSyncControllerProvider.overrideWith(
            (ref) => CalendarSyncController(database),
          ),
          ambientSettingsProvider.overrideWith(
            (ref) => Stream.value(const AmbientSettings.defaults()),
          ),
          calendarEventsProvider.overrideWith(
            (ref) => Stream.value(const <CalendarEventSnapshot>[]),
          ),
        ],
        child: const LivingCalendarApp(),
      ),
    );
    await tester.pump();

    expect(find.text('Living Calendar'), findsOneWidget);
    expect(find.byIcon(Icons.photo_library), findsOneWidget);
    expect(find.byIcon(Icons.add_circle_outline), findsOneWidget);
  });
}
