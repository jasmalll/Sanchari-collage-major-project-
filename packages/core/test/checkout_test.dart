import 'package:flutter_test/flutter_test.dart';
import 'package:sanchari_core/sanchari_core.dart';

Map<String, dynamic> coupon([Map<String, dynamic> extra = const {}]) => {
      'id': 'c',
      'code': 'SAVE10',
      'discount_type': 'percentage',
      'discount_value': 10,
      'max_discount_amount': 1500,
      'min_order_amount': 5000,
      'valid_from': '2026-01-01T00:00:00Z',
      'valid_until': '2027-01-01T00:00:00Z',
      'usage_limit': 100,
      'used_count': 0,
      'per_user_limit': 1,
      'is_active': true,
      ...extra,
    };

CouponValidationResult apply(Map<String, dynamic> row,
        {num subtotal = 10000, int used = 0}) =>
    evaluateCoupon(row,
        subtotal: subtotal,
        userRedemptions: used,
        now: DateTime.utc(2026, 6));

void main() {
  test('percentage discount, cap and flat discount', () {
    expect(apply(coupon()).discountAmount, 1000);
    expect(apply(coupon(), subtotal: 20000).discountAmount, 1500);
    expect(apply(coupon(), subtotal: 20000).finalSubtotal, 18500);
    final flat = coupon(
        {'discount_type': 'flat', 'discount_value': 9000, 'min_order_amount': 0});
    expect(apply(flat, subtotal: 5000).discountAmount, 5000);
  });

  test('rejects coupons that break a rule', () {
    for (final row in [
      coupon({'is_active': false}),
      coupon({'valid_until': '2026-02-01T00:00:00Z'}),
      coupon({'used_count': 100}),
    ]) {
      expect(() => apply(row), throwsFormatException);
    }
    expect(() => apply(coupon(), subtotal: 4999), throwsFormatException);
    expect(() => apply(coupon(), used: 1), throwsFormatException);
  });

  test('GST is charged on the discounted subtotal', () {
    final fare = FareBreakdown(unitPrice: 5000, seats: 2, discount: 1000);
    expect(fare.subtotal, 10000);
    expect(fare.tax, 450);
    expect(fare.total, 9450);
  });

  test('TravelerInput serialises to the RPC keys', () {
    const traveler = TravelerInput(
        fullName: ' Asha Rao ',
        age: 30,
        gender: 'female',
        phone: '9876543210',
        emergencyContact: '  ');
    expect(traveler.toJson(), {
      'full_name': 'Asha Rao',
      'age': 30,
      'gender': 'female',
      'phone': '9876543210',
      'emergency_contact': null,
    });
  });
}
