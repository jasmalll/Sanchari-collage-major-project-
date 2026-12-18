import 'package:flutter_test/flutter_test.dart';
import 'package:sanchari_core/sanchari_core.dart';

void main() {
  String publicUrl(String path) => 'https://cdn.test/trip-images/$path';

  group('resolveStorageUrl', () {
    test('is null for null, empty and blank paths', () {
      expect(resolveStorageUrl(null, publicUrl), isNull);
      expect(resolveStorageUrl('', publicUrl), isNull);
      expect(resolveStorageUrl('   ', publicUrl), isNull);
    });

    test('builds a url from a bucket path', () {
      expect(resolveStorageUrl('t1/a.jpg', publicUrl),
          'https://cdn.test/trip-images/t1/a.jpg');
    });

    test('keeps full http and https urls without calling the builder', () {
      String boom(String _) => throw StateError('builder must not run');
      expect(resolveStorageUrl('https://x.test/a.jpg', boom),
          'https://x.test/a.jpg');
      expect(resolveStorageUrl('http://x.test/a.jpg', boom),
          'http://x.test/a.jpg');
    });

    test('is null for a bucket path when there is no builder', () {
      expect(resolveStorageUrl('a.jpg', null), isNull);
    });
  });

  group('resolveTripCoverUrl', () {
    test('uses only the live columns (no image_url)', () {
      final url = resolveTripCoverUrl({
        'trip_images': [
          {
            'id': 'i1',
            'trip_id': 't',
            'storage_path': 't/cover.jpg',
            'is_cover': true,
            'sort_order': 0,
            'created_at': '2026-01-01T00:00:00Z',
          },
        ],
      }, publicUrl);
      expect(url, 'https://cdn.test/trip-images/t/cover.jpg');
    });

    test('is null for a missing trip or missing images', () {
      expect(resolveTripCoverUrl(null, publicUrl), isNull);
      expect(resolveTripCoverUrl({'trip_images': <dynamic>[]}, publicUrl),
          isNull);
      expect(resolveTripCoverUrl({}, publicUrl), isNull);
    });

    test('falls back to the trip cover_image_url when no image rows exist', () {
      expect(
        resolveTripCoverUrl({'cover_image_url': 'https://x.test/c.jpg'}, null),
        'https://x.test/c.jpg',
      );
    });

    test('prefers the is_cover row, then the lowest sort_order', () {
      final marked = resolveTripCoverUrl({
        'trip_images': [
          {'storage_path': 'a.jpg', 'sort_order': 0, 'is_cover': false},
          {'storage_path': 'b.jpg', 'sort_order': 1, 'is_cover': true},
        ],
      }, publicUrl);
      expect(marked, endsWith('/b.jpg'));
      final unmarked = resolveTripCoverUrl({
        'trip_images': [
          {'storage_path': 'late.jpg', 'sort_order': 9, 'is_cover': false},
          {'storage_path': 'first.jpg', 'sort_order': 2, 'is_cover': false},
        ],
      }, publicUrl);
      expect(unmarked, endsWith('/first.jpg'));
    });

    test('accepts an embedded object as well as a list', () {
      expect(
        resolveTripCoverUrl({
          'trip_images': {'storage_path': 'a.jpg', 'is_cover': true},
        }, publicUrl),
        'https://cdn.test/trip-images/a.jpg',
      );
    });
  });

  group('TripImage', () {
    final json = <String, dynamic>{
      'id': 'i1',
      'trip_id': 't1',
      'storage_path': 't1/a.jpg',
      'is_cover': true,
      'sort_order': 2,
      'created_at': '2026-01-01T00:00:00.000Z',
    };

    test('round-trips exactly the live columns', () {
      expect(TripImage.fromJson(json).toJson(), json);
      expect(TripImage.fromJson(json).toJson().keys.toSet(), {
        'id',
        'trip_id',
        'storage_path',
        'is_cover',
        'sort_order',
        'created_at',
      });
    });

    test('does not require image_url or alt_text', () {
      final image = TripImage.fromJson({
        'id': 'i2',
        'trip_id': 't1',
        'storage_path': 'a.jpg',
      });
      expect(image.isCover, isFalse);
      expect(image.sortOrder, 0);
      expect(image.toJson().containsKey('image_url'), isFalse);
      expect(image.toJson().containsKey('alt_text'), isFalse);
    });

    test('copyWith clears and replaces values', () {
      final image = TripImage.fromJson(json);
      expect(image.copyWith(isCover: false).isCover, isFalse);
      expect(image.copyWith(createdAt: () => null).createdAt, isNull);
      expect(image.copyWith(), image);
    });
  });

  group('TripSearchFilter', () {
    test('counts only destination and price bounds', () {
      const empty = TripSearchFilter(query: 'goa');
      expect(empty.activeCount, 0);
      final f = empty
          .withDestination('Goa')
          .withMinPrice(1000)
          .withMaxPrice(5000);
      expect(f.activeCount, 3);
      expect(f.withMinPrice(null).activeCount, 2);
      expect(f.withSort(TripSortOption.highestRated).sort,
          TripSortOption.highestRated);
      expect(f.query, 'goa');
    });
  });
}
