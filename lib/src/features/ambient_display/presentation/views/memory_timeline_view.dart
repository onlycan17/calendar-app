import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:living_calendar/src/features/calendar_sync/domain/calendar_models.dart';
import '../date_labels.dart';
import '../widgets/glass_panel.dart';
import '../widgets/interactive_spring_tap.dart';

class AmbientMemoryTimelineView extends StatelessWidget {
  const AmbientMemoryTimelineView({
    super.key,
    required this.now,
    required this.events,
    required this.isWide,
    required this.onAddEventAtHour,
  });

  final DateTime now;
  final List<CalendarEventSnapshot> events;
  final bool isWide;
  final ValueChanged<int> onAddEventAtHour;

  @override
  Widget build(BuildContext context) {
    final List<_TimelineSlotInfo> slots = <_TimelineSlotInfo>[
      const _TimelineSlotInfo(
        label: '아침',
        subtitle: '느리게 깨어나는 시간',
        icon: Icons.wb_twilight,
        accentColor: Color(0xFFFFB36B),
        targetHour: 9,
      ),
      const _TimelineSlotInfo(
        label: '낮',
        subtitle: '가장 또렷하고 활기찬 시간',
        icon: Icons.wb_sunny_outlined,
        accentColor: Color(0xFF8FE3CF),
        targetHour: 13,
      ),
      const _TimelineSlotInfo(
        label: '저녁',
        subtitle: '오늘을 정리하는 노을빛 흐름',
        icon: Icons.nights_stay_outlined,
        accentColor: Color(0xFFFFA07A),
        targetHour: 18,
      ),
      const _TimelineSlotInfo(
        label: '밤',
        subtitle: '내일을 꿈꾸는 고요한 장면',
        icon: Icons.bedtime_outlined,
        accentColor: Color(0xFFB39DDB),
        targetHour: 22,
      ),
    ];

    return Align(
      alignment: isWide ? Alignment.centerLeft : Alignment.center,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: GlassPanel(
          padding: const EdgeInsets.all(18),
          borderRadius: 22,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _buildTitle(context),
              const SizedBox(height: 18),
              Expanded(
                child: ListView.separated(
                  itemCount: slots.length,
                  separatorBuilder: (BuildContext _, int __) =>
                      const SizedBox(height: 10),
                  itemBuilder: (BuildContext context, int index) {
                    final _TimelineSlotInfo slot = slots[index];
                    final bool isActive = _slotIsActive(index, now.hour);
                    final CalendarEventSnapshot? event = index < events.length
                        ? events[index]
                        : null;

                    return _buildSlotRow(context, slot, event, isActive);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTitle(BuildContext context) {
    return Row(
      children: <Widget>[
        const Icon(Icons.stream, size: 20, color: Color(0xFF8FE3CF)),
        const SizedBox(width: 8),
        Text(
          '오늘의 흐름',
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
        ),
        const Spacer(),
        Flexible(
          child: Text(
            koreanMonthDay(now),
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.72),
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSlotRow(
    BuildContext context,
    _TimelineSlotInfo slot,
    CalendarEventSnapshot? event,
    bool isActive,
  ) {
    return InteractiveSpringTap(
      onTap: () => onAddEventAtHour(slot.targetHour),
      tooltip: '${slot.label} 일정 추가',
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isActive
              ? slot.accentColor.withValues(alpha: 0.15)
              : Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isActive
                ? slot.accentColor.withValues(alpha: 0.7)
                : Colors.white.withValues(alpha: 0.08),
            width: isActive ? 1.6 : 1.0,
          ),
          boxShadow: isActive
              ? <BoxShadow>[
                  BoxShadow(
                    color: slot.accentColor.withValues(alpha: 0.25),
                    blurRadius: 12,
                  ),
                ]
              : null,
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: slot.accentColor.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(slot.icon, color: slot.accentColor, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Text(
                        slot.label,
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                          color: isActive ? slot.accentColor : Colors.white,
                        ),
                      ),
                      if (isActive) ...<Widget>[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 5,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: slot.accentColor.withValues(alpha: 0.25),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            'LIVE',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w900,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    event == null
                        ? slot.subtitle
                        : '${DateFormat('HH:mm').format(event.startsAt)}  ${event.title}',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withValues(
                        alpha: event == null ? 0.6 : 0.9,
                      ),
                      fontSize: 12,
                      fontWeight: event == null
                          ? FontWeight.w400
                          : FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.add_circle_outline,
              size: 18,
              color: Colors.white.withValues(alpha: 0.35),
            ),
          ],
        ),
      ),
    );
  }

  bool _slotIsActive(int index, int hour) {
    return switch (index) {
      0 => hour < 11,
      1 => hour >= 11 && hour < 17,
      2 => hour >= 17 && hour < 21,
      _ => hour >= 21,
    };
  }
}

class _TimelineSlotInfo {
  const _TimelineSlotInfo({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
    required this.targetHour,
  });

  final String label;
  final String subtitle;
  final IconData icon;
  final Color accentColor;
  final int targetHour;
}
