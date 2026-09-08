import 'display_mode.dart';
import '../../templates/domain/calendar_template.dart';

class AmbientSettings {
  const AmbientSettings({
    required this.displayMode,
    required this.templateId,
    required this.slideIntervalSeconds,
    required this.use24HourClock,
    required this.keepScreenAwake,
    this.showMemories = true,
  });

  const AmbientSettings.defaults()
    : displayMode = DisplayMode.ambientClock,
      templateId = CalendarTemplateId.photoFrame,
      slideIntervalSeconds = 18,
      use24HourClock = true,
      keepScreenAwake = true,
      showMemories = true;

  final DisplayMode displayMode;
  final CalendarTemplateId templateId;
  final int slideIntervalSeconds;
  final bool use24HourClock;
  final bool keepScreenAwake;
  final bool showMemories;

  AmbientSettings copyWith({
    DisplayMode? displayMode,
    CalendarTemplateId? templateId,
    int? slideIntervalSeconds,
    bool? use24HourClock,
    bool? keepScreenAwake,
    bool? showMemories,
  }) {
    return AmbientSettings(
      displayMode: displayMode ?? this.displayMode,
      templateId: templateId ?? this.templateId,
      slideIntervalSeconds: slideIntervalSeconds ?? this.slideIntervalSeconds,
      use24HourClock: use24HourClock ?? this.use24HourClock,
      keepScreenAwake: keepScreenAwake ?? this.keepScreenAwake,
      showMemories: showMemories ?? this.showMemories,
    );
  }
}
