import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:living_calendar/src/features/ambient_display/presentation/sheets/day_events_sheet.dart';
import 'package:living_calendar/src/features/calendar_sync/domain/calendar_models.dart';

CalendarEventSnapshot event({
  String id = 'google-1',
  String title = '회의',
  bool isPending = false,
}) => CalendarEventSnapshot(
  id: id,
  title: title,
  startsAt: DateTime(2026, 9, 7, 10),
  endsAt: DateTime(2026, 9, 7, 11),
  calendarId: 'primary',
  isPending: isPending,
);

void main() {
  Future<void> pumpSheet(
    WidgetTester tester,
    List<CalendarEventSnapshot> events, {
    ValueChanged<CalendarEventSnapshot>? onEdit,
    ValueChanged<CalendarEventSnapshot>? onDelete,
    ValueChanged<CalendarEventSnapshot>? onRetry,
  }) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: DayEventsSheet(
            day: DateTime(2026, 9, 7),
            events: events,
            onAddEventForDay: (_) {},
            onEditEvent: onEdit,
            onDeleteEvent: onDelete,
            onRetryPendingEvent: onRetry,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('synced event rows show edit and delete actions', (tester) async {
    await pumpSheet(tester, <CalendarEventSnapshot>[event()]);

    expect(find.byTooltip('일정 수정'), findsOneWidget);
    expect(find.byTooltip('일정 삭제'), findsOneWidget);
    expect(find.byTooltip('임시 일정 재전송'), findsNothing);
  });

  testWidgets('pending event rows show retry and delete actions', (
    tester,
  ) async {
    await pumpSheet(tester, <CalendarEventSnapshot>[
      event(id: 'pending-1', isPending: true),
    ]);

    expect(find.byTooltip('임시 일정 재전송'), findsOneWidget);
    expect(find.byTooltip('임시 일정 삭제'), findsOneWidget);
    expect(find.byTooltip('일정 수정'), findsNothing);
    expect(find.text('대기'), findsOneWidget);
  });

  testWidgets('tapping delete invokes the callback with the event', (
    tester,
  ) async {
    CalendarEventSnapshot? deleted;
    await pumpSheet(tester, <CalendarEventSnapshot>[
      event(title: '삭제 대상'),
    ], onDelete: (CalendarEventSnapshot e) => deleted = e);

    await tester.tap(find.byTooltip('일정 삭제'));
    await tester.pumpAndSettle();

    expect(deleted?.title, '삭제 대상');
  });

  testWidgets('tapping retry invokes the retry callback for pending events', (
    tester,
  ) async {
    CalendarEventSnapshot? retried;
    await pumpSheet(tester, <CalendarEventSnapshot>[
      event(id: 'pending-1', isPending: true),
    ], onRetry: (CalendarEventSnapshot e) => retried = e);

    await tester.tap(find.byTooltip('임시 일정 재전송'));
    await tester.pumpAndSettle();

    expect(retried?.id, 'pending-1');
  });
}
