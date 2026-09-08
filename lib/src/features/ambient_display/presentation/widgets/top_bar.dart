import 'package:flutter/material.dart';

import 'package:living_calendar/src/features/ambient_display/domain/ambient_settings.dart';
import 'package:living_calendar/src/features/ambient_display/domain/display_mode.dart';
import 'package:living_calendar/src/features/calendar_sync/application/calendar_sync_controller.dart';
import 'package:living_calendar/src/features/media_library/application/media_library_controller.dart';
import 'glass_panel.dart';
import 'interactive_spring_tap.dart';

class AmbientTopBar extends StatelessWidget {
  const AmbientTopBar({
    super.key,
    required this.settings,
    required this.syncState,
    required this.mediaState,
    required this.isWide,
    required this.onModeChanged,
    required this.onPickAlbum,
    required this.onOpenStore,
    required this.onAddEvent,
    required this.onSettings,
    required this.onSync,
    required this.onSignIn,
    required this.onAuthorize,
  });

  final AmbientSettings settings;
  final CalendarSyncState syncState;
  final MediaLibraryState mediaState;
  final bool isWide;
  final ValueChanged<DisplayMode> onModeChanged;
  final VoidCallback onPickAlbum;
  final VoidCallback onOpenStore;
  final VoidCallback onAddEvent;
  final VoidCallback onSettings;
  final VoidCallback onSync;
  final VoidCallback onSignIn;
  final VoidCallback onAuthorize;

  @override
  Widget build(BuildContext context) {
    return GlassPanel(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      borderRadius: 18,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          // Thresholds account for the 44px hit areas of the icon buttons.
          final bool showFullActions = constraints.maxWidth >= 640;
          final bool showTitle = constraints.maxWidth >= 460;

          return Row(
            children: <Widget>[
              _buildLogoBadge(context),
              if (showTitle) const SizedBox(width: 10),
              if (showTitle)
                Flexible(
                  child: Text(
                    'Living Calendar',
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.2,
                    ),
                  ),
                ),
              const Spacer(),
              _buildModeSelector(showLabels: constraints.maxWidth >= 820),
              const SizedBox(width: 8),
              if (showFullActions)
                ..._buildWideActionButtons()
              else
                _buildMobileActionCluster(context),
            ],
          );
        },
      ),
    );
  }

  Widget _buildLogoBadge(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(7),
      decoration: BoxDecoration(
        color: const Color(0xFF8FE3CF).withValues(alpha: 0.18),
        shape: BoxShape.circle,
        border: Border.all(
          color: const Color(0xFF8FE3CF).withValues(alpha: 0.4),
        ),
      ),
      child: const Icon(Icons.auto_awesome, size: 16, color: Color(0xFF8FE3CF)),
    );
  }

  Widget _buildModeSelector({required bool showLabels}) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: DisplayMode.values
            .map((DisplayMode mode) {
              final bool isSelected = settings.displayMode == mode;
              return InteractiveSpringTap(
                onTap: () => onModeChanged(mode),
                tooltip: mode.label,
                // Expands the tap target to the 48dp minimum; the visual
                // chip itself stays compact.
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 10,
                  ),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    curve: Curves.easeOutCubic,
                    padding: EdgeInsets.symmetric(
                      horizontal: showLabels ? 10 : 7,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? const Color(0xFF8FE3CF)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(9),
                      boxShadow: isSelected
                          ? <BoxShadow>[
                              BoxShadow(
                                color: const Color(
                                  0xFF8FE3CF,
                                ).withValues(alpha: 0.4),
                                blurRadius: 10,
                                offset: const Offset(0, 2),
                              ),
                            ]
                          : null,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          _modeIcon(mode),
                          size: 16,
                          color: isSelected
                              ? const Color(0xFF0C1414)
                              : Colors.white70,
                        ),
                        if (showLabels && isSelected) ...<Widget>[
                          const SizedBox(width: 5),
                          Text(
                            mode.label,
                            style: const TextStyle(
                              color: Color(0xFF0C1414),
                              fontWeight: FontWeight.w800,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            })
            .toList(growable: false),
      ),
    );
  }

  List<Widget> _buildWideActionButtons() {
    return <Widget>[
      _buildIconButton(
        icon: Icons.storefront_outlined,
        tooltip: '템플릿 스토어',
        onTap: onOpenStore,
      ),
      const SizedBox(width: 4),
      _buildIconButton(
        icon: mediaState.hasAccess
            ? Icons.photo_library_outlined
            : Icons.photo_library,
        tooltip: '앨범 선택',
        onTap: onPickAlbum,
      ),
      const SizedBox(width: 4),
      _buildIconButton(
        icon: Icons.add_circle_outline,
        tooltip: '일정 추가',
        onTap: onAddEvent,
      ),
      const SizedBox(width: 4),
      _buildSyncButton(),
      const SizedBox(width: 4),
      _buildIconButton(icon: Icons.tune, tooltip: '표시 설정', onTap: onSettings),
    ];
  }

  Widget _buildMobileActionCluster(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        _buildIconButton(
          icon: Icons.add_circle_outline,
          tooltip: '일정 추가',
          onTap: onAddEvent,
        ),
        const SizedBox(width: 2),
        PopupMenuButton<String>(
          icon: const Icon(Icons.more_vert, size: 20, color: Colors.white),
          color: const Color(0xFF141C1C),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
            side: BorderSide(color: Colors.white.withValues(alpha: 0.15)),
          ),
          onSelected: (String action) {
            _handleMobileAction(action);
          },
          itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
            const PopupMenuItem<String>(
              value: 'store',
              child: Row(
                children: <Widget>[
                  Icon(Icons.storefront_outlined, size: 18),
                  SizedBox(width: 10),
                  Text('템플릿 스토어'),
                ],
              ),
            ),
            const PopupMenuItem<String>(
              value: 'album',
              child: Row(
                children: <Widget>[
                  Icon(Icons.photo_library_outlined, size: 18),
                  SizedBox(width: 10),
                  Text('앨범 선택'),
                ],
              ),
            ),
            PopupMenuItem<String>(
              value: 'sync',
              child: Row(
                children: <Widget>[
                  const Icon(Icons.sync, size: 18),
                  const SizedBox(width: 10),
                  Text(
                    syncState.isSignedIn
                        ? (syncState.hasCalendarAuthorization
                              ? 'Google 동기화'
                              : '캘린더 권한 허용')
                        : 'Google 로그인',
                  ),
                ],
              ),
            ),
            const PopupMenuDivider(),
            const PopupMenuItem<String>(
              value: 'settings',
              child: Row(
                children: <Widget>[
                  Icon(Icons.tune, size: 18),
                  SizedBox(width: 10),
                  Text('표시 설정'),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _handleMobileAction(String action) {
    switch (action) {
      case 'store':
        onOpenStore();
        break;
      case 'album':
        onPickAlbum();
        break;
      case 'sync':
        if (syncState.isSignedIn) {
          if (syncState.hasCalendarAuthorization) {
            onSync();
          } else {
            onAuthorize();
          }
        } else {
          onSignIn();
        }
        break;
      case 'settings':
        onSettings();
        break;
    }
  }

  Widget _buildIconButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return InteractiveSpringTap(
      onTap: onTap,
      tooltip: tooltip,
      // 36px visual button inside a 44px hit area for comfortable touch.
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Container(
          width: 36,
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          ),
          child: Icon(icon, size: 18, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildSyncButton() {
    final String tooltip = syncState.isSignedIn
        ? (syncState.hasCalendarAuthorization
              ? 'Google 일정 새로고침'
              : 'Google Calendar 권한 허용')
        : 'Google 로그인';

    final VoidCallback onTap = syncState.isSignedIn
        ? (syncState.hasCalendarAuthorization ? onSync : onAuthorize)
        : onSignIn;

    return InteractiveSpringTap(
      onTap: onTap,
      tooltip: tooltip,
      // 36px visual button inside a 44px hit area for comfortable touch.
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Container(
          width: 36,
          height: 36,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
          ),
          child: syncState.isSyncing
              ? const SizedBox.square(
                  dimension: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Color(0xFF8FE3CF),
                  ),
                )
              : const Icon(
                  Icons.event_available_outlined,
                  size: 18,
                  color: Colors.white,
                ),
        ),
      ),
    );
  }

  IconData _modeIcon(DisplayMode mode) {
    return switch (mode) {
      DisplayMode.ambientClock => Icons.schedule,
      DisplayMode.calendarFrame => Icons.calendar_month_outlined,
      DisplayMode.memoryTimeline => Icons.timeline,
    };
  }
}
