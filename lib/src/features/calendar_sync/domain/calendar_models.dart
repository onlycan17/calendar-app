class CalendarEventSnapshot {
  const CalendarEventSnapshot({
    required this.id,
    required this.title,
    required this.startsAt,
    required this.endsAt,
    required this.calendarId,
    this.colorHex,
    this.isAllDay = false,
    this.isPending = false,
  });

  final String id;
  final String title;
  final DateTime startsAt;
  final DateTime endsAt;
  final String calendarId;
  final String? colorHex;
  final bool isAllDay;
  final bool isPending;
}

class CreateCalendarEventDraft {
  const CreateCalendarEventDraft({
    required this.title,
    required this.startsAt,
    required this.endsAt,
    required this.calendarId,
    this.note,
  });

  final String title;
  final DateTime startsAt;
  final DateTime endsAt;
  final String calendarId;
  final String? note;

  bool get isValid => title.trim().isNotEmpty && endsAt.isAfter(startsAt);
}
