import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:photo_manager/photo_manager.dart';

import 'package:living_calendar/src/features/media_library/application/media_library_controller.dart';
import '../widgets/interactive_spring_tap.dart';

class AmbientPhotoPickerSheet extends ConsumerStatefulWidget {
  const AmbientPhotoPickerSheet({super.key});

  @override
  ConsumerState<AmbientPhotoPickerSheet> createState() =>
      _AmbientPhotoPickerSheetState();
}

class _AmbientPhotoPickerSheetState
    extends ConsumerState<AmbientPhotoPickerSheet> {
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
    final MediaLibraryState mediaState = ref.watch(
      mediaLibraryControllerProvider,
    );

    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.86,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              _buildGrabHandle(),
              const SizedBox(height: 14),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      '캘린더에 채울 사진',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF8FE3CF).withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${_selectedIds.length}장 선택',
                      style: const TextStyle(
                        color: Color(0xFF8FE3CF),
                        fontWeight: FontWeight.w800,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                '선택한 사진들이 배경으로 슬라이드 재생됩니다.',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.65),
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: mediaState.assets.isEmpty
                    ? const Center(
                        child: Text(
                          '먼저 앨범을 선택해 주세요.',
                          style: TextStyle(color: Colors.white60),
                        ),
                      )
                    : GridView.builder(
                        itemCount: mediaState.assets.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              mainAxisSpacing: 8,
                              crossAxisSpacing: 8,
                            ),
                        itemBuilder: (BuildContext context, int index) {
                          final AssetEntity asset = mediaState.assets[index];
                          final bool isSelected = _selectedIds.contains(
                            asset.id,
                          );
                          return _SelectablePhotoTile(
                            asset: asset,
                            isSelected: isSelected,
                            onTap: () {
                              setState(() {
                                if (isSelected) {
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
              const SizedBox(height: 14),
              Row(
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () => setState(_selectedIds.clear),
                      icon: const Icon(Icons.select_all_outlined, size: 18),
                      label: const Text('앨범 전체 사용'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF8FE3CF),
                        foregroundColor: const Color(0xFF0C1414),
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () async {
                        await ref
                            .read(mediaLibraryControllerProvider.notifier)
                            .applySelectedPhotos(_selectedIds.toList());
                        if (context.mounted) {
                          Navigator.of(context).pop();
                        }
                      },
                      icon: const Icon(Icons.wallpaper_outlined, size: 18),
                      label: const Text(
                        '적용하기',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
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

class _SelectablePhotoTile extends ConsumerWidget {
  const _SelectablePhotoTile({
    required this.asset,
    required this.isSelected,
    required this.onTap,
  });

  final AssetEntity asset;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final thumbnail = ref.watch(assetGridThumbnailProvider(asset.id));

    return InteractiveSpringTap(
      onTap: onTap,
      scaleFactor: 0.94,
      child: Material(
        color: Colors.white.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(10),
        clipBehavior: Clip.antiAlias,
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
                  color: isSelected
                      ? const Color(0xFF8FE3CF)
                      : Colors.transparent,
                  width: 3,
                ),
                color: isSelected
                    ? Colors.black.withValues(alpha: 0.25)
                    : Colors.transparent,
              ),
            ),
            Positioned(
              right: 6,
              top: 6,
              child: AnimatedScale(
                duration: const Duration(milliseconds: 150),
                scale: isSelected ? 1.0 : 0.85,
                child: Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFF8FE3CF)
                        : Colors.black.withValues(alpha: 0.5),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isSelected ? Icons.check : Icons.add,
                    size: 14,
                    color: isSelected ? const Color(0xFF0C1414) : Colors.white,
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
