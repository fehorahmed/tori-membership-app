import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tori_mfi_bank/profile.dart';
import 'package:tori_mfi_bank/services/referral_share_service.dart';
import 'package:tori_mfi_bank/state.dart';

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

  testWidgets('Profile displays and copies the referral ID for each role',
      (tester) async {
    String? copied;
    final messenger = tester.binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') {
        copied = (call.arguments as Map)['text'] as String;
      }
      return null;
    });
    addTearDown(
        () => messenger.setMockMethodCallHandler(SystemChannels.platform, null));
    final state = ToriState();
    addTearDown(state.dispose);
    state.profile = state.profile.copyWith(mfiId: 'MEM-102');

    Future<void> pumpProfile() => tester.pumpWidget(
        MaterialApp(home: Scaffold(body: ProfileScreen(state: state))));

    for (final isAgent in [false, true]) {
      state.agent = isAgent ? {'code': 'AG-102'} : null;
      final referralId = isAgent ? 'AG-102' : 'MEM-102';
      await pumpProfile();
      expect(find.text('Your Referral ID: $referralId'), findsOneWidget);
      await tester.tap(find.byTooltip('Copy referral ID'));
      expect(copied, referralId);
    }

    state.agent = {};
    await pumpProfile();
    expect(find.text('Your Referral ID: Not assigned'), findsOneWidget);
    final copyButton = tester.widget<IconButton>(find.byWidgetPredicate(
        (widget) => widget is IconButton && widget.tooltip == 'Copy referral ID'));
    expect(copyButton.onPressed, isNull);
  });
}
