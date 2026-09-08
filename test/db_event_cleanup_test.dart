import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:living_calendar/src/data/app_database.dart';
import 'package:living_calendar/src/features/calendar_sync/domain/calendar_models.dart';

CreateCalendarEventDraft draft({
  String title = '회의',
  DateTime? startsAt,
  DateTime? endsAt,
}) => CreateCalendarEventDraft(
  title: title,
  startsAt: startsAt ?? DateTime(2026, 9, 7, 10),
  endsAt: endsAt ?? DateTime(2026, 9, 7, 11),
  calendarId: 'primary',
);

void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  group('deleteEventCacheEntry', () {
    test('removes only the targeted pending row', () async {
      await database.cachePendingDraft(draft(title: '첫번째'));
      await Future<void>.delayed(const Duration(milliseconds: 2));
      await database.cachePendingDraft(draft(title: '두번째'));

      final List<CalendarEventSnapshot> before = await database
          .watchEvents(DateTime(2026), DateTime(2027))
          .first;
      expect(before.where((e) => e.isPending).length, 2);

      await database.deleteEventCacheEntry(before.first.id);

      final List<CalendarEventSnapshot> after = await database
          .watchEvents(DateTime(2026), DateTime(2027))
          .first;
      expect(after.where((e) => e.isPending).length, 1);
      expect(after.firstWhere((e) => e.isPending).title, '두번째');
    });
  });

  group('deleteFailedDrafts', () {
    test('removes matching failure records only', () async {
      final CreateCalendarEventDraft target = draft(title: '발표');
      await database.rememberFailedDraft(target, Exception('offline'));
      await database.rememberFailedDraft(draft(title: '다른 일정'), Exception('x'));
      await database.rememberFailedDraft(
        draft(title: '발표', startsAt: DateTime(2026, 10, 1, 9)),
        Exception('y'),
      );

      await database.deleteFailedDrafts(target);

      final List<FailedEventDraftEntriesCompanion> remaining = await database
          .select(database.failedEventDraftEntries)
          .get()
          .then(
            (rows) => rows
                .map(
                  (row) => FailedEventDraftEntriesCompanion.insert(
                    title: row.title,
                    startsAt: row.startsAt,
                    endsAt: row.endsAt,
                    calendarId: row.calendarId,
                    failureReason: row.failureReason,
                    createdAt: row.createdAt,
                  ),
                )
                .toList(),
          );
      expect(remaining.length, 2);
      expect(
        remaining.every(
          (row) =>
              row.title.value != '발표' ||
              row.startsAt.value == DateTime(2026, 10, 1, 9),
        ),
        isTrue,
      );
    });
  });
}
