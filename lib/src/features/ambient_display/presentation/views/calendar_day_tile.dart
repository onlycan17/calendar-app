import 'package:flutter/material.dart';

import '../widgets/interactive_spring_tap.dart';

class CalendarDayTile extends StatelessWidget {
  const CalendarDayTile({
    super.key,
    required this.day,
    required this.isCurrentMonth,
    required this.isToday,
    required this.isSelected,
    required this.eventCount,
    required this.onTap,
    this.holidayName,
    this.lunarDay,
  });

  final DateTime day;
  final bool isCurrentMonth;
  final bool isToday;
  final bool isSelected;
  final int eventCount;
  final VoidCallback onTap;

  /// Korean public holiday name shown in red under the date; null on
  /// ordinary days and on leading/trailing tiles of other months.
  final String? holidayName;

  /// Lunar day-of-month (1-30) shown small next to the solar date.
  final int? lunarDay;

  @override
  Widget build(BuildContext context) {
    final Color dayColor = _resolveDayColor();

    return InteractiveSpringTap(
      onTap: onTap,
      scaleFactor: 0.93,
      tooltip: '${day.month}월 ${day.day}일 (일정 $eventCount개)',
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 5),
        decoration: BoxDecoration(
          color: _resolveBackgroundColor(),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _resolveBorderColor(),
            width: isToday || isSelected ? 1.8 : 1.0,
          ),
          boxShadow: _resolveBoxShadow(),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                final bool showLunar =
                    isCurrentMonth &&
                    lunarDay != null &&
                    constraints.maxWidth >= 30;
                return Row(
                  children: <Widget>[
                    Text(
                      '${day.day}',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: isToday || isSelected
                            ? FontWeight.w900
                            : FontWeight.w700,
                        color: dayColor,
                      ),
                    ),
                    if (showLunar) ...<Widget>[
                      const SizedBox(width: 3),
                      Flexible(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '$lunarDay',
                            style: TextStyle(
                              fontSize: 8,
                              fontWeight: FontWeight.w500,
                              color: Colors.white.withValues(
                                alpha: isToday ? 0.55 : 0.35,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                    const Spacer(),
                    if (isToday)
                      Container(
                        width: 5,
                        height: 5,
                        decoration: const BoxDecoration(
                          color: Color(0xFF8FE3CF),
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                );
              },
            ),
            const Spacer(),
            if (isCurrentMonth && holidayName != null)
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  holidayName!,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 8,
                    height: 1.0,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFFFF9E9E).withValues(alpha: 0.9),
                  ),
                ),
              ),
            if (eventCount > 0) _buildEventDots(),
          ],
        ),
      ),
    );
  }

  Widget _buildEventDots() {
    final int displayCount = eventCount.clamp(1, 3);
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: List<Widget>.generate(displayCount, (int index) {
        return Container(
          margin: const EdgeInsets.only(left: 2),
          width: 4,
          height: 4,
          decoration: BoxDecoration(
            color: const Color(0xFF8FE3CF),
            borderRadius: BorderRadius.circular(2),
            boxShadow: const <BoxShadow>[
              BoxShadow(color: Color(0xFF8FE3CF), blurRadius: 4),
            ],
          ),
        );
      }),
    );
  }

  Color _resolveDayColor() {
    if (!isCurrentMonth) {
      return Colors.white.withValues(alpha: 0.28);
    }
    if (isToday) {
      return const Color(0xFF8FE3CF);
    }
    if (day.weekday == DateTime.sunday || holidayName != null) {
      return const Color(0xFFFF9E9E);
    }
    if (day.weekday == DateTime.saturday) {
      return const Color(0xFF9ECBFF);
    }
    return Colors.white;
  }

  Color _resolveBackgroundColor() {
    if (isSelected) {
      return const Color(0xFF8FE3CF).withValues(alpha: 0.25);
    }
    if (isToday) {
      return const Color(0xFF8FE3CF).withValues(alpha: 0.14);
    }
    if (isCurrentMonth) {
      return Colors.white.withValues(alpha: 0.05);
    }
    return Colors.white.withValues(alpha: 0.02);
  }

  Color _resolveBorderColor() {
    if (isSelected) {
      return const Color(0xFF8FE3CF);
    }
    if (isToday) {
      return const Color(0xFF8FE3CF).withValues(alpha: 0.75);
    }
    return Colors.white.withValues(alpha: isCurrentMonth ? 0.12 : 0.05);
  }

  List<BoxShadow>? _resolveBoxShadow() {
    if (isSelected) {
      return <BoxShadow>[
        BoxShadow(
          color: const Color(0xFF8FE3CF).withValues(alpha: 0.35),
          blurRadius: 10,
          spreadRadius: 1,
        ),
      ];
    }
    if (isToday) {
      return <BoxShadow>[
        BoxShadow(
          color: const Color(0xFF8FE3CF).withValues(alpha: 0.2),
          blurRadius: 8,
        ),
      ];
    }
    return null;
  }
}
