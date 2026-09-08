import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:living_calendar/src/app.dart';
import 'package:living_calendar/src/data/app_database.dart';
import 'package:living_calendar/src/data/database_provider.dart';
import 'package:living_calendar/src/features/ambient_display/domain/ambient_settings.dart';
import 'package:living_calendar/src/features/ambient_display/domain/display_mode.dart';
import 'package:living_calendar/src/features/ambient_display/presentation/views/calendar_frame_view.dart';
import 'package:living_calendar/src/features/calendar_sync/application/calendar_sync_controller.dart';
import 'package:living_calendar/src/features/calendar_sync/domain/calendar_models.dart';
import 'package:living_calendar/src/features/media_library/application/media_library_controller.dart';
import 'package:living_calendar/src/features/settings/application/settings_controller.dart';

void main() {
  late AppDatabase database;
  late StreamController<AmbientSettings> settingsController;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    settingsController = StreamController<AmbientSettings>.broadcast();
  });

  tearDown(() async {
    await settingsController.close();
    await database.close();
  });

  void setSurface(WidgetTester tester, Size size) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);
  }

  Future<void> pumpCalendarMode(WidgetTester tester) async {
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
            (ref) => settingsController.stream,
          ),
          calendarEventsProvider.overrideWith(
            (ref) => Stream.value(<CalendarEventSnapshot>[
              CalendarEventSnapshot(
                id: 'e1',
                title: '팀 미팅',
                startsAt: DateTime.now(),
                endsAt: DateTime.now().add(const Duration(hours: 1)),
                calendarId: 'primary',
              ),
            ]),
          ),
        ],
        child: const LivingCalendarApp(),
      ),
    );
    settingsController.add(
      const AmbientSettings.defaults().copyWith(
        displayMode: DisplayMode.calendarFrame,
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('calendar frame renders on a portrait phone without overflow', (
    WidgetTester tester,
  ) async {
    setSurface(tester, const Size(375, 667));
    await pumpCalendarMode(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('오늘'), findsOneWidget);
    expect(find.textContaining(RegExp(r'^\d{4}년 \d{1,2}월$')), findsOneWidget);
  });

  testWidgets('calendar frame renders on a landscape phone without overflow', (
    WidgetTester tester,
  ) async {
    // Landscape phones have tablet-like width but short height; they must not
    // be treated as wide layout.
    setSurface(tester, const Size(844, 390));
    await pumpCalendarMode(tester);

    expect(tester.takeException(), isNull);
    expect(find.text('오늘'), findsOneWidget);
  });

  testWidgets('month navigation does not overflow on a portrait phone', (
    WidgetTester tester,
  ) async {
    setSurface(tester, const Size(375, 667));
    await pumpCalendarMode(tester);

    // The status strip also has chevron buttons, so scope to the calendar.
    Finder navIcon(IconData icon) => find.descendant(
      of: find.byType(AmbientCalendarFrameView),
      matching: find.byIcon(icon),
    );

    await tester.tap(navIcon(Icons.chevron_right));
    await tester.pumpAndSettle();
    await tester.tap(navIcon(Icons.chevron_left));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
