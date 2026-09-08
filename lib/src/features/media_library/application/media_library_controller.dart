import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:photo_manager/photo_manager.dart';

import '../../../data/app_database.dart';
import '../../../data/database_provider.dart';
import '../domain/media_models.dart';

final StreamProvider<SelectedAlbum?> selectedAlbumProvider =
    StreamProvider<SelectedAlbum?>((ref) {
      return ref.watch(appDatabaseProvider).watchSelectedAlbum();
    });

final StateNotifierProvider<MediaLibraryController, MediaLibraryState>
mediaLibraryControllerProvider =
    StateNotifierProvider<MediaLibraryController, MediaLibraryState>((ref) {
      return MediaLibraryController(ref.watch(appDatabaseProvider))..load();
    });

class MediaLibraryState {
  const MediaLibraryState({
    this.permissionState,
    this.albums = const <AssetPathEntity>[],
    this.assets = const <AssetEntity>[],
    this.selectedAssetIds = const <String>[],
    this.isLoading = false,
    this.message,
  });

  final PermissionState? permissionState;
  final List<AssetPathEntity> albums;
  final List<AssetEntity> assets;
  final List<String> selectedAssetIds;
  final bool isLoading;
  final String? message;

  bool get hasAccess => permissionState?.hasAccess == true;
  bool get isLimited => permissionState == PermissionState.limited;
  List<AssetEntity> get appliedAssets {
    if (selectedAssetIds.isEmpty) {
      return assets;
    }
    final selected = selectedAssetIds.toSet();
    return assets
        .where((asset) => selected.contains(asset.id))
        .toList(growable: false);
  }

  MediaLibraryState copyWith({
    PermissionState? permissionState,
    List<AssetPathEntity>? albums,
    List<AssetEntity>? assets,
    List<String>? selectedAssetIds,
    bool? isLoading,
    String? message,
  }) {
    return MediaLibraryState(
      permissionState: permissionState ?? this.permissionState,
      albums: albums ?? this.albums,
      assets: assets ?? this.assets,
      selectedAssetIds: selectedAssetIds ?? this.selectedAssetIds,
      isLoading: isLoading ?? this.isLoading,
      message: message,
    );
  }
}

class MediaLibraryController extends StateNotifier<MediaLibraryState> {
  MediaLibraryController(this._database) : super(const MediaLibraryState());

  final AppDatabase _database;

  Future<void> load() async {
    state = state.copyWith(isLoading: true);
    final permission = await PhotoManager.requestPermissionExtend();
    if (!permission.hasAccess) {
      state = state.copyWith(
        permissionState: permission,
        isLoading: false,
        message: '사진 접근 권한이 필요합니다.',
      );
      return;
    }

    final albums = await PhotoManager.getAssetPathList(
      type: RequestType.image,
      hasAll: true,
      onlyAll: false,
    );
    final selectedAssetIds = await _database.getSelectedAssetIds();
    state = state.copyWith(
      permissionState: permission,
      albums: albums,
      selectedAssetIds: selectedAssetIds,
      isLoading: false,
      message: permission == PermissionState.limited
          ? '제한된 사진만 표시 중입니다.'
          : null,
    );
    if (albums.isNotEmpty && state.assets.isEmpty) {
      unawaited(selectAlbum(albums.first));
    }
  }

  Future<void> selectAlbum(AssetPathEntity album) async {
    state = state.copyWith(isLoading: true);
    final assets = await album.getAssetListPaged(page: 0, size: 120);
    await _database.saveSelectedAlbum(
      SelectedAlbum(id: album.id, name: album.name, selectedAt: DateTime.now()),
    );
    state = state.copyWith(assets: assets, isLoading: false);
  }

  Future<void> applySelectedPhotos(List<String> assetIds) async {
    final ids = assetIds.toSet().toList(growable: false);
    await _database.saveSelectedAssetIds(ids);
    state = state.copyWith(
      selectedAssetIds: ids,
      message: ids.isEmpty ? '앨범 전체 사진을 표시합니다.' : '${ids.length}장의 사진을 적용했습니다.',
    );
  }

  Future<void> clearSelectedPhotos() {
    return applySelectedPhotos(const <String>[]);
  }

  Future<void> openSettings() {
    return PhotoManager.openSetting();
  }
}

final FutureProviderFamily<Uint8List?, String> assetGridThumbnailProvider =
    FutureProvider.family<Uint8List?, String>((ref, assetId) async {
      final asset = await AssetEntity.fromId(assetId);
      return asset?.thumbnailDataWithSize(
        const ThumbnailSize(360, 360),
        quality: 78,
      );
    });

final FutureProviderFamily<Uint8List?, String> assetThumbnailProvider =
    FutureProvider.family<Uint8List?, String>((ref, assetId) async {
      final asset = await AssetEntity.fromId(assetId);
      return asset?.thumbnailDataWithSize(
        const ThumbnailSize(1600, 1600),
        quality: 92,
      );
    });

const int memoryYearsBack = 3;
const int memoryMaxPerYear = 12;
const int memoryMaxTotal = 36;

final RegExp _memoryDateKeyPattern = RegExp(r'^\d{4}-\d{2}-\d{2}$');

List<(DateTime, DateTime)> memoryDateRanges(
  DateTime today, {
  int yearsBack = memoryYearsBack,
}) {
  return List<(DateTime, DateTime)>.generate(yearsBack, (int i) {
    final int year = today.year - i - 1;
    final int lastDayOfMonth = DateTime(year, today.month + 1, 0).day;
    final int day = today.day > lastDayOfMonth ? lastDayOfMonth : today.day;
    return (
      DateTime(year, today.month, day),
      DateTime(year, today.month, day, 23, 59, 59, 999),
    );
  });
}

final FutureProviderFamily<List<AssetEntity>, String> memoryAssetsProvider =
    FutureProvider.family<List<AssetEntity>, String>((ref, dateKey) async {
      if (!_memoryDateKeyPattern.hasMatch(dateKey)) {
        return const <AssetEntity>[];
      }
      final DateTime today = DateTime.parse(dateKey);
      final List<AssetEntity> memories = <AssetEntity>[];
      for (final (DateTime, DateTime) range in memoryDateRanges(today)) {
        try {
          final List<AssetEntity> found = await PhotoManager.getAssetListRange(
            start: 0,
            end: memoryMaxPerYear,
            type: RequestType.image,
            filterOption: FilterOptionGroup(
              createTimeCond: DateTimeCond(min: range.$1, max: range.$2),
              orders: <OrderOption>[
                const OrderOption(type: OrderOptionType.createDate),
              ],
            ),
          );
          memories.addAll(found);
        } catch (_) {
          // Skip a year whose query failed; remaining years still show.
        }
        if (memories.length >= memoryMaxTotal) {
          break;
        }
      }
      final List<AssetEntity> unique = <String, AssetEntity>{
        for (final AssetEntity asset in memories) asset.id: asset,
      }.values.toList(growable: false);
      unique.sort(
        (AssetEntity a, AssetEntity b) =>
            (b.createDateTime).compareTo(a.createDateTime),
      );
      if (unique.length > memoryMaxTotal) {
        return unique.sublist(0, memoryMaxTotal);
      }
      return unique;
    });
