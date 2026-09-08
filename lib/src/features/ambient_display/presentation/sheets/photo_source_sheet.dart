import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:photo_manager/photo_manager.dart';

import 'package:living_calendar/src/features/media_library/application/media_library_controller.dart';
import 'photo_picker_sheet.dart';

class AmbientPhotoSourceSheet extends ConsumerWidget {
  const AmbientPhotoSourceSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final MediaLibraryController controller = ref.read(
      mediaLibraryControllerProvider.notifier,
    );
    final MediaLibraryState mediaState = ref.watch(
      mediaLibraryControllerProvider,
    );

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _buildGrabHandle(),
            const SizedBox(height: 14),
            Text(
              '사진 앨범 적용',
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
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
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFF8FE3CF),
                        foregroundColor: const Color(0xFF0C1414),
                      ),
                      onPressed: mediaState.assets.isEmpty
                          ? null
                          : () {
                              Navigator.of(context).pop();
                              _openPhotoPicker(context);
                            },
                      icon: const Icon(Icons.checklist_rtl),
                      label: Text(
                        mediaState.selectedAssetIds.isEmpty
                            ? '사진 직접 선택'
                            : '${mediaState.selectedAssetIds.length}장 선택됨',
                        style: const TextStyle(fontWeight: FontWeight.w800),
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
              const SizedBox(height: 12),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: mediaState.albums.length,
                  separatorBuilder: (BuildContext _, int __) => Divider(
                    color: Colors.white.withValues(alpha: 0.08),
                    height: 1,
                  ),
                  itemBuilder: (BuildContext context, int index) {
                    final AssetPathEntity album = mediaState.albums[index];
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(
                        Icons.photo_library_outlined,
                        color: Color(0xFF8FE3CF),
                      ),
                      title: Text(
                        album.name,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: FutureBuilder<int>(
                        future: album.assetCountAsync,
                        builder:
                            (
                              BuildContext context,
                              AsyncSnapshot<int> snapshot,
                            ) {
                              final int? count = snapshot.data;
                              return Text(
                                count == null ? '사진 수 확인 중' : '$count개의 사진',
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.6),
                                ),
                              );
                            },
                      ),
                      trailing: const Icon(
                        Icons.chevron_right,
                        color: Colors.white54,
                      ),
                      onTap: () async {
                        await controller.selectAlbum(album);
                        if (context.mounted) {
                          Navigator.of(context).pop();
                          _openPhotoPicker(context);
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

  void _openPhotoPicker(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: false,
      backgroundColor: const Color(0xFF101414),
      builder: (BuildContext _) => const AmbientPhotoPickerSheet(),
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
        const Text(
          '사진을 기기 외부로 복사하지 않고 선택한 앨범의 식별자만 안전하게 저장합니다.',
          style: TextStyle(color: Colors.white70),
        ),
        const SizedBox(height: 14),
        FilledButton.icon(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF8FE3CF),
            foregroundColor: const Color(0xFF0C1414),
          ),
          onPressed: onRequest,
          icon: const Icon(Icons.lock_open_outlined),
          label: const Text(
            '사진 권한 허용하기',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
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
