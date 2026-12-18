/// PostgREST returns an embedded relation as an object, a list or null.
List<Map<String, dynamic>> embeddedRows(Object? value) => switch (value) {
      null => const [],
      final Map<String, dynamic> row => [row],
      _ => (value as List<dynamic>).cast<Map<String, dynamic>>(),
    };

/// Picks a trip's cover from its embedded `trip_images` rows.
///
/// Uses the existing `trip_images` columns only: `is_cover`, `sort_order`,
/// `image_url` and `storage_path`. Returns null when there is no image, so
/// callers can show their fallback. [imageUrl] turns a `storage_path` into a
/// public URL.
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
  final direct = cover['image_url'] as String?;
  if (direct != null && direct.isNotEmpty) return direct;
  final path = cover['storage_path'] as String?;
  return path == null || path.isEmpty ? null : imageUrl?.call(path);
}
