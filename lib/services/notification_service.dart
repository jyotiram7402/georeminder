import 'dart:io';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';

import '../core/constants/app_constants.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _local =
      FlutterLocalNotificationsPlugin();

  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;

    const initSettings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );

    await _local.initialize(initSettings);

    final android =
        _local.resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();

    await android?.createNotificationChannel(
      const AndroidNotificationChannel(
        AppConstants.geofenceChannelId,
        'Geofence reminders',
        description: 'Triggered when you arrive near a saved place',
        importance: Importance.high,
      ),
    );
    await android?.createNotificationChannel(
      const AndroidNotificationChannel(
        AppConstants.defaultChannelId,
        'General notifications',
        description: 'GeoReminder general updates',
        importance: Importance.defaultImportance,
      ),
    );

    await _initFcm();

    _initialized = true;
  }

  Future<void> _initFcm() async {
    final messaging = FirebaseMessaging.instance;
    await messaging.setForegroundNotificationPresentationOptions(
      alert: true,
      badge: true,
      sound: true,
    );
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      final notification = message.notification;
      if (notification != null) {
        showLocal(
          id: message.hashCode,
          title: notification.title ?? AppConstants.appName,
          body: notification.body ?? '',
        );
      }
    });
  }

  Future<bool> requestPermissions() async {
    bool granted = true;
    if (Platform.isAndroid) {
      final status = await Permission.notification.request();
      granted = status.isGranted;
    } else if (Platform.isIOS) {
      final settings = await FirebaseMessaging.instance.requestPermission();
      granted = settings.authorizationStatus == AuthorizationStatus.authorized;
    }
    return granted;
  }

  Future<void> showLocal({
    required int id,
    required String title,
    required String body,
    String channelId = AppConstants.defaultChannelId,
    String? payload,
  }) async {
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        channelId == AppConstants.geofenceChannelId
            ? 'Geofence reminders'
            : 'General notifications',
        channelDescription: 'GeoReminder notifications',
        importance: Importance.high,
        priority: Priority.high,
        styleInformation: BigTextStyleInformation(body),
        icon: '@mipmap/ic_launcher',
      ),
      iOS: const DarwinNotificationDetails(),
    );
    await _local.show(id, title, body, details, payload: payload);
  }

  Future<void> showGeofenceNotification({
    required int id,
    required String locationName,
    required String task,
  }) async {
    await showLocal(
      id: id,
      title: 'You are near $locationName',
      body: task,
      channelId: AppConstants.geofenceChannelId,
    );
  }

  Future<void> cancelAll() => _local.cancelAll();
}

final notificationServiceProvider =
    Provider<NotificationService>((ref) => NotificationService.instance);
