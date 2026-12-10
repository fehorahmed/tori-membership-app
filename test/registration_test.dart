import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tori_mfi_bank/registration.dart';
import 'package:tori_mfi_bank/services/auth_service.dart';
import 'package:tori_mfi_bank/state.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
      'Registration explains website password, verifies OTP, then submits matching app PIN',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final posts = <String, Map<String, dynamic>>{};
    final previous = AuthService.client;
    AuthService.client = MockClient((request) async {
      final path = request.url.path;
      if (path.endsWith('/locations')) {
        final level = request.url.queryParameters['level'];
        return http.Response(
            jsonEncode({
              'success': true,
              'data': [
                if (level == 'districts') {'id': 2, 'name': 'Test District'},
                if (level == 'upazilas') {'id': 3, 'name': 'Test Upazila'},
                if (level == 'areas')
                  {'id': 4, 'value': 'union_4', 'name': 'Test Union'},
                if (level == 'villages') {'id': 5, 'name': 'Test Village'},
              ]
            }),
            200);
      }
      if (request.method == 'GET')
        return http.Response(
            jsonEncode({
              'success': true,
              'data': {
                'divisions': [
                  {'id': 1, 'name': 'Test Division'},
                  {'id': 6, 'name': 'Other Division'}
                ],
                'branches': [
                  {'id': 1, 'name': 'Test Branch', 'code': 'TB'}
                ]
              }
            }),
            200);
      posts[path] = jsonDecode(request.body) as Map<String, dynamic>;
      if (path.endsWith('/initiate'))
        return http.Response(
            jsonEncode({
              'success': true,
              'data': {
                'registration_token': 'registration-secret',
                'resend_wait_seconds': 60
              }
            }),
            200);
      if (path.endsWith('/verify-otp'))
        return http.Response(
            jsonEncode({
              'success': true,
              'data': {'verification_token': 'verified-secret'}
            }),
            200);
      return http.Response(
          jsonEncode(
              {'success': false, 'message': 'Test server declined PIN.'}),
          422);
    });
    addTearDown(() {
      AuthService.client.close();
      AuthService.client = previous;
    });
    final state = ToriState();
    await tester
        .pumpWidget(MaterialApp(home: RegistrationScreen(state: state)));
    await tester.pumpAndSettle();
    expect(
        find.textContaining(
            'This password is required to log in to the website.'),
        findsOneWidget);
    Future<void> enter(String key, String value) async {
      final finder = find.byKey(Key(key));
      await tester.ensureVisible(finder);
      await tester.enterText(finder, value);
    }

    await enter('registration-name', 'Test Member');
    await enter('registration-mobile', '+8801712345678');
    await tester.ensureVisible(find.byKey(const Key('registration-branch')));
    await tester.tap(find.byKey(const Key('registration-branch')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('TB Test Branch').last);
    await tester.pumpAndSettle();
    for (var index = 0; index < 5; index++) {
      final field = find.byKey(Key('registration-location-$index'));
      await tester.ensureVisible(field);
      await tester.tap(field);
      await tester.pumpAndSettle();
      await tester.tap(find
          .text([
            'Test Division',
            'Test District',
            'Test Upazila',
            'Test Union',
            'Test Village'
          ][index])
          .last);
      await tester.pumpAndSettle();
    }
    final divisionField = find.byKey(const Key('registration-location-0'));
    await tester.ensureVisible(divisionField);
    await tester.tap(divisionField);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Other Division').last);
    await tester.pumpAndSettle();
    for (var index = 1; index < 5; index++) {
      final dropdown = tester.widget<DropdownButtonFormField<String>>(
          find.descendant(
              of: find.byKey(Key('registration-location-$index')),
              matching: find.byType(DropdownButtonFormField<String>)));
      expect(dropdown.initialValue, isNull);
    }
    for (var index = 0; index < 5; index++) {
      final field = find.byKey(Key('registration-location-$index'));
      await tester.ensureVisible(field);
      await tester.tap(field);
      await tester.pumpAndSettle();
      await tester.tap(find
          .text([
            'Test Division',
            'Test District',
            'Test Upazila',
            'Test Union',
            'Test Village'
          ][index])
          .last);
      await tester.pumpAndSettle();
    }
    await enter('registration-address', 'House 10, Road 2');
    await tester
        .ensureVisible(find.byKey(const Key('registration-referral-type')));
    await tester.tap(find.byKey(const Key('registration-referral-type')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Employee').last);
    await tester.pumpAndSettle();
    expect(find.text('Employee Username / Code (Optional)'), findsOneWidget);
    await tester.tap(find.byKey(const Key('registration-referral-type')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Agent').last);
    await tester.pumpAndSettle();
    expect(find.text('Agent Code / Member No (Optional)'), findsOneWidget);
    await enter('registration-referral', '10100001');
    await enter('registration-password', 'website-pass-42');
    await enter('registration-password-confirmation', 'website-pass-42');
    await tester.ensureVisible(find.byKey(const Key('registration-consent')));
    await tester.tap(find.byKey(const Key('registration-consent')));
    await tester.ensureVisible(find.text('Send OTP'));
    await tester.tap(find.text('Send OTP'));
    await tester.pumpAndSettle();
    final initiated =
        posts.entries.firstWhere((e) => e.key.endsWith('/initiate')).value;
    expect(initiated['mobile_no'], '01712345678');
    expect(initiated['password'], 'website-pass-42');
    expect(initiated['division_id'], 1);
    expect(initiated['district_id'], 2);
    expect(initiated['upazila_id'], 3);
    expect(initiated['union_id'], 4);
    expect(initiated['village_id'], 5);
    expect(initiated['address'], 'House 10, Road 2');
    expect(initiated['referral_type'], 'membership_agent');
    expect(initiated['referral_code'], '10100001');
    expect(initiated.containsKey('pin'), false);
    expect(state.loggedIn, false);
    await enter('registration-otp', '123456');
    await tester.ensureVisible(find.text('Verify OTP'));
    await tester.tap(find.text('Verify OTP'));
    await tester.pumpAndSettle();
    await enter('registration-pin', '067891');
    await enter('registration-pin-confirmation', '067891');
    await tester.ensureVisible(find.text('Complete Registration'));
    await tester.tap(find.text('Complete Registration'));
    await tester.pumpAndSettle();
    final completed =
        posts.entries.firstWhere((e) => e.key.endsWith('/complete')).value;
    expect(completed['pin'], '067891');
    expect(completed['verification_token'], 'verified-secret');
    expect(completed['registration_token'], 'registration-secret');
    expect(completed.containsKey('password'), false);
    expect(find.text('Test server declined PIN.'), findsOneWidget);
    expect(state.loggedIn, false);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
      'Registration does not submit without consent and matching website passwords',
      (tester) async {
    var writes = 0;
    final previous = AuthService.client;
    AuthService.client = MockClient((request) async {
      if (request.method != 'GET') writes++;
      return http.Response(
          jsonEncode({
            'success': true,
            'data': {
              'branches': [
                {'id': 1, 'name': 'Test', 'code': 'T'}
              ]
            }
          }),
          200);
    });
    addTearDown(() {
      AuthService.client.close();
      AuthService.client = previous;
    });
    await tester
        .pumpWidget(MaterialApp(home: RegistrationScreen(state: ToriState())));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Send OTP'));
    await tester.tap(find.text('Send OTP'));
    await tester.pumpAndSettle();
    expect(writes, 0);
    expect(find.text('Enter your name.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
