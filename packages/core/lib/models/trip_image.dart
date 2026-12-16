import 'package:freezed_annotation/freezed_annotation.dart';

part 'trip_image.freezed.dart';
part 'trip_image.g.dart';

@freezed
abstract class TripImage with _$TripImage {
  const factory TripImage({
    required String id,
    required String tripId,
    required String storagePath,
    String? imageUrl,
    String? altText,
    @Default(0) int sortOrder,
    @Default(false) bool isCover,
    DateTime? createdAt,
  }) = _TripImage;

  factory TripImage.fromJson(Map<String, dynamic> json) => _$TripImageFromJson(json);
}
