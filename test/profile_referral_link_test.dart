import 'package:flutter_test/flutter_test.dart';
import 'package:tori_mfi_bank/services/referral_share_service.dart';

void main() {
  test('agent and member links preserve registration type and code', () {
    for (final type in ['membership_agent', 'member']) {
      final link = ReferralShareService.link({'type': type, 'ref': ' A+1 '})!;
      expect(link.path, '/register');
      expect(link.queryParameters, {'type': type, 'ref': 'A+1'});
    }
    expect(ReferralShareService.link(null), isNull);
    expect(ReferralShareService.link({'type': 'membership_agent', 'ref': ''}), isNull);
  });
}
