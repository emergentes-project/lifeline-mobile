import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class PhoneLocalNotices {
  final _plugin = FlutterLocalNotificationsPlugin();
  var _ready = false;

  Future<void> show(int id, String message) async {
    if (!_ready) {
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('@mipmap/ic_launcher'),
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
      );
      await _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
      _ready = true;
    }
    if (id.isOdd) await _plugin.cancel(id: id - 1);
    await _plugin.show(
      id: id,
      title: message,
      body: message,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'lifeline_delivery',
          'Envíos',
          channelDescription: 'Consultas guardadas y envíos confirmados',
          onlyAlertOnce: true,
        ),
      ),
    );
  }
}
