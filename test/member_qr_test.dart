import 'package:flutter_test/flutter_test.dart';
import 'package:tori_mfi_bank/services/member_qr.dart';

void main() {
  test('Member and agent identity QR round trips without credentials', () {
    final qr = MemberQr.encode('10100010');
    expect(MemberQr.decode(qr), '10100010');
    expect(Uri.parse(qr).queryParameters.keys, containsAll(['v', 'member_no']));
    expect(Uri.parse(qr).queryParameters.length, 2);
  });
  test('Unrelated, ambiguous and unsupported QR payloads are rejected', () {
    for (final raw in [
      'https://example.com/?member_no=10100010',
      '10100010',
      'tori-member://member?v=2&member_no=10100010',
      'tori-member://member?v=1&member_no=',
      'tori-member://member?v=1&member_no=31&member_no=33',
      'tori-member://branch?v=1&member_no=31',
    ]) {
      expect(() => MemberQr.decode(raw), throwsFormatException);
    }
    expect(() => MemberQr.encode(' '), throwsFormatException);
  });
}
