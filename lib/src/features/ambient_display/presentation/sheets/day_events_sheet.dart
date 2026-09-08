import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:living_calendar/src/features/calendar_sync/domain/calendar_models.dart';
import '../date_labels.dart';
import '../widgets/interactive_spring_tap.dart';

class DayEventsSheet extends StatelessWidget {
  const DayEventsSheet({
    super.key,
    required this.day,
    required this.events,
    required this.onAddEventForDay,
    this.holidayName,
    this.onEditEvent,
    this.onDeleteEvent,
    this.onRetryPendingEvent,
  });

  final DateTime day;
  final List<CalendarEventSnapshot> events;
  final ValueChanged<DateTime> onAddEventForDay;

  /// Korean public holiday name for [day]; null on ordinary days.
  final String? holidayName;
  final ValueChanged<CalendarEventSnapshot>? onEditEvent;
  final ValueChanged<CalendarEventSnapshot>? onDeleteEvent;
  final ValueChanged<CalendarEventSnapshot>? onRetryPendingEvent;

  @override
  Widget build(BuildContext context) {
    final String formattedDate = koreanMonthDay(day);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _buildGrabHandle(),
            const SizedBox(height: 14),
            Row(
              children: <Widget>[
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      formattedDate,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 4),
                    if (holidayName != null) ...<Widget>[
                      Text(
                        holidayName!,
                        style: const TextStyle(
                          color: Color(0xFFFF9E9E),
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                    ],
                    Text(
                      '등록된 일정 ${events.length}개',
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.65),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                InteractiveSpringTap(
                  onTap: () {
                    Navigator.of(context).pop();
                    onAddEventForDay(day);
                  },
                  tooltip: '일정 추가',
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF8FE3CF),
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: <BoxShadow>[
                        BoxShadow(
                          color: const Color(
                            0xFF8FE3CF,
                          ).withValues(alpha: 0.35),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(Icons.add, size: 16, color: Color(0xFF0C1414)),
                        SizedBox(width: 4),
                        Text(
                          '일정 추가',
                          style: TextStyle(
                            color: Color(0xFF0C1414),
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            if (events.isEmpty)
              _buildEmptyDayState(context)
            else
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(context).height * 0.45,
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: events.length,
                  separatorBuilder: (BuildContext _, int __) =>
                      const SizedBox(height: 8),
                  itemBuilder: (BuildContext context, int index) {
                    final CalendarEventSnapshot event = events[index];
                    return _buildEventTile(context, event);
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildGrabHandle() {
    return Center(
      child: Container(
        width: 36,
        height: 4,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.25),
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }

  Widget _buildEmptyDayState(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
      ),
      child: Column(
        children: <Widget>[
          const Icon(Icons.nature_outlined, size: 36, color: Color(0xFF8FE3CF)),
          const SizedBox(height: 10),
          const Text(
            '이 날은 아직 등록된 일정이 없습니다.',
            style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
          ),
          const SizedBox(height: 4),
          Text(
            '소중한 순간이나 계획을 기록해 보세요.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.6),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEventTile(BuildContext context, CalendarEventSnapshot event) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        children: <Widget>[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF8FE3CF).withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              event.isPending
                  ? '대기'
                  : DateFormat('HH:mm').format(event.startsAt),
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 12,
                color: Color(0xFF8FE3CF),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              event.title,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
          ),
          ..._buildRowActions(context, event),
        ],
      ),
    );
  }

  List<Widget> _buildRowActions(
    BuildContext context,
    CalendarEventSnapshot event,
  ) {
    if (event.isPending) {
      return <Widget>[
        _buildRowIcon(
          icon: Icons.refresh,
          tooltip: '임시 일정 재전송',
          onTap: onRetryPendingEvent == null
              ? null
              : () => onRetryPendingEvent!(event),
        ),
        _buildRowIcon(
          icon: Icons.delete_outline,
          tooltip: '임시 일정 삭제',
          onTap: onDeleteEvent == null ? null : () => onDeleteEvent!(event),
        ),
      ];
    }
    return <Widget>[
      _buildRowIcon(
        icon: Icons.edit_outlined,
        tooltip: '일정 수정',
        onTap: onEditEvent == null ? null : () => onEditEvent!(event),
      ),
      _buildRowIcon(
        icon: Icons.delete_outline,
        tooltip: '일정 삭제',
        onTap: onDeleteEvent == null ? null : () => onDeleteEvent!(event),
      ),
    ];
  }

  Widget _buildRowIcon({
    required IconData icon,
    required String tooltip,
    required VoidCallback? onTap,
  }) {
    return InteractiveSpringTap(
      onTap: onTap,
      tooltip: tooltip,
      child: Padding(
        padding: const EdgeInsets.all(6),
        child: Icon(icon, size: 18, color: Colors.white.withValues(alpha: 0.6)),
      ),
    );
  }
}
