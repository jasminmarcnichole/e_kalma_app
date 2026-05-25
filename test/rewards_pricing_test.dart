import 'package:flutter_test/flutter_test.dart';

import 'package:e_kalma_app/screens/student/rewards_screen.dart';

void main() {
  test('voucher rewards require premium coin balances', () {
    final voucherRewards = rewards.where((reward) {
      return reward.category == 'Vouchers' && reward.available;
    });

    expect(voucherRewards, isNotEmpty);
    for (final reward in voucherRewards) {
      expect(reward.cost, greaterThanOrEqualTo(1200));
    }
  });
}
