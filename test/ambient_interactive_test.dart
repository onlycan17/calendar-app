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
import 'package:living_calendar/src/features/calendar_sync/application/calendar_sync_controller.dart';
import 'package:living_calendar/src/features/calendar_sync/domain/calendar_models.dart';
import 'package:living_calendar/src/features/media_library/application/media_library_controller.dart';
import 'package:living_calendar/src/features/settings/application/settings_controller.dart';

void main() {
  group('Ambient Interactive Features Tests', () {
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

    Widget createTestApp() {
      return ProviderScope(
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
            (ref) => Stream.value(const <CalendarEventSnapshot>[]),
          ),
        ],
        child: const LivingCalendarApp(),
      );
    }

    testWidgets(
      'Ambient Clock view renders properly and schedule card is shown',
      (WidgetTester tester) async {
        await tester.pumpWidget(createTestApp());
        settingsController.add(const AmbientSettings.defaults());
        await tester.pumpAndSettle();

        expect(find.text('Living Calendar'), findsOneWidget);
        expect(find.text('오늘의 일정'), findsOneWidget);
        expect(find.text('평온하고 비어 있는 하루 ✨'), findsOneWidget);
      },
    );

    testWidgets('mode switch chips meet the 48dp minimum touch target', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(createTestApp());
      settingsController.add(const AmbientSettings.defaults());
      await tester.pumpAndSettle();

      for (final String label in <String>[
        'Ambient Clock',
        'Calendar Frame',
        'Memory Timeline',
      ]) {
        final Size size = tester.getSize(find.byTooltip(label));
        expect(size.height, greaterThanOrEqualTo(48),
            reason: '$label 칩 높이가 48dp 미만입니다');
        expect(size.width, greaterThanOrEqualTo(48),
            reason: '$label 칩 너비가 48dp 미만입니다');
      }
    });

    testWidgets(
      'Switching to Calendar mode displays month navigation and day tiles',
      (WidgetTester tester) async {
        await tester.pumpWidget(createTestApp());
        settingsController.add(
          const AmbientSettings.defaults().copyWith(
            displayMode: DisplayMode.calendarFrame,
          ),
        );
        await tester.pumpAndSettle();

        // Check navigation buttons
        expect(find.text('오늘'), findsOneWidget);
        expect(find.byIcon(Icons.chevron_left), findsWidgets);
        expect(find.byIcon(Icons.chevron_right), findsWidgets);

        // Check weekday headers
        expect(find.text('일'), findsOneWidget);
        expect(find.text('토'), findsOneWidget);
      },
    );

    testWidgets('Switching to Memory Timeline displays 4 time slots', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(createTestApp());
      settingsController.add(
        const AmbientSettings.defaults().copyWith(
          displayMode: DisplayMode.memoryTimeline,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('오늘의 흐름'), findsOneWidget);
      expect(find.text('아침'), findsOneWidget);
      expect(find.text('낮'), findsOneWidget);
      expect(find.text('저녁'), findsOneWidget);
      expect(find.text('밤'), findsOneWidget);
    });
  });
}
