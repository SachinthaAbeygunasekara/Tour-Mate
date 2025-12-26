// import 'dart:convert';
// import 'dart:developer';
// import 'dart:io';
//
// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';
// import 'package:tourmate/utils/app_constants.dart';
//
// @pragma('vm:entry-point')
// Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
//   await CloudService.instance.initLocalNotification();
//   await CloudService.instance.showNotification(message);
// }
//
// class CloudService {
//   CloudService._();
//
//   static final CloudService instance = CloudService._();
//   late FirebaseMessaging _firebaseMessaging;
//
//   final FlutterLocalNotificationsPlugin _localNotification =
//       FlutterLocalNotificationsPlugin();
//   final AndroidNotificationChannel _androidChannel =
//       const AndroidNotificationChannel(
//     'tourMate_channel',
//     'tourMate Notification Channel',
//     description: 'Notification channel for tourMate clients',
//     importance: Importance.high,
//   );
//
//   void handleMessage(RemoteMessage? message) {
//     if (message == null) return;
//   }
//
//   Future<void> _firebaseMessagingBackgroundHandler(
//       RemoteMessage? message) async {
//     print(message?.notification?.title);
//   }
//
//   Future initLocalNotification() async {
//     const IOS = DarwinInitializationSettings(
//       requestAlertPermission: false,
//       requestBadgePermission: false,
//       requestSoundPermission: false,
//     );
//     const android = AndroidInitializationSettings('@mipmap/ic_launcher');
//
//     const settings = InitializationSettings(android: android, iOS: IOS);
//
//     await _localNotification.initialize(
//       settings,
//       onDidReceiveNotificationResponse: (payload) {
//         // final message = RemoteMessage.fromMap(jsonEncode(payload));
//         // handleMessage(message);
//       },
//     );
//
//     await _localNotification
//         .resolvePlatformSpecificImplementation<
//             AndroidFlutterLocalNotificationsPlugin>()
//         ?.createNotificationChannel(_androidChannel);
//   }
//
//   Future initPushNotification() async {
//     await FirebaseMessaging.instance
//         .setForegroundNotificationPresentationOptions(
//             alert: true, badge: true, sound: true);
//
//     FirebaseMessaging.instance.getInitialMessage().then(handleMessage);
//     FirebaseMessaging.onMessageOpenedApp.listen(handleMessage);
//     FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
//     FirebaseMessaging.onMessage.listen(
//       (message) {
//         log(message.data.toString());
//         showNotification(message);
//         // final notification = message.notification;
//         // if (notification == null) return;
//         // _localNotification.show(
//         //     notification.hashCode,
//         //     notification.title,
//         //     notification.body,
//         //     NotificationDetails(
//         //       android: AndroidNotificationDetails(
//         //           _androidChannel.id, _androidChannel.name,
//         //           channelDescription: _androidChannel.description,
//         //           icon: '@mipmap/ic_launcher'),
//         //       iOS: const DarwinNotificationDetails(),
//         //     ),
//         //     payload: jsonEncode(message.toMap()));
//       },
//     );
//   }
//
//   Future<void> showNotification(RemoteMessage message) async {
//     RemoteNotification? notification = message.notification;
//     AndroidNotification? android = message.notification?.android;
//
//     if (notification != null && android != null) {
//       await _localNotification.show(
//           notification.hashCode,
//           notification.title,
//           notification.body,
//           NotificationDetails(
//               android: AndroidNotificationDetails(
//                   _androidChannel.id, _androidChannel.name,
//                   channelDescription: _androidChannel.description,
//                   importance: Importance.high,
//                   priority: Priority.high),
//               iOS: const DarwinNotificationDetails(
//                   presentAlert: true, presentBadge: true, presentSound: true)),
//           payload: message.data.toString());
//     }
//   }
//
//   Future<bool?> getFCMToken() async {
//     await FirebaseMessaging.instance.requestPermission(
//       sound: true,
//       badge: true,
//       alert: true,
//     );
//     const int maxRetries = 3;
//     int retryCount = 0;
//
//     try {
//       _firebaseMessaging = FirebaseMessaging.instance;
//
//       if (Platform.isIOS) {
//         String? apnsToken;
//         while (apnsToken == null && retryCount < maxRetries) {
//           apnsToken = await _firebaseMessaging.getAPNSToken();
//           if (apnsToken == null) {
//             retryCount++;
//             await Future.delayed(Duration(seconds: 2));
//           }
//         }
//
//         if (apnsToken == null) {
//           log("Failed to fetch APNs token after $retryCount retries");
//           return false;
//         }
//       }
//
//       String? token = await _firebaseMessaging.getToken();
//       log("PUSH TOKEN ######################################################### $token");
//
//       if (token != null && token.isNotEmpty) {
//         AppConstants.pushToken = token;
//         //   _appSharedData.setPushToken(token); // You want to add PUSH Token here
//
//         return true;
//       } else {
//         return false;
//       }
//     } catch (e) {
//       return false;
//     }
//   }
//
//   subscribeFCMTopic(String topic) {
//     _firebaseMessaging.subscribeToTopic(topic);
//   }
//
//   unsubscribeFCMTopic(String topic) {
//     _firebaseMessaging.unsubscribeFromTopic(topic);
//   }
// }
