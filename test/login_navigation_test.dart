import 'package:flutter_test/flutter_test.dart';
import 'package:tori_mfi_bank/models.dart';
import 'package:tori_mfi_bank/state.dart';
import 'package:tori_mfi_bank/services/profile_service.dart';

class NavigationState extends ToriState {
  @override
  Future<void> loadDashboardData() async {}
  @override
  Future<Map<String, dynamic>> loadMemberProfile({ProfileService? service}) async => {};
}

void main() {
  test('Every login opens Dashboard regardless of the previous selected tab', () {
    final state = NavigationState();
    addTearDown(state.dispose);
    for (final tab in AppNavTab.values) {
      state.navigate(tab);
      AppNavTab? notifiedTab;
      void listener() => notifiedTab = state.tab;
      state.addListener(listener);
      state.login();
      expect(state.loggedIn, true);
      expect(state.tab, AppNavTab.HOME);
      expect(notifiedTab, AppNavTab.HOME);
      state.removeListener(listener);
    }
  });
  test('Logout from Profile resets the selected tab before the next login', () {
    final state = NavigationState();
    addTearDown(state.dispose);
    state.login();
    state.navigate(AppNavTab.PROFILE);
    state.logout();
    expect(state.loggedIn, false);
    expect(state.tab, AppNavTab.HOME);
    state.login();
    expect(state.loggedIn, true);
    expect(state.tab, AppNavTab.HOME);
  });
}
