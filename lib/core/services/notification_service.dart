// import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// import 'package:permission_handler/permission_handler.dart';

// class NotificationService {
//   static final FlutterLocalNotificationsPlugin _notif =
//       FlutterLocalNotificationsPlugin();

//   static Future<void> init() async {
//     const androidSettings = AndroidInitializationSettings(
//       '@drawable/ic_notification',
//     );

//     const settings = InitializationSettings(android: androidSettings);

//     await _notif.initialize(settings);

//     await _requestPermission();
//   }

//   static Future<void> _requestPermission() async {
//     await Permission.notification.request();
//   }

//   static Future<void> showLimitWarning(String appName) async {
//     const androidDetails = AndroidNotificationDetails(
//       'limit_channel',
//       'Limit Notifications',
//       importance: Importance.max,
//       priority: Priority.high,
//       icon: '@drawable/ic_notification',
//     );

//     const details = NotificationDetails(android: androidDetails);

//     await _notif.show(
//       DateTime.now().millisecondsSinceEpoch ~/ 1000,
//       "Limit Reached",
//       "$appName sudah melewati batas!",
//       details,
//     );
//   }
// }
