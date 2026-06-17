import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../core/constants/app_constants.dart';
import '../features/locations/data/models/location_model.dart';
import '../features/reminders/data/models/reminder_model.dart';

class HiveService {
  HiveService._();
  static final HiveService instance = HiveService._();

  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    await Hive.initFlutter();

    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(ReminderModelAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(LocationModelAdapter());
    }

    await Future.wait([
      Hive.openBox<ReminderModel>(AppConstants.remindersBox),
      Hive.openBox<LocationModel>(AppConstants.locationsBox),
      Hive.openBox(AppConstants.settingsBox),
      Hive.openBox(AppConstants.triggeredBox),
      Hive.openBox(AppConstants.userBox),
    ]);

    _initialized = true;
  }

  Box<ReminderModel> get reminders =>
      Hive.box<ReminderModel>(AppConstants.remindersBox);
  Box<LocationModel> get locations =>
      Hive.box<LocationModel>(AppConstants.locationsBox);
  Box get settings => Hive.box(AppConstants.settingsBox);
  Box get triggered => Hive.box(AppConstants.triggeredBox);
  Box get user => Hive.box(AppConstants.userBox);

  Future<void> clearUserData() async {
    await reminders.clear();
    await locations.clear();
    await triggered.clear();
    await user.clear();
  }
}

final hiveServiceProvider = Provider<HiveService>((ref) => HiveService.instance);
