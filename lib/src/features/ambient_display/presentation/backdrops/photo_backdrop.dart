import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:photo_manager/photo_manager.dart';

import 'package:living_calendar/src/features/media_library/application/media_library_controller.dart';
import 'package:living_calendar/src/features/templates/domain/calendar_template.dart';
import 'sunset_field_backdrop.dart';
import 'video_template_backdrop.dart';

class AmbientPhotoBackdrop extends ConsumerWidget {
  const AmbientPhotoBackdrop({
    super.key,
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
    final CalendarTemplate template = calendarTemplateById(templateId);
    if (template.videoAssetPath != null) {
      return AmbientVideoTemplateBackdrop(template: template);
    }

    if (templateId == CalendarTemplateId.sunsetField) {
      return const AmbientSunsetFieldBackdrop();
    }

    if (assets.isEmpty) {
      return AmbientFallbackBackdrop(isLoading: isLoading);
    }

    final AssetEntity asset = assets[slideIndex % assets.length];
    final AsyncValue<Uint8List?> image = ref.watch(
      assetThumbnailProvider(asset.id),
    );

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 700),
      child: KeyedSubtree(
        key: ValueKey<String>(asset.id),
        child: image.when(
          data: (Uint8List? bytes) {
            if (bytes == null) {
              return AmbientFallbackBackdrop(isLoading: isLoading);
            }
            return _MemoryImageBackdrop(bytes: bytes);
          },
          loading: () => const AmbientFallbackBackdrop(isLoading: true),
          error: (_, __) => const AmbientFallbackBackdrop(isLoading: false),
        ),
      ),
    );
  }
}

class _MemoryImageBackdrop extends StatelessWidget {
  const _MemoryImageBackdrop({required this.bytes});

  final Uint8List bytes;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 1.0, end: 1.055),
      duration: const Duration(seconds: 18),
      curve: Curves.easeInOut,
      builder: (BuildContext context, double scale, Widget? child) {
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

class AmbientScrim extends StatelessWidget {
  const AmbientScrim({super.key});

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
