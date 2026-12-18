import 'package:flutter_test/flutter_test.dart';
import 'package:sanchari_core/sanchari_core.dart';

void main() {
  Map<String, dynamic> booking(Object? trips) => {
        'id': 'b',
        'booking_reference': 'TF-1',
        'status': 'confirmed',
        'seats_count': 1,
        'total_amount': 1,
        'trips': trips,
      };

  String publicUrl(String path) => 'https://cdn.test/trip-images/$path';

  test('is null when the trip has no images', () {
    final item = BookingSummaryItem.fromJson(
      booking({'title': 'Hampi', 'destination': 'Hampi', 'trip_images': []}),
      imageUrl: publicUrl,
    );
    expect(item.coverImageUrl, isNull);
  });

  test('is null when the trip is missing', () {
    expect(BookingSummaryItem.fromJson(booking(null)).coverImageUrl, isNull);
  });

  test('prefers the is_cover image and builds a url from storage_path', () {
    final item = BookingSummaryItem.fromJson(
      booking({
        'title': 'Hampi',
        'destination': 'Hampi',
        'trip_images': [
          {'storage_path': 'a.jpg', 'sort_order': 0, 'is_cover': false},
          {'storage_path': 'b.jpg', 'sort_order': 1, 'is_cover': true},
        ],
      }),
      imageUrl: publicUrl,
    );
    expect(item.coverImageUrl, 'https://cdn.test/trip-images/b.jpg');
  });

  test('uses the lowest sort_order when no image is marked cover', () {
    final item = BookingSummaryItem.fromJson(
      booking({
        'trip_images': [
          {'storage_path': 'late.jpg', 'sort_order': 5},
          {'storage_path': 'first.jpg', 'sort_order': 1},
        ],
      }),
      imageUrl: publicUrl,
    );
    expect(item.coverImageUrl, 'https://cdn.test/trip-images/first.jpg');
  });

  test('a storage_path that is already a full url is used as is', () {
    final item = BookingSummaryItem.fromJson(
      booking({
        'trip_images': [
          {'storage_path': 'https://img.test/a.jpg', 'is_cover': true},
        ],
      }),
      imageUrl: publicUrl,
    );
    expect(item.coverImageUrl, 'https://img.test/a.jpg');
  });

  test('storage_path wins; legacy image_url is only a fallback', () {
    final both = BookingSummaryItem.fromJson(
      booking({
        'trip_images': [
          {
            'storage_path': 'a.jpg',
            'image_url': 'https://img.test/legacy.jpg',
            'is_cover': true,
          },
        ],
      }),
      imageUrl: publicUrl,
    );
    expect(both.coverImageUrl, 'https://cdn.test/trip-images/a.jpg');
    final legacyOnly = BookingSummaryItem.fromJson(
      booking({
        'trip_images': [
          {'image_url': 'https://img.test/legacy.jpg', 'is_cover': true},
        ],
      }),
    );
    expect(legacyOnly.coverImageUrl, 'https://img.test/legacy.jpg');
  });

  test('blank storage_path gives null', () {
    final item = BookingSummaryItem.fromJson(
      booking({
        'trip_images': [
          {'storage_path': '  ', 'is_cover': true},
        ],
      }),
      imageUrl: publicUrl,
    );
    expect(item.coverImageUrl, isNull);
  });

  test('stays null without a url builder or when the embed is an object', () {
    final images = {
      'trip_images': {'storage_path': 'a.jpg', 'is_cover': true},
    };
    expect(BookingSummaryItem.fromJson(booking(images)).coverImageUrl, isNull);
    expect(
      BookingSummaryItem.fromJson(booking(images), imageUrl: publicUrl)
          .coverImageUrl,
      'https://cdn.test/trip-images/a.jpg',
    );
  });
}
