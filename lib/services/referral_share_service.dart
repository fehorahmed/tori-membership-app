import 'package:flutter/services.dart';
import 'auth_service.dart';

class ReferralShareService {
  static const _channel = MethodChannel('com.tori.membership/share');

  static Uri? link(Map<String, dynamic>? referral) {
    final type = referral?['type'];
    final code = referral?['ref'];
    if ((type != 'member' && type != 'membership_agent') ||
        code is! String || code.trim().isEmpty) return null;
    final base = Uri.parse(ApiConfig.baseUrl);
    return base.replace(path: '/register', queryParameters: {
      'type': type,
      'ref': code.trim(),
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
