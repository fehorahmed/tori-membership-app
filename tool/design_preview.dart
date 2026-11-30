// Visual preview only. Not used by the production app entry point.
import 'package:flutter/material.dart';
import 'package:tori_mfi_bank/main.dart';
import 'package:tori_mfi_bank/models.dart';
import 'package:tori_mfi_bank/state.dart';
import 'package:tori_mfi_bank/registration.dart';
import 'package:tori_mfi_bank/notifications.dart';
import 'package:tori_mfi_bank/ui.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final query = Uri.base.queryParameters;
  final state = ToriState()
    ..loggedIn = query['screen'] != 'login'
    ..kycReminderShown = true
    ..memberProfileLoaded = true
    ..bengali = query['lang'] == 'bn'
    ..theme = query['theme'] == 'dark' ? AppThemeMode.DARK : AppThemeMode.LIGHT
    ..tab = query['screen'] == 'profile' ? AppNavTab.PROFILE : AppNavTab.HOME;
  state.profile = state.profile.copyWith(
      fullName: 'Demo Member',
      photoUrl: '',
      mfiId: '',
      mobileNumber: '',
      email: '');
  runApp(Directionality(
    textDirection: TextDirection.ltr,
    child: ColoredBox(
      color: const Color(0xFFE9EDF5),
      child: Center(
          child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 430),
        child: ['registration', 'notifications'].contains(query['screen'])
            ? MaterialApp(
                debugShowCheckedModeBanner: false,
                theme: buildTheme(state.dark),
                home: query['screen'] == 'registration'
                    ? RegistrationScreen(state: state)
                    : NotificationsScreen(state: state))
            : ToriBankApp(state: state, monitorNetwork: false),
      )),
    ),
  ));
}
