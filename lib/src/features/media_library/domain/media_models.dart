class SelectedAlbum {
  const SelectedAlbum({
    required this.id,
    required this.name,
    required this.selectedAt,
  });

  final String id;
  final String name;
  final DateTime selectedAt;
}

class MediaAssetRef {
  const MediaAssetRef({
    required this.id,
    required this.type,
    required this.createdAt,
    required this.thumbnailCacheKey,
  });

  final String id;
  final String type;
  final DateTime createdAt;
  final String thumbnailCacheKey;
}
