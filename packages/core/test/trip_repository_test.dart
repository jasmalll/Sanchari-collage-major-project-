import 'package:flutter_test/flutter_test.dart';
import 'package:sanchari_core/sanchari_core.dart';

void main() {
  test('sort options map to columns', () {
    expect(TripSortOption.priceLowToHigh.column, 'base_price');
    expect(TripSortOption.priceLowToHigh.ascending, isTrue);
    expect(TripSortOption.highestRated.ascending, isFalse);
  });

  test('search input cannot inject filter syntax', () {
    expect(sanitizeSearch('a,b(%)'), isNot(contains(RegExp(r'[,()%]'))));
  });
}
