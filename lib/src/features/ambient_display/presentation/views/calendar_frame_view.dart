import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:living_calendar/src/features/calendar_sync/domain/calendar_models.dart';
import 'package:living_calendar/src/features/korean_calendar/application/holiday_repository.dart';
import 'package:living_calendar/src/features/korean_calendar/application/lunar_converter.dart';
import '../date_labels.dart';
import '../widgets/glass_panel.dart';
import '../widgets/interactive_spring_tap.dart';
import 'calendar_day_tile.dart';

class AmbientCalendarFrameView extends ConsumerStatefulWidget {
  const AmbientCalendarFrameView({
    super.key,
    required this.displayedMonth,
    required this.today,
    required this.selectedDay,
    required this.events,
    required this.isWide,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onToday,
    required this.onDateSelected,
  });

  final DateTime displayedMonth;
  final DateTime today;
  final DateTime? selectedDay;
  final List<CalendarEventSnapshot> events;
  final bool isWide;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final VoidCallback onToday;
  final ValueChanged<DateTime> onDateSelected;

  @override
  ConsumerState<AmbientCalendarFrameView> createState() =>
      _AmbientCalendarFrameViewState();
}

class _AmbientCalendarFrameViewState
    extends ConsumerState<AmbientCalendarFrameView> {
  static const List<String> _weekdays = <String>[
    '일',
    '월',
    '화',
    '수',
    '목',
    '금',
    '토',
  ];

  late Key _activeMonthKey = ValueKey<String>(_monthKey(widget.displayedMonth));

  /// solar day-of-month -> lunar day-of-month for the displayed month.
  /// Recomputed only when the displayed month changes.
  late Map<int, int> _lunarDaysBySolarDay = _computeLunarDays(
    widget.displayedMonth,
  );

  // -1: previous month, +1: next month, 0: fade only (e.g. "today" jump).
  int _slideDirection = 0;

  static String _monthKey(DateTime month) => '${month.year}-${month.month}';

  @override
  void didUpdateWidget(covariant AmbientCalendarFrameView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.displayedMonth != oldWidget.displayedMonth) {
      setState(() {
        _activeMonthKey = ValueKey<String>(_monthKey(widget.displayedMonth));
        _lunarDaysBySolarDay = _computeLunarDays(widget.displayedMonth);
      });
    }
  }

  static Map<int, int> _computeLunarDays(DateTime month) {
    final Map<int, int> lunarDays = <int, int>{};
    final int daysInMonth = DateTime(month.year, month.month + 1, 0).day;
    for (int day = 1; day <= daysInMonth; day += 1) {
      final LunarDate? lunar = solarToLunar(
        DateTime(month.year, month.month, day),
      );
      if (lunar != null) {
        lunarDays[day] = lunar.day;
      }
    }
    return lunarDays;
  }

  void _goPrevious() {
    setState(() => _slideDirection = -1);
    widget.onPreviousMonth();
  }

  void _goNext() {
    setState(() => _slideDirection = 1);
    widget.onNextMonth();
  }

  void _goToday() {
    setState(() => _slideDirection = 0);
    widget.onToday();
  }

  @override
  Widget build(BuildContext context) {
    final List<DateTime> days = _generateGridDays(widget.displayedMonth);
    final Map<String, List<String>> holidays =
        ref.watch(koreanHolidaysProvider).valueOrNull ??
        const <String, List<String>>{};
    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Align(
      alignment: widget.isWide ? Alignment.centerRight : Alignment.center,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: widget.isWide ? 760 : 540),
        child: GlassPanel(
          padding: const EdgeInsets.all(18),
          borderRadius: 22,
          child: Column(
            children: <Widget>[
              _buildHeader(context),
              const SizedBox(height: 14),
              _buildWeekdayHeader(),
              const SizedBox(height: 8),
              Expanded(
                child: AnimatedSwitcher(
                  duration: Duration(milliseconds: reduceMotion ? 120 : 240),
                  reverseDuration: Duration(
                    milliseconds: reduceMotion ? 100 : 160,
                  ),
                  transitionBuilder:
                      (Widget child, Animation<double> animation) {
                        final CurvedAnimation curved = CurvedAnimation(
                          parent: animation,
                          curve: const Cubic(0.23, 1, 0.32, 1),
                        );
                        Widget result = FadeTransition(
                          opacity: curved,
                          child: child,
                        );
                        if (!reduceMotion && _slideDirection != 0) {
                          // The incoming month enters from the direction of the
                          // tap while the outgoing one leaves the opposite way.
                          final bool isNew = child.key == _activeMonthKey;
                          final double sign = _slideDirection > 0 ? 1 : -1;
                          final double beginX = (isNew ? sign : -sign) * 0.06;
                          result = SlideTransition(
                            position: Tween<Offset>(
                              begin: Offset(beginX, 0),
                              end: Offset.zero,
                            ).animate(curved),
                            child: result,
                          );
                        }
                        return result;
                      },
                  child: KeyedSubtree(
                    key: _activeMonthKey,
                    child: GridView.builder(
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: days.length,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 7,
                            mainAxisSpacing: 6,
                            crossAxisSpacing: 6,
                          ),
                      itemBuilder: (BuildContext context, int index) {
                        final DateTime day = days[index];
                        final List<CalendarEventSnapshot> dayEvents = _eventsOn(
                          widget.events,
                          day,
                        );
                        final bool isSameMonth =
                            day.month == widget.displayedMonth.month;
                        final bool isCurrentDay = _isSameDay(day, widget.today);
                        final bool isTileSelected =
                            widget.selectedDay != null &&
                            _isSameDay(day, widget.selectedDay!);

                        return CalendarDayTile(
                          day: day,
                          isCurrentMonth: isSameMonth,
                          isToday: isCurrentDay,
                          isSelected: isTileSelected,
                          eventCount: dayEvents.length,
                          holidayName: isSameMonth
                              ? holidayNameFor(holidays, day)
                              : null,
                          lunarDay: _lunarDaysBySolarDay[day.day],
                          onTap: () => widget.onDateSelected(day),
                        );
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final String monthLabel = koreanMonthYear(widget.displayedMonth);
    final int monthEventsCount = widget.events.where((CalendarEventSnapshot e) {
      return e.startsAt.year == widget.displayedMonth.year &&
          e.startsAt.month == widget.displayedMonth.month;
    }).length;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        // The event-count chip is the first thing to go on narrow phones so
        // the month label and navigation never overflow side by side.
        final bool showCountChip = constraints.maxWidth >= 460;

        return Row(
          children: <Widget>[
            Flexible(
              child: Text(
                monthLabel,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
            ),
            if (showCountChip) ...<Widget>[
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '일정 $monthEventsCount개',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.white.withValues(alpha: 0.72),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
            const Spacer(),
            _buildNavigationControls(),
          ],
        );
      },
    );
  }

  Widget _buildNavigationControls() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        InteractiveSpringTap(
          onTap: _goPrevious,
          tooltip: '이전 달',
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.chevron_left,
                size: 20,
                color: Colors.white,
              ),
            ),
          ),
        ),
        InteractiveSpringTap(
          onTap: _goToday,
          tooltip: '이번 달(오늘)로 이동',
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Container(
              height: 32,
              padding: const EdgeInsets.symmetric(horizontal: 10),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: const Color(0xFF8FE3CF).withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: const Color(0xFF8FE3CF).withValues(alpha: 0.35),
                ),
              ),
              child: const Text(
                '오늘',
                style: TextStyle(
                  color: Color(0xFF8FE3CF),
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        ),
        InteractiveSpringTap(
          onTap: _goNext,
          tooltip: '다음 달',
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.06),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.chevron_right,
                size: 20,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWeekdayHeader() {
    return Row(
      children: List<Widget>.generate(_weekdays.length, (int index) {
        Color textColor = Colors.white70;
        if (index == 0) textColor = const Color(0xFFFF9E9E);
        if (index == 6) textColor = const Color(0xFF9ECBFF);

        return Expanded(
          child: Center(
            child: Text(
              _weekdays[index],
              style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.w800,
                fontSize: 12,
              ),
            ),
          ),
        );
      }, growable: false),
    );
  }

  List<DateTime> _generateGridDays(DateTime month) {
    final DateTime monthStart = DateTime(month.year, month.month, 1);
    final int leadingDays = monthStart.weekday % 7;
    final DateTime gridStart = monthStart.subtract(Duration(days: leadingDays));
    return List<DateTime>.generate(
      42,
      (int index) =>
          DateTime(gridStart.year, gridStart.month, gridStart.day + index),
    );
  }

  List<CalendarEventSnapshot> _eventsOn(
    List<CalendarEventSnapshot> list,
    DateTime day,
  ) {
    return list
        .where((CalendarEventSnapshot e) => _isSameDay(e.startsAt, day))
        .toList();
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }
}
