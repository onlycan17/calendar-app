import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:living_calendar/src/features/ambient_display/domain/ambient_settings.dart';
import 'package:living_calendar/src/features/calendar_sync/domain/calendar_models.dart';
import '../date_labels.dart';
import '../widgets/glass_panel.dart';
import '../widgets/interactive_spring_tap.dart';

class AmbientClockView extends StatelessWidget {
  const AmbientClockView({
    super.key,
    required this.now,
    required this.settings,
    required this.events,
    required this.isWide,
    required this.onToggleClockFormat,
    required this.onAddEvent,
  });

  final DateTime now;
  final AmbientSettings settings;
  final List<CalendarEventSnapshot> events;
  final bool isWide;
  final VoidCallback onToggleClockFormat;
  final VoidCallback onAddEvent;

  @override
  Widget build(BuildContext context) {
    final Widget clock = _buildClock(context);
    final Widget schedule = _buildScheduleCard(context);

    if (!isWide) {
      return Column(
        children: <Widget>[
          // FittedBox keeps the clock readable-but-shrunk on very short
          // screens (e.g. landscape phones) instead of overflowing.
          Expanded(
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.center,
                child: clock,
              ),
            ),
          ),
          schedule,
        ],
      );
    }

    return Row(
      children: <Widget>[
        Expanded(flex: 3, child: clock),
        const SizedBox(width: 24),
        Expanded(
          flex: 2,
          child: Align(alignment: Alignment.center, child: schedule),
        ),
      ],
    );
  }

  Widget _buildClock(BuildContext context) {
    final DateFormat timeFormat = DateFormat(
      settings.use24HourClock ? 'HH:mm' : 'h:mm',
    );
    final String timeStr = timeFormat.format(now);
    final String amPmStr = settings.use24HourClock ? '24H' : koreanAmPm(now);
    final String dateStr = koreanFullDate(now);

    return Column(
      crossAxisAlignment: isWide
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        InteractiveSpringTap(
          onTap: onToggleClockFormat,
          tooltip: '시간 표기 전환 (12H / 24H)',
          child: FittedBox(
            fit: BoxFit.scaleDown,
            alignment: isWide ? Alignment.centerLeft : Alignment.center,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: <Widget>[
                Text(
                  timeStr,
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                    fontSize: isWide ? 96 : 72,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -2,
                    color: Colors.white,
                    shadows: const <Shadow>[
                      Shadow(
                        color: Colors.black54,
                        blurRadius: 36,
                        offset: Offset(0, 8),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF8FE3CF).withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: const Color(0xFF8FE3CF).withValues(alpha: 0.4),
                    ),
                  ),
                  child: Text(
                    amPmStr,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF8FE3CF),
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          dateStr,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: Colors.white.withValues(alpha: 0.9),
            fontWeight: FontWeight.w600,
            shadows: const <Shadow>[
              Shadow(color: Colors.black45, blurRadius: 18),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildScheduleCard(BuildContext context) {
    return GlassPanel(
      padding: const EdgeInsets.all(16),
      borderRadius: 20,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(
                Icons.event_note_outlined,
                size: 18,
                color: Color(0xFF8FE3CF),
              ),
              const SizedBox(width: 8),
              Text(
                '오늘의 일정',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
              ),
              const Spacer(),
              InteractiveSpringTap(
                onTap: onAddEvent,
                tooltip: '일정 추가',
                child: Padding(
                  // Small visual chip inside a ~44px tall hit area.
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 12,
                  ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(Icons.add, size: 14, color: Color(0xFF8FE3CF)),
                        SizedBox(width: 2),
                        Text(
                          '추가',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF8FE3CF),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (events.isEmpty)
            _buildEmptyState()
          else
            ...events
                .take(4)
                .map((CalendarEventSnapshot event) => _buildEventItem(event)),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: <Widget>[
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.nature_people_outlined,
              size: 20,
              color: Color(0xFF8FE3CF),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text(
                  '평온하고 비어 있는 하루 ✨',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
                ),
                Text(
                  '느긋하게 쉬어가거나 새 일정을 기록해 보세요.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.65),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEventItem(CalendarEventSnapshot event) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.05),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.white.withValues(alpha: 0.06)),
        ),
        child: Row(
          children: <Widget>[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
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
                  fontSize: 11,
                  color: Color(0xFF8FE3CF),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                event.title,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
