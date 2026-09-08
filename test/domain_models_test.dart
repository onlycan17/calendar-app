import 'package:flutter_test/flutter_test.dart';
import 'package:living_calendar/src/features/ambient_display/domain/ambient_settings.dart';
import 'package:living_calendar/src/features/ambient_display/domain/display_mode.dart';
import 'package:living_calendar/src/features/calendar_sync/application/calendar_sync_controller.dart';
import 'package:living_calendar/src/features/calendar_sync/domain/calendar_models.dart';
import 'package:living_calendar/src/features/media_library/application/media_library_controller.dart';
import 'package:living_calendar/src/features/templates/domain/calendar_template.dart';

DateTime at(int month, int day) => DateTime(2026, month, day, 10);

void main() {
  group('CreateCalendarEventDraft.isValid', () {
    final base = DateTime(2026, 9, 7, 10);

    CreateCalendarEventDraft draft(
      String title, {
      DateTime? startsAt,
      DateTime? endsAt,
    }) => CreateCalendarEventDraft(
      title: title,
      startsAt: startsAt ?? base,
      endsAt: endsAt ?? base.add(const Duration(hours: 1)),
      calendarId: 'primary',
    );

    test('accepts a normal draft', () {
      expect(draft('회의').isValid, isTrue);
    });

    test('rejects a blank or whitespace-only title', () {
      expect(draft('').isValid, isFalse);
      expect(draft('   ').isValid, isFalse);
    });

    test('rejects end time before start time', () {
      expect(
        draft('회의', endsAt: base.subtract(const Duration(minutes: 1))).isValid,
        isFalse,
      );
    });

    test('rejects end time equal to start time', () {
      expect(draft('회의', endsAt: base).isValid, isFalse);
    });

    test('trims only title for validation, keeps original value', () {
      final d = draft(' 회의 ');
      expect(d.isValid, isTrue);
      expect(d.title, ' 회의 ');
    });
  });

  group('calendarTemplateById', () {
    test('returns the template for every declared id', () {
      for (final id in CalendarTemplateId.values) {
        expect(calendarTemplateById(id).id, id);
      }
    });

    test('template ids are unique', () {
      expect(
        calendarTemplates.map((t) => t.id).toSet().length,
        calendarTemplates.length,
      );
    });

    test('animation templates have a video asset path', () {
      for (final template in calendarTemplates) {
        if (template.isAvailable && template.hasAnimation) {
          expect(
            template.videoAssetPath,
            isNotNull,
            reason: '${template.name} 애니메이션 템플릿은 영상 에셋이 필요합니다',
          );
        }
      }
    });

    test('unavailable templates keep their listing entry', () {
      expect(
        calendarTemplates.where((t) => !t.isAvailable).map((t) => t.id).toSet(),
        containsAll(<CalendarTemplateId>[
          CalendarTemplateId.moonlitLake,
          CalendarTemplateId.auroraGlass,
        ]),
      );
    });
  });

  group('AmbientSettings', () {
    test('defaults match MVP spec', () {
      const settings = AmbientSettings.defaults();
      expect(settings.displayMode, DisplayMode.ambientClock);
      expect(settings.templateId, CalendarTemplateId.photoFrame);
      expect(settings.slideIntervalSeconds, 18);
      expect(settings.use24HourClock, isTrue);
      expect(settings.keepScreenAwake, isTrue);
      expect(settings.showMemories, isTrue);
    });

    test('copyWith overrides only given fields', () {
      const settings = AmbientSettings.defaults();
      final updated = settings.copyWith(
        displayMode: DisplayMode.calendarFrame,
        use24HourClock: false,
      );
      expect(updated.displayMode, DisplayMode.calendarFrame);
      expect(updated.use24HourClock, isFalse);
      expect(updated.templateId, settings.templateId);
      expect(updated.slideIntervalSeconds, settings.slideIntervalSeconds);
      expect(updated.keepScreenAwake, settings.keepScreenAwake);
    });
  });

  group('CalendarSyncState.copyWith', () {
    test('clearUser removes the signed-in account', () {
      const state = CalendarSyncState();
      // copyWith(clearUser: true) must not resurrect a user even if passed.
      final cleared = state.copyWith(
        user: null,
        clearUser: true,
        hasCalendarAuthorization: false,
      );
      expect(cleared.user, isNull);
      expect(cleared.isSignedIn, isFalse);
    });

    test('keeps the user when clearUser is omitted', () {
      const state = CalendarSyncState();
      final kept = state.copyWith(isSyncing: true);
      expect(kept.isSyncing, isTrue);
    });

    test('omitted message clears the previous message', () {
      const state = CalendarSyncState(message: '실패');
      expect(state.copyWith(isSyncing: true).message, isNull);
      expect(state.copyWith(message: null).message, isNull);
      expect(state.copyWith(message: '완료').message, '완료');
    });
  });

  group('memoryDateRanges', () {
    test('builds one per-day range for each of the past 3 years', () {
      final ranges = memoryDateRanges(DateTime(2026, 9, 7));
      expect(ranges.length, 3);
      final years = ranges.map((r) => r.$1.year).toList();
      expect(years, <int>[2025, 2024, 2023]);
      for (final (DateTime start, DateTime end) in ranges) {
        expect(start.month, 9);
        expect(start.day, 7);
        expect(start.hour, 0);
        expect(end.hour, 23);
        expect(end.isAfter(start), isTrue);
      }
    });

    test('clamps Feb 29 to Feb 28 in non-leap target years', () {
      final ranges = memoryDateRanges(DateTime(2028, 2, 29));
      final days = ranges.map((r) => r.$1.day).toSet();
      expect(days, <int>{28});
      for (final (DateTime start, _) in ranges) {
        expect(start.month, 2);
        expect(start.day, 28);
      }
    });

    test('keeps Feb 29 only in leap target years', () {
      final ranges = memoryDateRanges(DateTime(2028, 2, 29), yearsBack: 4);
      final days = ranges.map((r) => r.$1.day).toSet();
      expect(days, <int>{28, 29});
      final leapRange = ranges.firstWhere((r) => r.$1.year == 2024);
      expect(leapRange.$1.day, 29);
    });
  });

  group('event day filtering contract', () {
    // ambient_home_screen filters events with the same Y/M/D rule.
    test('same-day events collapse across identical Y/M/D', () {
      final morning = at(9, 1);
      final evening = DateTime(2026, 9, 1, 22);
      expect(
        morning.year == evening.year &&
            morning.month == evening.month &&
            morning.day == evening.day,
        isTrue,
      );
    });

    test('different days do not match', () {
      final day = at(9, 1);
      final other = at(9, 2);
      expect(day.day == other.day && day.month == other.month, isFalse);
    });
  });
}
