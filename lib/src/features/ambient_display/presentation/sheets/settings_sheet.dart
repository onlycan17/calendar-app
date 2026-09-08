import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:living_calendar/src/features/ambient_display/domain/ambient_settings.dart';
import 'package:living_calendar/src/features/settings/application/settings_controller.dart';

class AmbientSettingsSheet extends ConsumerWidget {
  const AmbientSettingsSheet({super.key, required this.settings});

  final AmbientSettings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final SettingsController controller = ref.read(
      settingsControllerProvider.notifier,
    );

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _buildGrabHandle(),
              const SizedBox(height: 14),
              Text(
                '표시 및 재생 설정',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 14),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                activeTrackColor: const Color(0xFF8FE3CF),
                title: const Text(
                  '24시간제 시계',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  settings.use24HourClock
                      ? '오후 1:00 -> 13:00'
                      : '오후 1:00 (12시간 표기)',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
                ),
                value: settings.use24HourClock,
                onChanged: (bool value) =>
                    controller.setUse24HourClock(value, settings),
              ),
              const Divider(color: Colors.white10),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                activeTrackColor: const Color(0xFF8FE3CF),
                title: const Text(
                  '화면 계속 켜두기 (Wakelock)',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  '탁상시계나 액자 모드로 사용할 때 화면이 꺼지지 않습니다.',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
                ),
                value: settings.keepScreenAwake,
                onChanged: (bool value) =>
                    controller.setKeepScreenAwake(value, settings),
              ),
              const Divider(color: Colors.white10),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                activeTrackColor: const Color(0xFF8FE3CF),
                title: const Text(
                  '그날의 추억 배경',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  '지난 3년간 오늘과 같은 날에 찍은 사진을 배경에 먼저 보여줍니다.',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.6)),
                ),
                value: settings.showMemories,
                onChanged: (bool value) =>
                    controller.setShowMemories(value, settings),
              ),
              const Divider(color: Colors.white10),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  const Text(
                    '배경 사진 슬라이드 간격',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF8FE3CF).withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${settings.slideIntervalSeconds}초',
                      style: const TextStyle(
                        color: Color(0xFF8FE3CF),
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              Slider(
                min: 8,
                max: 60,
                divisions: 13,
                activeColor: const Color(0xFF8FE3CF),
                inactiveColor: Colors.white.withValues(alpha: 0.15),
                value: settings.slideIntervalSeconds.toDouble(),
                onChanged: (double value) {
                  controller.setSlideInterval(value.round(), settings);
                },
              ),
            ],
          ),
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
}
