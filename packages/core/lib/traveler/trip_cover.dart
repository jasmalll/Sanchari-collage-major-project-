/// PostgREST returns an embedded relation as an object, a list or null.
List<Map<String, dynamic>> embeddedRows(Object? value) => switch (value) {
      null => const [],
      final Map<String, dynamic> row => [row],
      _ => (value as List<dynamic>).cast<Map<String, dynamic>>(),
    };

/// Turns a `trip_images.storage_path` into a displayable URL.
///
/// Returns null when [path] is null or blank. A path that is already a full
/// `http(s)://` URL is returned unchanged; anything else goes through
/// [builder], which is normally the `trip-images` bucket's `getPublicUrl`.
String? resolveStorageUrl(
  String? path,
  String Function(String path)? builder,
) {
  final value = path?.trim();
  if (value == null || value.isEmpty) return null;
  if (value.startsWith('http://') || value.startsWith('https://')) {
    return value;
  }
  return builder?.call(value);
}

/// Picks a trip's cover from its embedded `trip_images` rows.
///
/// The live table has `is_cover`, `sort_order` and `storage_path` (no
/// `image_url` column), so `storage_path` drives the URL through [imageUrl].
/// A legacy `image_url` key is read only when a row has no `storage_path`.
/// Returns null when there is no usable image, so callers show their fallback.
String? resolveTripCoverUrl(
  Map<String, dynamic>? trip,
  String Function(String path)? imageUrl,
) {
  if (trip == null) return null;
  final images = embeddedRows(trip['trip_images']).toList()
    ..sort((a, b) => ((a['sort_order'] as num?) ?? 0)
        .compareTo((b['sort_order'] as num?) ?? 0));
  if (images.isEmpty) return trip['cover_image_url'] as String?;
  final cover = images.firstWhere((i) => i['is_cover'] == true,
      orElse: () => images.first);
  final fromPath = resolveStorageUrl(cover['storage_path'] as String?, imageUrl);
  if (fromPath != null) return fromPath;
  return resolveStorageUrl(cover['image_url'] as String?, null);
}
