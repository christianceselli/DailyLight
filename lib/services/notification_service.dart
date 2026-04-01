import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  NotificationService._();

  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  static const String _channelId = 'event_reminders';
  static const String _channelName = 'Event reminders';
  static const String _channelDescription =
      'Notifications for upcoming planner events';

  Future<void> init() async {
    await _configureLocalTimeZone();

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');

    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: false,
      requestBadgePermission: false,
      requestSoundPermission: false,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await flutterLocalNotificationsPlugin.initialize(initSettings);

    await _createAndroidChannel();
    await requestPermissions();
  }

  Future<void> _configureLocalTimeZone() async {
    tz.initializeTimeZones();

    try {
      final timezoneName = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(timezoneName));
    } catch (e) {
      debugPrint('Could not get local timezone, fallback to UTC: $e');
      tz.setLocalLocation(tz.getLocation('UTC'));
    }
  }

  Future<void> _createAndroidChannel() async {
    const androidChannel = AndroidNotificationChannel(
      _channelId,
      _channelName,
      description: _channelDescription,
      importance: Importance.high,
    );

    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(androidChannel);
  }

  Future<void> requestPermissions() async {
    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();

    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );

    await flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<
            MacOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        );
  }

  int _notificationId(int eventId, int offsetCode) {
    return (eventId * 10) + offsetCode;
  }

  Future<void> cancelEventNotifications(int eventId) async {
    await flutterLocalNotificationsPlugin.cancel(_notificationId(eventId, 1));
    await flutterLocalNotificationsPlugin.cancel(_notificationId(eventId, 2));
    await flutterLocalNotificationsPlugin.cancel(_notificationId(eventId, 3));
    await flutterLocalNotificationsPlugin.cancel(_notificationId(eventId, 4));
  }

  Future<void> scheduleNotificationsForEvent({
    required int eventId,
    required String title,
    String? description,
    required DateTime eventDate,
  }) async {
    await cancelEventNotifications(eventId);

    final schedules = <_ReminderSchedule>[
      _ReminderSchedule(
        id: _notificationId(eventId, 1),
        scheduledAt: eventDate.subtract(const Duration(days: 7)),
        title: 'Upcoming event in 1 week',
        body: '$title is coming up in one week.',
      ),
      _ReminderSchedule(
        id: _notificationId(eventId, 2),
        scheduledAt: eventDate.subtract(const Duration(days: 3)),
        title: 'Upcoming event in 3 days',
        body: '$title is coming up in 3 days.',
      ),
      _ReminderSchedule(
        id: _notificationId(eventId, 3),
        scheduledAt: eventDate.subtract(const Duration(days: 1)),
        title: 'Upcoming event tomorrow',
        body: '$title is tomorrow.',
      ),
      _ReminderSchedule(
        id: _notificationId(eventId, 4),
        scheduledAt: eventDate.subtract(const Duration(hours: 2)),
        title: 'Upcoming event in 2 hours',
        body: '$title starts in 2 hours.',
      ),
    ];

    for (final item in schedules) {
      if (item.scheduledAt.isAfter(DateTime.now())) {
        await _scheduleSingleNotification(
          id: item.id,
          title: item.title,
          body: description != null && description.trim().isNotEmpty
              ? '${item.body}\n${description.trim()}'
              : item.body,
          scheduledAt: item.scheduledAt,
          payload: 'event_$eventId',
        );
      }
    }
  }

  Future<void> _scheduleSingleNotification({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledAt,
    String? payload,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      _channelId,
      _channelName,
      channelDescription: _channelDescription,
      importance: Importance.high,
      priority: Priority.high,
    );

    const iosDetails = DarwinNotificationDetails();

    const details = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    final tzDate = tz.TZDateTime.from(scheduledAt, tz.local);

    await flutterLocalNotificationsPlugin.zonedSchedule(
      id,
      title,
      body,
      tzDate,
      details,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      payload: payload,
    );
  }
}

class _ReminderSchedule {
  final int id;
  final DateTime scheduledAt;
  final String title;
  final String body;

  _ReminderSchedule({
    required this.id,
    required this.scheduledAt,
    required this.title,
    required this.body,
  });
}