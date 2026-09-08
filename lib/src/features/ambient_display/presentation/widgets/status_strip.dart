import 'package:flutter/material.dart';

import 'package:living_calendar/src/features/calendar_sync/application/calendar_sync_controller.dart';
import 'package:living_calendar/src/features/media_library/application/media_library_controller.dart';
import 'glass_panel.dart';
import 'interactive_spring_tap.dart';

class AmbientStatusStrip extends StatelessWidget {
  const AmbientStatusStrip({
    super.key,
    required this.mediaState,
    required this.syncState,
    required this.eventCount,
    this.memoryCount,
    this.onPreviousBackground,
    this.onNextBackground,
  });

  final MediaLibraryState mediaState;
  final CalendarSyncState syncState;
  final int eventCount;

  /// Non-null while the current backdrop slide is a "this day in history"
  /// memory photo; the value is the number of memory photos in rotation.
  final int? memoryCount;
  final VoidCallback? onPreviousBackground;
  final VoidCallback? onNextBackground;

  @override
  Widget build(BuildContext context) {
    final String statusMessage = _resolveStatusMessage();

    return GlassPanel(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      borderRadius: 16,
      child: Row(
        children: <Widget>[
          _buildLiveIndicator(),
          const SizedBox(width: 8),
          if (memoryCount != null) ...<Widget>[
            _buildMemoryBadge(memoryCount!),
            const SizedBox(width: 8),
          ],
          Expanded(
            child: Text(
              statusMessage,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.76),
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          if (onPreviousBackground != null &&
              onNextBackground != null) ...<Widget>[
            const SizedBox(width: 8),
            _buildMediaControlButtons(),
          ],
        ],
      ),
    );
  }

  Widget _buildLiveIndicator() {
    return Container(
      width: 7,
      height: 7,
      decoration: BoxDecoration(
        color: const Color(0xFF8FE3CF),
        shape: BoxShape.circle,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: const Color(0xFF8FE3CF).withValues(alpha: 0.8),
            blurRadius: 6,
            spreadRadius: 1,
          ),
        ],
      ),
    );
  }

  Widget _buildMemoryBadge(int count) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: const Color(0xFF8FE3CF).withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: const Color(0xFF8FE3CF).withValues(alpha: 0.4),
        ),
      ),
      child: Text(
        '그날의 추억 $count장',
        style: const TextStyle(
          color: Color(0xFF8FE3CF),
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _buildMediaControlButtons() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        InteractiveSpringTap(
          onTap: onPreviousBackground,
          tooltip: '이전 배경',
          child: Padding(
            // 28px visual button inside a 44px hit area for comfortable touch.
            padding: const EdgeInsets.all(8),
            child: Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.chevron_left,
                size: 18,
                color: Colors.white70,
              ),
            ),
          ),
        ),
        InteractiveSpringTap(
          onTap: onNextBackground,
          tooltip: '다음 배경',
          child: Padding(
            // 28px visual button inside a 44px hit area for comfortable touch.
            padding: const EdgeInsets.all(8),
            child: Container(
              width: 28,
              height: 28,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.chevron_right,
                size: 18,
                color: Colors.white70,
              ),
            ),
          ),
        ),
      ],
    );
  }

  String _resolveStatusMessage() {
    if (syncState.message != null) {
      return syncState.message!;
    }
    if (mediaState.message != null) {
      return mediaState.message!;
    }
    if (mediaState.assets.isEmpty) {
      return '살아 숨쉬는 앰비언트 캘린더 • 일정 $eventCount개';
    }
    if (mediaState.selectedAssetIds.isEmpty) {
      return '앨범 사진 슬라이드 배경 구동 중 • 일정 $eventCount개';
    }
    return '${mediaState.selectedAssetIds.length}장의 사진 슬라이드 배경 구동 중';
  }
}
