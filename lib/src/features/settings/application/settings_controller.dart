import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../../data/app_database.dart';
import '../../../data/database_provider.dart';
import '../../ambient_display/domain/ambient_settings.dart';
import '../../ambient_display/domain/display_mode.dart';
import '../../templates/domain/calendar_template.dart';

final StreamProvider<AmbientSettings> ambientSettingsProvider =
    StreamProvider<AmbientSettings>((ref) {
      return ref.watch(appDatabaseProvider).watchSettings();
    });

final StateNotifierProvider<SettingsController, AsyncValue<AmbientSettings>>
settingsControllerProvider =
    StateNotifierProvider<SettingsController, AsyncValue<AmbientSettings>>(
      (ref) => SettingsController(ref.watch(appDatabaseProvider)),
    );

class SettingsController extends StateNotifier<AsyncValue<AmbientSettings>> {
  SettingsController(this._database)
    : super(const AsyncValue.data(AmbientSettings.defaults()));

  final AppDatabase _database;

  Future<void> update(AmbientSettings settings) async {
    state = AsyncValue.data(settings);
    await _database.saveSettings(settings);
    unawaited(WakelockPlus.toggle(enable: settings.keepScreenAwake));
  }

  Future<void> setDisplayMode(DisplayMode mode, AmbientSettings current) {
    return update(current.copyWith(displayMode: mode));
  }

  Future<void> setTemplate(
    CalendarTemplateId templateId,
    AmbientSettings current,
  ) {
    return update(current.copyWith(templateId: templateId));
  }

  Future<void> setSlideInterval(int seconds, AmbientSettings current) {
    return update(current.copyWith(slideIntervalSeconds: seconds));
  }

  Future<void> setUse24HourClock(bool value, AmbientSettings current) {
    return update(current.copyWith(use24HourClock: value));
  }

  Future<void> setKeepScreenAwake(bool value, AmbientSettings current) {
    return update(current.copyWith(keepScreenAwake: value));
  }

  Future<void> setShowMemories(bool value, AmbientSettings current) {
    return update(current.copyWith(showMemories: value));
  }
}
