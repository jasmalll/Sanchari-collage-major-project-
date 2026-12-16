import 'package:flutter/foundation.dart';

@immutable
class TripImage {
  const TripImage({
    required this.id,
    required this.tripId,
    required this.storagePath,
    this.imageUrl,
    this.altText,
    this.sortOrder = 0,
    this.isCover = false,
    this.createdAt,
  });

  factory TripImage.fromJson(Map<String, dynamic> json) {
    return TripImage(
      id: json['id'] as String,
      tripId: json['trip_id'] as String,
      storagePath: json['storage_path'] as String,
      imageUrl: json['image_url'] as String?,
      altText: json['alt_text'] as String?,
      sortOrder: json['sort_order'] == null ? 0 : (json['sort_order'] as num).toInt(),
      isCover: json['is_cover'] as bool? ?? false,
      createdAt: json['created_at'] == null ? null : DateTime.parse(json['created_at'] as String),
    );
  }

  final String id;
  final String tripId;
  final String storagePath;
  final String? imageUrl;
  final String? altText;
  final int sortOrder;
  final bool isCover;
  final DateTime? createdAt;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'trip_id': tripId,
      'storage_path': storagePath,
      'image_url': imageUrl,
      'alt_text': altText,
      'sort_order': sortOrder,
      'is_cover': isCover,
      'created_at': createdAt?.toIso8601String(),
    };
  }

  /// Nullable fields take a closure, so `() => null` clears the value.
  TripImage copyWith({
    String? id,
    String? tripId,
    String? storagePath,
    ValueGetter<String?>? imageUrl,
    ValueGetter<String?>? altText,
    int? sortOrder,
    bool? isCover,
    ValueGetter<DateTime?>? createdAt,
  }) {
    return TripImage(
      id: id ?? this.id,
      tripId: tripId ?? this.tripId,
      storagePath: storagePath ?? this.storagePath,
      imageUrl: imageUrl != null ? imageUrl() : this.imageUrl,
      altText: altText != null ? altText() : this.altText,
      sortOrder: sortOrder ?? this.sortOrder,
      isCover: isCover ?? this.isCover,
      createdAt: createdAt != null ? createdAt() : this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is TripImage &&
            other.runtimeType == runtimeType &&
            other.id == id &&
            other.tripId == tripId &&
            other.storagePath == storagePath &&
            other.imageUrl == imageUrl &&
            other.altText == altText &&
            other.sortOrder == sortOrder &&
            other.isCover == isCover &&
            other.createdAt == createdAt;
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
        runtimeType,
        id,
        tripId,
        storagePath,
        imageUrl,
        altText,
        sortOrder,
        isCover,
        createdAt,
      ]);
}
