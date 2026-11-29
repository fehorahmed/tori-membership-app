/// Public identity only. A scan never authorizes a financial transaction.
class MemberQr {
  static String encode(String memberNo) {
    final code = memberNo.trim();
    if (code.isEmpty || code.length > 64) {
      throw const FormatException('Invalid member ID');
    }
    return Uri(scheme: 'tori-member', host: 'member', queryParameters: {
      'v': '1',
      'member_no': code,
    }).toString();
  }

  static String decode(String raw) {
    final uri = Uri.tryParse(raw.trim());
    if (uri == null || uri.scheme != 'tori-member' || uri.host != 'member' ||
        uri.path.isNotEmpty || uri.fragment.isNotEmpty ||
        uri.queryParametersAll['v']?.length != 1 ||
        uri.queryParameters['v'] != '1' ||
        uri.queryParametersAll['member_no']?.length != 1) {
      throw const FormatException('Not a Tori Member QR');
    }
    final code = uri.queryParameters['member_no']?.trim() ?? '';
    if (code.isEmpty || code.length > 64) {
      throw const FormatException('Invalid member ID');
    }
    return code;
  }
}
