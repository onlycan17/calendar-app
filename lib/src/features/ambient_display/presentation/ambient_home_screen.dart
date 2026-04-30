import 'dart:async';
import 'dart:ui';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:video_player/video_player.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../ambient_display/domain/ambient_settings.dart';
import '../../ambient_display/domain/display_mode.dart';
import '../../calendar_sync/application/calendar_sync_controller.dart';
import '../../calendar_sync/domain/calendar_models.dart';
import '../../media_library/application/media_library_controller.dart';
import '../../settings/application/settings_controller.dart';
import '../../templates/domain/calendar_template.dart';

class AmbientHomeScreen extends ConsumerStatefulWidget {
  const AmbientHomeScreen({super.key});

  @override
  ConsumerState<AmbientHomeScreen> createState() => _AmbientHomeScreenState();
}

class _AmbientHomeScreenState extends ConsumerState<AmbientHomeScreen> {
  Timer? _clockTimer;
  Timer? _slideTimer;
  DateTime _now = DateTime.now();
  int _slideIndex = 0;
  int _lastSlideInterval = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_setWakelock(enabled: true));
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
      await WakelockPlus.toggle(enable: enabled);
    } catch (_) {
      // Some test and preview environments do not provide a wakelock channel.
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings =
        ref.watch(ambientSettingsProvider).valueOrNull ??
        const AmbientSettings.defaults();
    final mediaState = ref.watch(mediaLibraryControllerProvider);
    final events =
        ref.watch(calendarEventsProvider).valueOrNull ??
        const <CalendarEventSnapshot>[];
    final syncState = ref.watch(calendarSyncControllerProvider);
    final appliedAssets = mediaState.appliedAssets;

    _configureSlideTimer(settings.slideIntervalSeconds, appliedAssets);

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          _PhotoBackdrop(
            assets: appliedAssets,
            slideIndex: _slideIndex,
            isLoading: mediaState.isLoading,
            templateId: settings.templateId,
          ),
          const _AmbientScrim(),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 720;
                return Padding(
                  padding: EdgeInsets.all(isWide ? 28 : 16),
                  child: Column(
                    children: <Widget>[
                      _TopBar(
                        settings: settings,
                        syncState: syncState,
                        mediaState: mediaState,
                        onModeChanged: (mode) {
                          ref
                              .read(settingsControllerProvider.notifier)
                              .setDisplayMode(mode, settings);
                        },
                        onPickAlbum: () => _showPhotoSourceSheet(context),
                        onOpenStore: () => _showTemplateStoreSheet(context),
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
                      const SizedBox(height: 18),
                      Expanded(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 320),
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeInCubic,
                          child: switch (settings.displayMode) {
                            DisplayMode.ambientClock => _AmbientClockView(
                              key: const ValueKey(DisplayMode.ambientClock),
                              now: _now,
                              settings: settings,
                              events: _eventsForDay(events, _now),
                              isWide: isWide,
                            ),
                            DisplayMode.calendarFrame => _CalendarFrameView(
                              key: const ValueKey(DisplayMode.calendarFrame),
                              now: _now,
                              events: events,
                              isWide: isWide,
                            ),
                            DisplayMode.memoryTimeline => _MemoryTimelineView(
                              key: const ValueKey(DisplayMode.memoryTimeline),
                              now: _now,
                              events: _eventsForDay(events, _now),
                              isWide: isWide,
                            ),
                          },
                        ),
                      ),
                      const SizedBox(height: 16),
                      _StatusStrip(
                        mediaState: mediaState,
                        syncState: syncState,
                        eventCount: events.length,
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

  void _configureSlideTimer(int seconds, List<AssetEntity> assets) {
    if (_lastSlideInterval == seconds && _slideTimer != null) {
      return;
    }
    _lastSlideInterval = seconds;
    _slideTimer?.cancel();
    _slideTimer = Timer.periodic(Duration(seconds: seconds), (_) {
      if (!mounted || assets.isEmpty) {
        return;
      }
      setState(() => _slideIndex = (_slideIndex + 1) % assets.length);
    });
  }

  List<CalendarEventSnapshot> _eventsForDay(
    List<CalendarEventSnapshot> events,
    DateTime day,
  ) {
    return events
        .where((event) {
          return event.startsAt.year == day.year &&
              event.startsAt.month == day.month &&
              event.startsAt.day == day.day;
        })
        .toList(growable: false);
  }

  Future<void> _showPhotoSourceSheet(BuildContext context) {
    final controller = ref.read(mediaLibraryControllerProvider.notifier);
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: const Color(0xFF101414),
      builder: (context) {
        final mediaState = ref.watch(mediaLibraryControllerProvider);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('사진 적용', style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 10),
                if (!mediaState.hasAccess)
                  _PermissionPrompt(
                    onRequest: controller.load,
                    onSettings: controller.openSettings,
                  )
                else ...<Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: mediaState.assets.isEmpty
                              ? null
                              : () {
                                  Navigator.of(context).pop();
                                  _showPhotoPickerSheet(context);
                                },
                          icon: const Icon(Icons.checklist_rtl),
                          label: Text(
                            mediaState.selectedAssetIds.isEmpty
                                ? '사진 직접 선택'
                                : '${mediaState.selectedAssetIds.length}장 선택됨',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        onPressed: mediaState.selectedAssetIds.isEmpty
                            ? null
                            : controller.clearSelectedPhotos,
                        icon: const Icon(Icons.select_all_outlined),
                        label: const Text('앨범 전체'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: mediaState.albums.length,
                      separatorBuilder: (_, __) => Divider(
                        color: Colors.white.withValues(alpha: 0.08),
                        height: 1,
                      ),
                      itemBuilder: (context, index) {
                        final album = mediaState.albums[index];
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.photo_library_outlined),
                          title: Text(album.name),
                          subtitle: FutureBuilder<int>(
                            future: album.assetCountAsync,
                            builder: (context, snapshot) {
                              final count = snapshot.data;
                              return Text(
                                count == null ? '사진 수 확인 중' : '$count개의 사진',
                              );
                            },
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () async {
                            await controller.selectAlbum(album);
                            if (context.mounted) {
                              Navigator.of(context).pop();
                              _showPhotoPickerSheet(context);
                            }
                          },
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _showPhotoPickerSheet(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: const Color(0xFF101414),
      builder: (context) => const _PhotoPickerSheet(),
    );
  }

  Future<void> _showTemplateStoreSheet(BuildContext context) {
    final settings =
        ref.read(ambientSettingsProvider).valueOrNull ??
        const AmbientSettings.defaults();
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: const Color(0xFF101414),
      builder: (context) => _TemplateStoreSheet(settings: settings),
    );
  }

  Future<void> _showSettingsSheet(
    BuildContext context,
    AmbientSettings settings,
  ) {
    return showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: const Color(0xFF101414),
      builder: (context) {
        return _SettingsSheet(settings: settings);
      },
    );
  }

  Future<void> _showCreateEventSheet(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: const Color(0xFF101414),
      builder: (context) {
        return const _CreateEventSheet();
      },
    );
  }
}

class _PhotoBackdrop extends ConsumerWidget {
  const _PhotoBackdrop({
    required this.assets,
    required this.slideIndex,
    required this.isLoading,
    required this.templateId,
  });

  final List<AssetEntity> assets;
  final int slideIndex;
  final bool isLoading;
  final CalendarTemplateId templateId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final template = calendarTemplateById(templateId);
    if (template.videoAssetPath != null) {
      return _VideoTemplateBackdrop(template: template);
    }

    if (templateId == CalendarTemplateId.sunsetField) {
      return const _SunsetFieldTemplateBackdrop();
    }

    if (assets.isEmpty) {
      return _FallbackBackdrop(isLoading: isLoading);
    }

    final asset = assets[slideIndex % assets.length];
    final image = ref.watch(assetThumbnailProvider(asset.id));
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 700),
      child: KeyedSubtree(
        key: ValueKey(asset.id),
        child: image.when(
          data: (bytes) {
            if (bytes == null) {
              return _FallbackBackdrop(isLoading: isLoading);
            }
            return _MemoryImageBackdrop(bytes: bytes);
          },
          loading: () => _FallbackBackdrop(isLoading: true),
          error: (_, __) => _FallbackBackdrop(isLoading: false),
        ),
      ),
    );
  }
}

class _VideoTemplateBackdrop extends StatelessWidget {
  const _VideoTemplateBackdrop({required this.template});

  final CalendarTemplate template;

  @override
  Widget build(BuildContext context) {
    final videoAssetPath = template.videoAssetPath;
    if (videoAssetPath == null) {
      return const _FallbackBackdrop(isLoading: false);
    }

    return TweenAnimationBuilder<double>(
      key: ValueKey(videoAssetPath),
      tween: Tween<double>(begin: 1, end: 1.055),
      duration: const Duration(seconds: 18),
      curve: Curves.easeInOut,
      builder: (context, scale, child) {
        return Transform.scale(scale: scale, child: child);
      },
      child: _VideoAssetPlayer(
        assetPath: videoAssetPath,
        fallback: const _FallbackBackdrop(isLoading: false),
      ),
    );
  }
}

class _VideoAssetPlayer extends StatefulWidget {
  const _VideoAssetPlayer({required this.assetPath, required this.fallback});

  final String assetPath;
  final Widget fallback;

  @override
  State<_VideoAssetPlayer> createState() => _VideoAssetPlayerState();
}

class _VideoAssetPlayerState extends State<_VideoAssetPlayer> {
  late VideoPlayerController _controller;
  late Future<void> _initializeVideo;
  Object? _loadError;

  @override
  void initState() {
    super.initState();
    _createController();
  }

  @override
  void didUpdateWidget(_VideoAssetPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.assetPath != widget.assetPath) {
      _controller.dispose();
      _createController();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _createController() {
    _loadError = null;
    _controller = VideoPlayerController.asset(widget.assetPath);
    _initializeVideo = _controller
        .initialize()
        .then((_) async {
          await _controller.setLooping(true);
          await _controller.setVolume(0);
          await _controller.play();
        })
        .catchError((Object error) {
          if (mounted) {
            setState(() => _loadError = error);
          }
        });
  }

  @override
  Widget build(BuildContext context) {
    if (_loadError != null) {
      return widget.fallback;
    }

    return FutureBuilder<void>(
      future: _initializeVideo,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done ||
            !_controller.value.isInitialized) {
          return widget.fallback;
        }

        final videoSize = _controller.value.size;
        if (videoSize.width <= 0 || videoSize.height <= 0) {
          return widget.fallback;
        }

        return ClipRect(
          child: FittedBox(
            fit: BoxFit.cover,
            child: SizedBox(
              width: videoSize.width,
              height: videoSize.height,
              child: VideoPlayer(_controller),
            ),
          ),
        );
      },
    );
  }
}

class _SunsetFieldTemplateBackdrop extends StatefulWidget {
  const _SunsetFieldTemplateBackdrop();

  @override
  State<_SunsetFieldTemplateBackdrop> createState() =>
      _SunsetFieldTemplateBackdropState();
}

class _SunsetFieldTemplateBackdropState
    extends State<_SunsetFieldTemplateBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 24),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        AnimatedBuilder(
          animation: _controller,
          builder: (context, _) {
            return CustomPaint(
              painter: _SunsetFieldPainter(progress: _controller.value),
              child: const SizedBox.expand(),
            );
          },
        ),
        const _AmbientScrim(),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(0.0, -0.3),
              radius: 1.2,
              colors: [
                Colors.orange.withValues(alpha: 0.1),
                Colors.purple.withValues(alpha: 0.05),
                Colors.black.withValues(alpha: 0.2),
              ],
              stops: const [0.0, 0.6, 1.0],
            ),
          ),
        ),
      ],
    );
  }
}

class _SunsetFieldPainter extends CustomPainter {
  const _SunsetFieldPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    _drawPaintedSky(canvas, size);
    _drawSun(canvas, size);
    _drawClouds(canvas, size);
    _drawDistantTreeLine(canvas, size);
    _drawHills(canvas, size);
    _drawField(canvas, size);
    _drawFloatingLight(canvas, size);
    _drawVignette(canvas, size);
  }

  void _drawPaintedSky(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final skyPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[
          Color(0xFF42579B),
          Color(0xFF8E6BB5),
          Color(0xFFF08E75),
          Color(0xFFFFD68D),
          Color(0xFF7EA566),
        ],
        stops: <double>[0, 0.24, 0.5, 0.68, 1],
      ).createShader(rect);
    canvas.drawRect(rect, skyPaint);

    final washPaint = Paint()
      ..strokeWidth = size.height * 0.04
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    for (var i = 0; i < 12; i += 1) {
      final y = size.height * (0.08 + i * 0.046);
      final wave = math.sin(progress * math.pi * 2 + i * 0.7) * 8;
      final path = Path()
        ..moveTo(-40, y + wave)
        ..cubicTo(
          size.width * 0.28,
          y - 20 - wave,
          size.width * 0.62,
          y + 26 + wave,
          size.width + 40,
          y - 6,
        );
      washPaint.color = Color.lerp(
        const Color(0xFFFFF2C7).withValues(alpha: 0.16),
        const Color(0xFF6A5EA8).withValues(alpha: 0.1),
        i / 11,
      )!;
      canvas.drawPath(path, washPaint);
    }
  }

  void _drawSun(Canvas canvas, Size size) {
    final drift = math.sin(progress * math.pi * 2) * size.width * 0.012;
    final center = Offset(size.width * 0.72 + drift, size.height * 0.34);
    final radius = size.shortestSide * 0.145;
    final glowPaint = Paint()
      ..shader = RadialGradient(
        colors: <Color>[
          const Color(0xFFFFF4B8).withValues(alpha: 0.78),
          const Color(0xFFFFB66D).withValues(alpha: 0.28),
          Colors.transparent,
        ],
      ).createShader(Rect.fromCircle(center: center, radius: radius * 3.6));
    canvas.drawCircle(center, radius * 3.6, glowPaint);
    canvas.drawCircle(center, radius, Paint()..color = const Color(0xFFFFDF82));
    canvas.drawCircle(
      center.translate(-radius * 0.28, -radius * 0.18),
      radius * 0.36,
      Paint()..color = const Color(0xFFFFF3B2).withValues(alpha: 0.38),
    );
  }

  void _drawClouds(Canvas canvas, Size size) {
    for (var i = 0; i < 5; i += 1) {
      final baseX =
          ((progress * (0.22 + i * 0.035) + i * 0.23) % 1.0) *
              (size.width + 260) -
          150;
      final y = size.height * (0.12 + i * 0.06);
      final scale = 0.72 + i * 0.1;
      final cloudPath = Path()
        ..moveTo(baseX - 32 * scale, y + 18 * scale)
        ..cubicTo(
          baseX - 6 * scale,
          y - 20 * scale,
          baseX + 38 * scale,
          y - 24 * scale,
          baseX + 66 * scale,
          y + 8 * scale,
        )
        ..cubicTo(
          baseX + 102 * scale,
          y - 16 * scale,
          baseX + 150 * scale,
          y + 3 * scale,
          baseX + 168 * scale,
          y + 28 * scale,
        )
        ..cubicTo(
          baseX + 104 * scale,
          y + 38 * scale,
          baseX + 34 * scale,
          y + 42 * scale,
          baseX - 32 * scale,
          y + 18 * scale,
        )
        ..close();
      canvas.drawPath(
        cloudPath,
        Paint()..color = Colors.white.withValues(alpha: 0.18 - i * 0.012),
      );
      canvas.drawPath(
        cloudPath.shift(Offset(0, 6 * scale)),
        Paint()..color = const Color(0xFFFFC59A).withValues(alpha: 0.08),
      );
    }
  }

  void _drawDistantTreeLine(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF456B51).withValues(alpha: 0.7);
    final baseY = size.height * 0.61;
    for (var i = 0; i < 28; i += 1) {
      final x = i * size.width / 27;
      final height = size.height * (0.035 + (i % 5) * 0.008);
      final path = Path()
        ..moveTo(x - 18, baseY + 16)
        ..quadraticBezierTo(x, baseY - height, x + 18, baseY + 16)
        ..close();
      canvas.drawPath(path, paint);
    }
  }

  void _drawHills(Canvas canvas, Size size) {
    final farHill = Path()
      ..moveTo(0, size.height * 0.65)
      ..quadraticBezierTo(
        size.width * 0.28,
        size.height * 0.5,
        size.width * 0.58,
        size.height * 0.63,
      )
      ..quadraticBezierTo(
        size.width * 0.78,
        size.height * 0.72,
        size.width,
        size.height * 0.58,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(farHill, Paint()..color = const Color(0xFF6D935D));
    canvas.drawPath(
      farHill.shift(const Offset(0, 8)),
      Paint()..color = const Color(0xFFFFC772).withValues(alpha: 0.08),
    );

    final nearHill = Path()
      ..moveTo(0, size.height * 0.76)
      ..quadraticBezierTo(
        size.width * 0.24,
        size.height * 0.62,
        size.width * 0.54,
        size.height * 0.73,
      )
      ..quadraticBezierTo(
        size.width * 0.78,
        size.height * 0.84,
        size.width,
        size.height * 0.7,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(nearHill, Paint()..color = const Color(0xFF3F7444));
  }

  void _drawField(Canvas canvas, Size size) {
    final basePaint = Paint()
      ..shader =
          const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[
              Color(0xFF7AA348),
              Color(0xFF426F35),
              Color(0xFF183822),
            ],
            stops: <double>[0, 0.48, 1],
          ).createShader(
            Rect.fromLTWH(
              0,
              size.height * 0.68,
              size.width,
              size.height * 0.32,
            ),
          );
    canvas.drawRect(
      Rect.fromLTWH(0, size.height * 0.68, size.width, size.height * 0.32),
      basePaint,
    );

    final bladePaint = Paint()
      ..color = const Color(0xFFE4D773).withValues(alpha: 0.5)
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;
    final shadowPaint = Paint()
      ..color = const Color(0xFF1A3925).withValues(alpha: 0.38)
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round;
    final rows = 11;
    for (var row = 0; row < rows; row += 1) {
      final y = size.height * (0.7 + row * 0.029);
      final step = 14.0 + row * 2.5;
      final sway = math.sin(progress * math.pi * 2 + row * 0.55) * (4 + row);
      for (var x = -20.0; x < size.width + 20; x += step) {
        final tip = Offset(x + sway, y - 16 - row * 1.9);
        final root = Offset(x, y + row * 6);
        canvas.drawLine(root.translate(2, 3), tip.translate(2, 3), shadowPaint);
        canvas.drawLine(root, tip, bladePaint);
      }
    }

    final pathPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: <Color>[
          const Color(0xFFFFD98E).withValues(alpha: 0.2),
          Colors.transparent,
        ],
      ).createShader(Offset.zero & size);
    final path = Path()
      ..moveTo(size.width * 0.46, size.height)
      ..cubicTo(
        size.width * 0.49,
        size.height * 0.88,
        size.width * 0.54,
        size.height * 0.78,
        size.width * 0.59,
        size.height * 0.68,
      )
      ..cubicTo(
        size.width * 0.53,
        size.height * 0.77,
        size.width * 0.48,
        size.height * 0.88,
        size.width * 0.38,
        size.height,
      )
      ..close();
    canvas.drawPath(path, pathPaint);
  }

  void _drawFloatingLight(Canvas canvas, Size size) {
    for (var i = 0; i < 34; i += 1) {
      final phase = progress * math.pi * 2 + i * 1.33;
      final x = (i * 67 % size.width) + math.sin(phase) * 22;
      final y = size.height * (0.48 + (i % 8) * 0.055) + math.cos(phase) * 12;
      final radius = 0.8 + math.sin(phase).abs() * 1.6;
      final paint = Paint()
        ..shader =
            RadialGradient(
              colors: <Color>[
                const Color(0xFFFFF8B8).withValues(alpha: 0.62),
                Colors.transparent,
              ],
            ).createShader(
              Rect.fromCircle(center: Offset(x, y), radius: radius * 5),
            );
      canvas.drawCircle(Offset(x, y), radius * 5, paint);
      canvas.drawCircle(
        Offset(x, y),
        radius,
        Paint()..color = const Color(0xFFFFF7B0).withValues(alpha: 0.55),
      );
    }
  }

  void _drawVignette(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(0.08, -0.12),
        radius: 1.2,
        colors: <Color>[
          Colors.transparent,
          const Color(0xFF2B2240).withValues(alpha: 0.22),
          Colors.black.withValues(alpha: 0.35),
        ],
        stops: const <double>[0, 0.72, 1],
      ).createShader(rect);
    canvas.drawRect(rect, paint);
  }

  @override
  bool shouldRepaint(_SunsetFieldPainter oldDelegate) {
    return oldDelegate.progress != progress;
  }
}

class _MemoryImageBackdrop extends StatelessWidget {
  const _MemoryImageBackdrop({required this.bytes});

  final Uint8List bytes;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 1, end: 1.055),
      duration: const Duration(seconds: 18),
      curve: Curves.easeInOut,
      builder: (context, scale, child) {
        return Transform.scale(scale: scale, child: child);
      },
      child: Image.memory(
        bytes,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.medium,
      ),
    );
  }
}

class _FallbackBackdrop extends StatelessWidget {
  const _FallbackBackdrop({required this.isLoading});

  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color(0xFF263B3A),
            Color(0xFF4A3D58),
            Color(0xFF151919),
          ],
        ),
      ),
      child: Center(
        child: AnimatedOpacity(
          duration: const Duration(milliseconds: 240),
          opacity: isLoading ? 1 : 0.68,
          child: const Icon(Icons.photo_size_select_actual_outlined, size: 64),
        ),
      ),
    );
  }
}

class _AmbientScrim extends StatelessWidget {
  const _AmbientScrim();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[
            Colors.black.withValues(alpha: 0.44),
            Colors.black.withValues(alpha: 0.16),
            Colors.black.withValues(alpha: 0.62),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.settings,
    required this.syncState,
    required this.mediaState,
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
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: BackdropFilterPanel(
        child: Row(
          children: <Widget>[
            const Icon(Icons.auto_awesome, size: 22),
            const SizedBox(width: 10),
            const Text('Living Calendar'),
            const Spacer(),
            SegmentedButton<DisplayMode>(
              showSelectedIcon: false,
              style: ButtonStyle(
                visualDensity: VisualDensity.compact,
                shape: WidgetStatePropertyAll(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              segments: DisplayMode.values
                  .map((mode) {
                    return ButtonSegment<DisplayMode>(
                      value: mode,
                      icon: Icon(_modeIcon(mode), size: 18),
                      tooltip: mode.label,
                    );
                  })
                  .toList(growable: false),
              selected: <DisplayMode>{settings.displayMode},
              onSelectionChanged: (selection) => onModeChanged(selection.first),
            ),
            const SizedBox(width: 8),
            Tooltip(
              message: '템플릿 스토어',
              child: IconButton(
                onPressed: onOpenStore,
                icon: const Icon(Icons.storefront_outlined),
              ),
            ),
            Tooltip(
              message: '앨범 선택',
              child: IconButton(
                onPressed: onPickAlbum,
                icon: Icon(
                  mediaState.hasAccess
                      ? Icons.photo_library_outlined
                      : Icons.photo_library,
                ),
              ),
            ),
            Tooltip(
              message: '일정 추가',
              child: IconButton(
                onPressed: onAddEvent,
                icon: const Icon(Icons.add_circle_outline),
              ),
            ),
            Tooltip(
              message: syncState.isSignedIn
                  ? syncState.hasCalendarAuthorization
                        ? 'Google 일정 새로고침'
                        : 'Google Calendar 권한 허용'
                  : 'Google 로그인',
              child: IconButton(
                onPressed: syncState.isSignedIn
                    ? syncState.hasCalendarAuthorization
                          ? onSync
                          : onAuthorize
                    : onSignIn,
                icon: syncState.isSyncing
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.event_available_outlined),
              ),
            ),
            Tooltip(
              message: '표시 설정',
              child: IconButton(
                onPressed: onSettings,
                icon: const Icon(Icons.tune),
              ),
            ),
          ],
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

class _AmbientClockView extends StatelessWidget {
  const _AmbientClockView({
    super.key,
    required this.now,
    required this.settings,
    required this.events,
    required this.isWide,
  });

  final DateTime now;
  final AmbientSettings settings;
  final List<CalendarEventSnapshot> events;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final timeFormat = DateFormat(settings.use24HourClock ? 'HH:mm' : 'h:mm a');
    final dateFormat = DateFormat('EEEE, MMMM d', 'en_US');
    final clock = Column(
      crossAxisAlignment: isWide
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Text(
          timeFormat.format(now),
          style: Theme.of(context).textTheme.displayLarge?.copyWith(
            fontSize: isWide ? 104 : 76,
            color: Colors.white,
            shadows: const <Shadow>[
              Shadow(color: Colors.black54, blurRadius: 30),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          dateFormat.format(now),
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: Colors.white.withValues(alpha: 0.88),
          ),
        ),
      ],
    );

    final schedule = _EventGlassList(events: events.take(3).toList());
    if (!isWide) {
      return Column(
        children: <Widget>[
          Expanded(child: Center(child: clock)),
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
}

class _CalendarFrameView extends StatelessWidget {
  const _CalendarFrameView({
    super.key,
    required this.now,
    required this.events,
    required this.isWide,
  });

  final DateTime now;
  final List<CalendarEventSnapshot> events;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final monthStart = DateTime(now.year, now.month);
    final leadingDays = monthStart.weekday % 7;
    final gridStart = monthStart.subtract(Duration(days: leadingDays));
    final days = List<DateTime>.generate(
      42,
      (index) =>
          DateTime(gridStart.year, gridStart.month, gridStart.day + index),
    );

    return Align(
      alignment: isWide ? Alignment.centerRight : Alignment.center,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: isWide ? 760 : 520),
        child: BackdropFilterPanel(
          padding: const EdgeInsets.all(18),
          child: Column(
            children: <Widget>[
              Row(
                children: <Widget>[
                  Text(
                    DateFormat('MMMM yyyy').format(now),
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const Spacer(),
                  Text(
                    '${events.length} events',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.68),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children:
                    const <String>[
                          'Sun',
                          'Mon',
                          'Tue',
                          'Wed',
                          'Thu',
                          'Fri',
                          'Sat',
                        ]
                        .map(
                          (day) => Expanded(
                            child: Center(
                              child: Text(
                                day,
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ),
                        )
                        .toList(growable: false),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: days.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    mainAxisSpacing: 6,
                    crossAxisSpacing: 6,
                  ),
                  itemBuilder: (context, index) {
                    final day = days[index];
                    final dayEvents = _eventsOn(events, day);
                    return _CalendarDayTile(
                      day: day,
                      isCurrentMonth: day.month == now.month,
                      isToday: _isSameDay(day, now),
                      eventCount: dayEvents.length,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CalendarDayTile extends StatelessWidget {
  const _CalendarDayTile({
    required this.day,
    required this.isCurrentMonth,
    required this.isToday,
    required this.eventCount,
  });

  final DateTime day;
  final bool isCurrentMonth;
  final bool isToday;
  final int eventCount;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(
        color: isToday
            ? const Color(0xFF8FE3CF).withValues(alpha: 0.15)
            : Colors.white.withValues(alpha: isCurrentMonth ? 0.05 : 0.02),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isToday
              ? const Color(0xFF8FE3CF).withValues(alpha: 0.5)
              : Colors.white.withValues(alpha: 0.1),
          width: isToday ? 2 : 1,
        ),
      ),
      padding: const EdgeInsets.all(7),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            '${day.day}',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              color: Colors.white.withValues(alpha: isCurrentMonth ? 1 : 0.35),
            ),
          ),
          const Spacer(),
          if (eventCount > 0)
            Wrap(
              spacing: 3,
              children: List<Widget>.generate(
                eventCount.clamp(1, 3),
                (_) => Container(
                  width: 5,
                  height: 5,
                  decoration: const BoxDecoration(
                    color: Color(0xFF8FE3CF),
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MemoryTimelineView extends StatelessWidget {
  const _MemoryTimelineView({
    super.key,
    required this.now,
    required this.events,
    required this.isWide,
  });

  final DateTime now;
  final List<CalendarEventSnapshot> events;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final slots = <String, String>{
      '아침': '느리게 시작하는 시간',
      '낮': '가장 또렷한 일정',
      '저녁': '오늘을 정리하는 흐름',
      '밤': '내일을 준비하는 장면',
    };
    return Align(
      alignment: isWide ? Alignment.centerLeft : Alignment.center,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 680),
        child: BackdropFilterPanel(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                'Today Flow',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                DateFormat('MMMM d, EEEE').format(now),
                style: TextStyle(color: Colors.white.withValues(alpha: 0.7)),
              ),
              const SizedBox(height: 22),
              Expanded(
                child: ListView.separated(
                  itemCount: slots.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final label = slots.keys.elementAt(index);
                    final description = slots.values.elementAt(index);
                    final event = index < events.length ? events[index] : null;
                    return _TimelineRow(
                      label: label,
                      description: description,
                      event: event,
                      isActive: _slotIsActive(index, now.hour),
                    );
                  },
                ),
              ),
            ],
          ),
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

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.label,
    required this.description,
    required this.event,
    required this.isActive,
  });

  final String label;
  final String description;
  final CalendarEventSnapshot? event;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: isActive ? 0.16 : 0.07),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isActive
              ? const Color(0xFF8FE3CF).withValues(alpha: 0.7)
              : Colors.white.withValues(alpha: 0.08),
        ),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 10,
            height: 46,
            decoration: BoxDecoration(
              color: isActive
                  ? const Color(0xFF8FE3CF)
                  : Colors.white.withValues(alpha: 0.24),
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(label, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 5),
                Text(
                  event == null
                      ? description
                      : '${DateFormat('HH:mm').format(event!.startsAt)}  ${event!.title}',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.72)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EventGlassList extends StatelessWidget {
  const _EventGlassList({required this.events});

  final List<CalendarEventSnapshot> events;

  @override
  Widget build(BuildContext context) {
    return BackdropFilterPanel(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Icon(Icons.event_note_outlined, size: 18),
              const SizedBox(width: 8),
              Text('오늘의 일정', style: Theme.of(context).textTheme.titleMedium),
            ],
          ),
          const SizedBox(height: 12),
          if (events.isEmpty)
            Text(
              '오늘은 비어 있습니다.',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.7)),
            )
          else
            ...events.map(
              (event) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: <Widget>[
                    Text(
                      event.isPending
                          ? '대기'
                          : DateFormat('HH:mm').format(event.startsAt),
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(event.title, overflow: TextOverflow.ellipsis),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _StatusStrip extends StatelessWidget {
  const _StatusStrip({
    required this.mediaState,
    required this.syncState,
    required this.eventCount,
  });

  final MediaLibraryState mediaState;
  final CalendarSyncState syncState;
  final int eventCount;

  @override
  Widget build(BuildContext context) {
    final message =
        syncState.message ??
        mediaState.message ??
        (mediaState.assets.isEmpty
            ? '앨범을 선택하면 사진 슬라이드가 시작됩니다.'
            : mediaState.selectedAssetIds.isEmpty
            ? '앨범 전체 사진을 캘린더 배경으로 채우는 중입니다. 일정 $eventCount개'
            : '${mediaState.selectedAssetIds.length}장의 선택 사진을 캘린더 배경으로 채우는 중입니다.');
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: BackdropFilterPanel(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: <Widget>[
            Icon(
              syncState.isSyncing || mediaState.isLoading
                  ? Icons.sync
                  : Icons.info_outline,
              size: 18,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Colors.white.withValues(alpha: 0.76)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsSheet extends ConsumerWidget {
  const _SettingsSheet({required this.settings});

  final AmbientSettings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(settingsControllerProvider.notifier);
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('표시 설정', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 14),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('24시간제'),
              value: settings.use24HourClock,
              onChanged: (value) =>
                  controller.setUse24HourClock(value, settings),
            ),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              title: const Text('화면 계속 켜두기'),
              value: settings.keepScreenAwake,
              onChanged: (value) =>
                  controller.setKeepScreenAwake(value, settings),
            ),
            const SizedBox(height: 8),
            Text('사진 전환 간격: ${settings.slideIntervalSeconds}초'),
            Slider(
              min: 8,
              max: 60,
              divisions: 13,
              value: settings.slideIntervalSeconds.toDouble(),
              onChanged: (value) {
                controller.setSlideInterval(value.round(), settings);
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _TemplateStoreSheet extends ConsumerWidget {
  const _TemplateStoreSheet({required this.settings});

  final AmbientSettings settings;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.82,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 4, 18, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      '템플릿 스토어',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 7,
                      ),
                      child: Text('Premium'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'MP4 템플릿을 상품처럼 둘러보고 바로 배경으로 적용할 수 있습니다.',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.68)),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: GridView.builder(
                  itemCount: calendarTemplates.length,
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: MediaQuery.sizeOf(context).width >= 720
                        ? 2
                        : 1,
                    mainAxisExtent: 190,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemBuilder: (context, index) {
                    final template = calendarTemplates[index];
                    return _TemplateStoreCard(
                      template: template,
                      selected: settings.templateId == template.id,
                      onApply: template.isAvailable
                          ? () async {
                              await ref
                                  .read(settingsControllerProvider.notifier)
                                  .setTemplate(template.id, settings);
                              if (context.mounted) {
                                Navigator.of(context).pop();
                              }
                            }
                          : null,
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TemplateStoreCard extends StatelessWidget {
  const _TemplateStoreCard({
    required this.template,
    required this.selected,
    required this.onApply,
  });

  final CalendarTemplate template;
  final bool selected;
  final VoidCallback? onApply;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: selected ? 0.16 : 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: selected
              ? template.accentColor
              : Colors.white.withValues(alpha: 0.1),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 134,
            height: double.infinity,
            child: _TemplatePreview(template: template),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          template.name,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      if (template.hasAnimation)
                        Icon(
                          Icons.motion_photos_auto_outlined,
                          color: template.accentColor,
                          size: 18,
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    template.subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.68),
                    ),
                  ),
                  const Spacer(),
                  Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    runSpacing: 8,
                    spacing: 8,
                    children: <Widget>[
                      ConstrainedBox(
                        constraints: const BoxConstraints(minWidth: 64),
                        child: Text(
                          template.priceLabel,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: template.accentColor,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 40,
                        child: FilledButton(
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(70, 40),
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                          ),
                          onPressed: selected ? null : onApply,
                          child: Text(
                            selected
                                ? '적용 중'
                                : template.isAvailable
                                ? '적용'
                                : '준비 중',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TemplatePreview extends StatelessWidget {
  const _TemplatePreview({required this.template});

  final CalendarTemplate template;

  @override
  Widget build(BuildContext context) {
    final videoAssetPath = template.videoAssetPath;
    if (videoAssetPath != null) {
      return Stack(
        fit: StackFit.expand,
        children: <Widget>[
          _VideoAssetPlayer(
            assetPath: videoAssetPath,
            fallback: _TemplatePreviewFallback(template: template),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: <Color>[
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.32),
                ],
              ),
            ),
          ),
          Positioned(
            right: 10,
            bottom: 10,
            child: Icon(
              Icons.motion_photos_auto_outlined,
              color: template.accentColor,
              size: 22,
            ),
          ),
        ],
      );
    }

    return _TemplatePreviewFallback(template: template);
  }
}

class _TemplatePreviewFallback extends StatelessWidget {
  const _TemplatePreviewFallback({required this.template});

  final CalendarTemplate template;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            template.accentColor.withValues(alpha: 0.72),
            const Color(0xFF192323),
          ],
        ),
      ),
      child: Center(
        child: Icon(
          template.id == CalendarTemplateId.photoFrame
              ? Icons.photo_size_select_actual_outlined
              : Icons.lock_outline,
          color: Colors.white,
          size: 34,
        ),
      ),
    );
  }
}

class _PhotoPickerSheet extends ConsumerStatefulWidget {
  const _PhotoPickerSheet();

  @override
  ConsumerState<_PhotoPickerSheet> createState() => _PhotoPickerSheetState();
}

class _PhotoPickerSheetState extends ConsumerState<_PhotoPickerSheet> {
  late Set<String> _selectedIds;

  @override
  void initState() {
    super.initState();
    _selectedIds = ref
        .read(mediaLibraryControllerProvider)
        .selectedAssetIds
        .toSet();
  }

  @override
  Widget build(BuildContext context) {
    final mediaState = ref.watch(mediaLibraryControllerProvider);
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.86,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      '캘린더에 채울 사진',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                  ),
                  Text(
                    '${_selectedIds.length}장',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '선택한 사진만 화면 전체에 꽉 차게 슬라이드됩니다.',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.68)),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: mediaState.assets.isEmpty
                    ? const Center(child: Text('먼저 앨범을 선택해주세요.'))
                    : GridView.builder(
                        itemCount: mediaState.assets.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              mainAxisSpacing: 6,
                              crossAxisSpacing: 6,
                            ),
                        itemBuilder: (context, index) {
                          final asset = mediaState.assets[index];
                          final selected = _selectedIds.contains(asset.id);
                          return _SelectablePhotoTile(
                            asset: asset,
                            selected: selected,
                            onTap: () {
                              setState(() {
                                if (selected) {
                                  _selectedIds.remove(asset.id);
                                } else {
                                  _selectedIds.add(asset.id);
                                }
                              });
                            },
                          );
                        },
                      ),
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        setState(_selectedIds.clear);
                      },
                      icon: const Icon(Icons.select_all_outlined),
                      label: const Text('앨범 전체 사용'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () async {
                        await ref
                            .read(mediaLibraryControllerProvider.notifier)
                            .applySelectedPhotos(_selectedIds.toList());
                        if (context.mounted) {
                          Navigator.of(context).pop();
                        }
                      },
                      icon: const Icon(Icons.wallpaper_outlined),
                      label: const Text('적용'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SelectablePhotoTile extends ConsumerWidget {
  const _SelectablePhotoTile({
    required this.asset,
    required this.selected,
    required this.onTap,
  });

  final AssetEntity asset;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final thumbnail = ref.watch(assetGridThumbnailProvider(asset.id));
    return Material(
      color: Colors.white.withValues(alpha: 0.06),
      borderRadius: BorderRadius.circular(8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            thumbnail.when(
              data: (bytes) {
                if (bytes == null) {
                  return const Icon(Icons.broken_image_outlined);
                }
                return Image.memory(
                  bytes,
                  fit: BoxFit.cover,
                  filterQuality: FilterQuality.medium,
                );
              },
              loading: () => const Center(
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              error: (_, __) => const Icon(Icons.broken_image_outlined),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              decoration: BoxDecoration(
                border: Border.all(
                  color: selected
                      ? const Color(0xFF8FE3CF)
                      : Colors.transparent,
                  width: 3,
                ),
                color: selected
                    ? Colors.black.withValues(alpha: 0.18)
                    : Colors.transparent,
              ),
            ),
            Positioned(
              right: 6,
              top: 6,
              child: AnimatedScale(
                duration: const Duration(milliseconds: 150),
                scale: selected ? 1 : 0.82,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: selected
                        ? const Color(0xFF8FE3CF)
                        : Colors.black.withValues(alpha: 0.42),
                    shape: BoxShape.circle,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(5),
                    child: Icon(
                      selected ? Icons.check : Icons.add,
                      size: 16,
                      color: selected ? Colors.black : Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CreateEventSheet extends ConsumerStatefulWidget {
  const _CreateEventSheet();

  @override
  ConsumerState<_CreateEventSheet> createState() => _CreateEventSheetState();
}

class _CreateEventSheetState extends ConsumerState<_CreateEventSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _noteController = TextEditingController();
  late DateTime _start;
  late DateTime _end;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _start = DateTime(now.year, now.month, now.day, now.hour + 1);
    _end = _start.add(const Duration(hours: 1));
  }

  @override
  void dispose() {
    _titleController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final syncState = ref.watch(calendarSyncControllerProvider);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    return SafeArea(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 4, 20, bottomInset + 20),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('일정 추가', style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 14),
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: '제목',
                  prefixIcon: Icon(Icons.title),
                ),
                validator: (value) => value == null || value.trim().isEmpty
                    ? '제목을 입력해주세요.'
                    : null,
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _noteController,
                minLines: 2,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: '메모',
                  prefixIcon: Icon(Icons.notes_outlined),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Expanded(
                    child: _DateTimeButton(
                      icon: Icons.play_arrow_outlined,
                      label: '시작',
                      value: _start,
                      onTap: () => _pickDateTime(isStart: true),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: _DateTimeButton(
                      icon: Icons.stop_outlined,
                      label: '종료',
                      value: _end,
                      onTap: () => _pickDateTime(isStart: false),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              if (!syncState.isSignedIn || !syncState.hasCalendarAuthorization)
                Text(
                  'Google Calendar에 추가하려면 로그인과 일정 권한이 필요합니다. 실패하면 임시 일정으로 보관됩니다.',
                  style: TextStyle(color: Colors.white.withValues(alpha: 0.68)),
                ),
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: syncState.isCreating ? null : _submit,
                  icon: syncState.isCreating
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.add),
                  label: const Text('Google Calendar에 추가'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickDateTime({required bool isStart}) async {
    final base = isStart ? _start : _end;
    final date = await showDatePicker(
      context: context,
      initialDate: base,
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 720)),
    );
    if (date == null || !mounted) {
      return;
    }
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(base),
    );
    if (time == null) {
      return;
    }
    final picked = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    setState(() {
      if (isStart) {
        _start = picked;
        if (!_end.isAfter(_start)) {
          _end = _start.add(const Duration(hours: 1));
        }
      } else {
        _end = picked;
      }
    });
  }

  Future<void> _submit() async {
    if (_formKey.currentState?.validate() != true) {
      return;
    }
    final draft = CreateCalendarEventDraft(
      title: _titleController.text,
      startsAt: _start,
      endsAt: _end,
      calendarId: 'primary',
      note: _noteController.text,
    );
    await ref.read(calendarSyncControllerProvider.notifier).createEvent(draft);
    if (mounted) {
      Navigator.of(context).pop();
    }
  }
}

class _DateTimeButton extends StatelessWidget {
  const _DateTimeButton({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final DateTime value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      icon: Icon(icon),
      label: Text(
        '$label ${DateFormat('M/d HH:mm').format(value)}',
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}

class _PermissionPrompt extends StatelessWidget {
  const _PermissionPrompt({required this.onRequest, required this.onSettings});

  final VoidCallback onRequest;
  final VoidCallback onSettings;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const Text('사진을 복사하지 않고 선택한 앨범의 식별자만 저장합니다.'),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: onRequest,
          icon: const Icon(Icons.lock_open_outlined),
          label: const Text('사진 권한 요청'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: onSettings,
          icon: const Icon(Icons.settings_outlined),
          label: const Text('시스템 설정 열기'),
        ),
      ],
    );
  }
}

class BackdropFilterPanel extends StatelessWidget {
  const BackdropFilterPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xFF0C1111).withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withValues(alpha: 0.15)),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.3),
                blurRadius: 32,
                offset: const Offset(0, 16),
              ),
            ],
          ),
          child: Padding(padding: padding, child: child),
        ),
      ),
    );
  }
}

List<CalendarEventSnapshot> _eventsOn(
  List<CalendarEventSnapshot> events,
  DateTime day,
) {
  return events.where((event) => _isSameDay(event.startsAt, day)).toList();
}

bool _isSameDay(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}
