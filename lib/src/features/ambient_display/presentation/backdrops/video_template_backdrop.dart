import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import 'package:living_calendar/src/features/templates/domain/calendar_template.dart';

class AmbientVideoTemplateBackdrop extends StatelessWidget {
  const AmbientVideoTemplateBackdrop({super.key, required this.template});

  final CalendarTemplate template;

  @override
  Widget build(BuildContext context) {
    final String? videoAssetPath = template.videoAssetPath;
    if (videoAssetPath == null) {
      return const AmbientFallbackBackdrop(isLoading: false);
    }

    return TweenAnimationBuilder<double>(
      key: ValueKey<String>(videoAssetPath),
      tween: Tween<double>(begin: 1.0, end: 1.055),
      duration: const Duration(seconds: 18),
      curve: Curves.easeInOut,
      builder: (BuildContext context, double scale, Widget? child) {
        return Transform.scale(scale: scale, child: child);
      },
      child: _VideoAssetPlayer(
        assetPath: videoAssetPath,
        fallback: const AmbientFallbackBackdrop(isLoading: false),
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
      builder: (BuildContext context, AsyncSnapshot<void> snapshot) {
        if (snapshot.connectionState != ConnectionState.done ||
            !_controller.value.isInitialized) {
          return widget.fallback;
        }

        final Size videoSize = _controller.value.size;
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

class AmbientFallbackBackdrop extends StatelessWidget {
  const AmbientFallbackBackdrop({super.key, required this.isLoading});

  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color(0xFF101918),
            Color(0xFF070B0B),
            Color(0xFF030505),
          ],
        ),
      ),
      child: Center(
        child: isLoading
            ? const CircularProgressIndicator(
                strokeWidth: 2,
                color: Color(0xFF8FE3CF),
              )
            : const SizedBox.shrink(),
      ),
    );
  }
}
