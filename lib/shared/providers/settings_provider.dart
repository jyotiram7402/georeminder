import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_constants.dart';
import '../../services/hive_service.dart';

class SettingsState {
  final bool notificationsEnabled;

  const SettingsState({this.notificationsEnabled = true});

  SettingsState copyWith({bool? notificationsEnabled}) {
    return SettingsState(
      notificationsEnabled:
          notificationsEnabled ?? this.notificationsEnabled,
    );
  }
}

class SettingsNotifier extends StateNotifier<SettingsState> {
  SettingsNotifier() : super(_readInitial());

  static SettingsState _readInitial() {
    final box = HiveService.instance.settings;
    return SettingsState(
      notificationsEnabled:
          box.get(AppConstants.notificationsKey, defaultValue: true) as bool,
    );
  }

  Future<void> setNotificationsEnabled(bool value) async {
    state = state.copyWith(notificationsEnabled: value);
    await HiveService.instance.settings
        .put(AppConstants.notificationsKey, value);
  }
}

final settingsProvider =
    StateNotifierProvider<SettingsNotifier, SettingsState>((ref) {
  return SettingsNotifier();
});
