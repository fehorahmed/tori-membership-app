import 'package:flutter/services.dart';
import 'auth_service.dart';

class ReferralShareService {
  static const _channel = MethodChannel('com.tori.membership/share');

  static Uri link(String memberNo) {
    final code = memberNo.trim();
    if (code.isEmpty) throw StateError('Referral ID is not assigned');
    final base = Uri.parse(ApiConfig.baseUrl);
    return base.replace(path: '/register', queryParameters: {
      'type': 'member',
      'ref': code,
    }, fragment: '');
  }

  static Future<bool> share(String message) async {
    try {
      await _channel.invokeMethod<void>('shareText', {'text': message});
      return true;
    } on MissingPluginException {
      await Clipboard.setData(ClipboardData(text: message));
      return false;
    }
  }
}
