import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import 'package:living_calendar/src/features/ambient_display/domain/ambient_settings.dart';
import 'package:living_calendar/src/features/ambient_display/domain/display_mode.dart';
import 'package:living_calendar/src/features/calendar_sync/application/calendar_sync_controller.dart';
import 'package:living_calendar/src/features/calendar_sync/domain/calendar_models.dart';
import 'package:living_calendar/src/features/korean_calendar/application/holiday_repository.dart';
import 'package:living_calendar/src/features/media_library/application/media_library_controller.dart';
import 'package:living_calendar/src/features/settings/application/settings_controller.dart';

import 'backdrops/photo_backdrop.dart';
import 'sheets/create_event_sheet.dart';
import 'sheets/day_events_sheet.dart';
import 'sheets/photo_source_sheet.dart';
import 'sheets/settings_sheet.dart';
import 'sheets/template_store_sheet.dart';
import 'views/ambient_clock_view.dart';
import 'views/calendar_frame_view.dart';
import 'views/memory_timeline_view.dart';
import 'widgets/status_strip.dart';
import 'widgets/top_bar.dart';

class AmbientHomeScreen extends ConsumerStatefulWidget {
  const AmbientHomeScreen({super.key});

  @override
  ConsumerState<AmbientHomeScreen> createState() => _AmbientHomeScreenState();
}

class _AmbientHomeScreenState extends ConsumerState<AmbientHomeScreen> {
  Timer? _clockTimer;
  Timer? _slideTimer;
  DateTime _now = DateTime.now();
  late DateTime _displayedMonth;
  DateTime? _selectedDay;
  int _slideIndex = 0;
  int _lastSlideInterval = 0;
  bool? _appliedWakelock;

  @override
  void initState() {
    super.initState();
    _displayedMonth = DateTime(_now.year, _now.month);
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() => _now = DateTime.now());
      }
    });
  }

  @override
  void dispose() {
    _clockTimer?.cancel();
    _slideTimer?.cancel();
    unawaited(_setWakelock(enabled: false));
    super.dispose();
  }

  Future<void> _setWakelock({required bool enabled}) async {
    try {
      if (enabled) {
        await WakelockPlus.enable();
      } else {
        await WakelockPlus.disable();
      }
    } catch (_) {
      // Ignored for environments where wakelock is unsupported
    }
  }

  void _configureSlideTimer(int seconds, List<AssetEntity> assets) {
    if (assets.isEmpty) {
      _slideTimer?.cancel();
      _slideTimer = null;
      _lastSlideInterval = 0;
      return;
    }
    if (_slideTimer != null && _lastSlideInterval == seconds) {
      return;
    }
    _lastSlideInterval = seconds;
    _slideTimer?.cancel();
    _slideTimer = Timer.periodic(Duration(seconds: seconds), (_) {
      if (mounted) {
        setState(() => _slideIndex += 1);
      }
    });
  }

  List<AssetEntity> _mergeBackdropAssets(
    List<AssetEntity> memories,
    List<AssetEntity> appliedAssets,
  ) {
    if (memories.isEmpty) {
      return appliedAssets;
    }
    final Set<String> memoryIds = memories.map((e) => e.id).toSet();
    return <AssetEntity>[
      ...memories,
      ...appliedAssets.where(
        (AssetEntity asset) => !memoryIds.contains(asset.id),
      ),
    ];
  }

  void _handlePreviousBackground(List<AssetEntity> assets) {
    if (assets.isEmpty) return;
    setState(() {
      _slideIndex = (_slideIndex - 1 + assets.length) % assets.length;
    });
  }

  void _handleNextBackground(List<AssetEntity> assets) {
    if (assets.isEmpty) return;
    setState(() {
      _slideIndex = (_slideIndex + 1) % assets.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    final AmbientSettings settings =
        ref.watch(ambientSettingsProvider).valueOrNull ??
        const AmbientSettings.defaults();
    final MediaLibraryState mediaState = ref.watch(
      mediaLibraryControllerProvider,
    );
    final List<CalendarEventSnapshot> events =
        ref.watch(calendarEventsProvider).valueOrNull ??
        const <CalendarEventSnapshot>[];
    final Map<String, List<String>> holidays =
        ref.watch(koreanHolidaysProvider).valueOrNull ??
        const <String, List<String>>{};
    final CalendarSyncState syncState = ref.watch(
      calendarSyncControllerProvider,
    );
    final List<AssetEntity> appliedAssets = mediaState.appliedAssets;
    final String memoryDateKey =
        '${_now.year.toString().padLeft(4, '0')}-'
        '${_now.month.toString().padLeft(2, '0')}-'
        '${_now.day.toString().padLeft(2, '0')}';
    final List<AssetEntity> memoryAssets = settings.showMemories
        ? ref.watch(memoryAssetsProvider(memoryDateKey)).valueOrNull ??
              const <AssetEntity>[]
        : const <AssetEntity>[];
    final List<AssetEntity> backdropAssets = _mergeBackdropAssets(
      memoryAssets,
      appliedAssets,
    );
    final bool currentAssetIsMemory =
        settings.showMemories &&
        memoryAssets.isNotEmpty &&
        backdropAssets.isNotEmpty &&
        memoryAssets.any(
          (AssetEntity asset) =>
              asset.id ==
              backdropAssets[_slideIndex % backdropAssets.length].id,
        );

    _configureSlideTimer(settings.slideIntervalSeconds, backdropAssets);

    // Wakelock follows the keepScreenAwake setting instead of always-on,
    // so phones do not drain battery when the user turned it off.
    if (_appliedWakelock != settings.keepScreenAwake) {
      _appliedWakelock = settings.keepScreenAwake;
      unawaited(_setWakelock(enabled: settings.keepScreenAwake));
    }

    final bool reduceMotion = MediaQuery.disableAnimationsOf(context);

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          AmbientPhotoBackdrop(
            assets: backdropAssets,
            slideIndex: _slideIndex,
            isLoading: mediaState.isLoading,
            templateId: settings.templateId,
          ),
          const AmbientScrim(),
          SafeArea(
            child: LayoutBuilder(
              builder: (BuildContext context, BoxConstraints constraints) {
                // Landscape phones have tablet-like width but not the height
                // the side-by-side layouts need, so both dimensions must pass.
                final bool isWide =
                    constraints.maxWidth >= 720 && constraints.maxHeight >= 480;
                return Padding(
                  padding: EdgeInsets.all(isWide ? 24 : 14),
                  child: Column(
                    children: <Widget>[
                      AmbientTopBar(
                        settings: settings,
                        syncState: syncState,
                        mediaState: mediaState,
                        isWide: isWide,
                        onModeChanged: (DisplayMode mode) {
                          ref
                              .read(settingsControllerProvider.notifier)
                              .setDisplayMode(mode, settings);
                        },
                        onPickAlbum: () => _showPhotoSourceSheet(context),
                        onOpenStore: () =>
                            _showTemplateStoreSheet(context, settings),
                        onAddEvent: () => _showCreateEventSheet(context),
                        onSettings: () => _showSettingsSheet(context, settings),
                        onSync: () => ref
                            .read(calendarSyncControllerProvider.notifier)
                            .syncEvents(),
                        onSignIn: () => ref
                            .read(calendarSyncControllerProvider.notifier)
                            .signIn(),
                        onAuthorize: () => ref
                            .read(calendarSyncControllerProvider.notifier)
                            .requestCalendarAuthorization(),
                      ),
                      const SizedBox(height: 14),
                      Expanded(
                        child: AnimatedSwitcher(
                          duration: Duration(
                            milliseconds: reduceMotion ? 140 : 260,
                          ),
                          reverseDuration: Duration(
                            milliseconds: reduceMotion ? 100 : 180,
                          ),
                          transitionBuilder:
                              (Widget child, Animation<double> animation) {
                                final CurvedAnimation curved = CurvedAnimation(
                                  parent: animation,
                                  curve: const Cubic(0.23, 1, 0.32, 1),
                                );
                                final Widget faded = FadeTransition(
                                  opacity: curved,
                                  child: child,
                                );
                                if (reduceMotion) return faded;
                                return ScaleTransition(
                                  scale: Tween<double>(
                                    begin: 0.985,
                                    end: 1,
                                  ).animate(curved),
                                  child: faded,
                                );
                              },
                          child: switch (settings.displayMode) {
                            DisplayMode.ambientClock => AmbientClockView(
                              key: const ValueKey<DisplayMode>(
                                DisplayMode.ambientClock,
                              ),
                              now: _now,
                              settings: settings,
                              events: _eventsForDay(events, _now),
                              isWide: isWide,
                              onToggleClockFormat: () {
                                ref
                                    .read(settingsControllerProvider.notifier)
                                    .setUse24HourClock(
                                      !settings.use24HourClock,
                                      settings,
                                    );
                              },
                              onAddEvent: () => _showCreateEventSheet(context),
                            ),
                            DisplayMode.calendarFrame =>
                              AmbientCalendarFrameView(
                                key: const ValueKey<DisplayMode>(
                                  DisplayMode.calendarFrame,
                                ),
                                displayedMonth: _displayedMonth,
                                today: _now,
                                selectedDay: _selectedDay,
                                events: events,
                                isWide: isWide,
                                onPreviousMonth: () {
                                  setState(() {
                                    _displayedMonth = DateTime(
                                      _displayedMonth.year,
                                      _displayedMonth.month - 1,
                                    );
                                  });
                                },
                                onNextMonth: () {
                                  setState(() {
                                    _displayedMonth = DateTime(
                                      _displayedMonth.year,
                                      _displayedMonth.month + 1,
                                    );
                                  });
                                },
                                onToday: () {
                                  setState(() {
                                    _displayedMonth = DateTime(
                                      _now.year,
                                      _now.month,
                                    );
                                    _selectedDay = _now;
                                  });
                                },
                                onDateSelected: (DateTime day) {
                                  setState(() => _selectedDay = day);
                                  _showDayEventsSheet(
                                    context,
                                    day,
                                    events,
                                    holidayName: holidayNameFor(holidays, day),
                                  );
                                },
                              ),
                            DisplayMode.memoryTimeline =>
                              AmbientMemoryTimelineView(
                                key: const ValueKey<DisplayMode>(
                                  DisplayMode.memoryTimeline,
                                ),
                                now: _now,
                                events: _eventsForDay(events, _now),
                                isWide: isWide,
                                onAddEventAtHour: (int hour) {
                                  final DateTime slotTime = DateTime(
                                    _now.year,
                                    _now.month,
                                    _now.day,
                                    hour,
                                  );
                                  _showCreateEventSheet(context, slotTime);
                                },
                              ),
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                      Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 760),
                          child: AmbientStatusStrip(
                            mediaState: mediaState,
                            syncState: syncState,
                            eventCount: events.length,
                            memoryCount: currentAssetIsMemory
                                ? memoryAssets.length
                                : null,
                            onPreviousBackground: () =>
                                _handlePreviousBackground(backdropAssets),
                            onNextBackground: () =>
                                _handleNextBackground(backdropAssets),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _showDayEventsSheet(
    BuildContext context,
    DateTime day,
    List<CalendarEventSnapshot> events, {
    String? holidayName,
  }) {
    final List<CalendarEventSnapshot> dayEvents = _eventsForDay(events, day);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: false,
      backgroundColor: const Color(0xFF101414),
      builder: (BuildContext _) {
        return DayEventsSheet(
          day: day,
          events: dayEvents,
          holidayName: holidayName,
          onAddEventForDay: (DateTime targetDay) {
            _showCreateEventSheet(context, targetDay);
          },
          onEditEvent: (CalendarEventSnapshot event) {
            Navigator.of(context).pop();
            _showCreateEventSheet(context, event.startsAt, event);
          },
          onDeleteEvent: (CalendarEventSnapshot event) {
            _confirmAndDeleteEvent(context, event);
          },
          onRetryPendingEvent: (CalendarEventSnapshot event) {
            ref
                .read(calendarSyncControllerProvider.notifier)
                .retryPendingEvent(event);
          },
        );
      },
    );
  }

  void _confirmAndDeleteEvent(
    BuildContext context,
    CalendarEventSnapshot event,
  ) {
    showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          backgroundColor: const Color(0xFF141C1C),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text('일정 삭제', style: TextStyle(fontSize: 18)),
          content: Text(
            event.isPending
                ? '임시 일정 \'${event.title}\'을 삭제할까요?'
                : '\'${event.title}\' 일정을 Google 캘린더에서도 삭제할까요?',
            style: const TextStyle(fontSize: 14),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('취소'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                ref
                    .read(calendarSyncControllerProvider.notifier)
                    .deleteEvent(event);
              },
              child: const Text(
                '삭제',
                style: TextStyle(color: Color(0xFFFF9E9E)),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showPhotoSourceSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: false,
      backgroundColor: const Color(0xFF101414),
      builder: (BuildContext _) => const AmbientPhotoSourceSheet(),
    );
  }

  void _showTemplateStoreSheet(BuildContext context, AmbientSettings settings) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: false,
      backgroundColor: const Color(0xFF101414),
      builder: (BuildContext _) =>
          AmbientTemplateStoreSheet(settings: settings),
    );
  }

  void _showCreateEventSheet(
    BuildContext context, [
    DateTime? initialDate,
    CalendarEventSnapshot? event,
  ]) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: false,
      backgroundColor: const Color(0xFF101414),
      builder: (BuildContext _) => AmbientCreateEventSheet(
        initialDate: initialDate,
        initialEvent: event,
      ),
    );
  }

  void _showSettingsSheet(BuildContext context, AmbientSettings settings) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: false,
      backgroundColor: const Color(0xFF101414),
      builder: (BuildContext _) => AmbientSettingsSheet(settings: settings),
    );
  }

  List<CalendarEventSnapshot> _eventsForDay(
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
