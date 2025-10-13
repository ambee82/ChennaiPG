import 'dart:async';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:who_we/service/webservice.dart';
import 'package:who_we/view/pg/state_management/pg_list_state.dart';

final fcmServiceProvider = Provider<FcmService>((ref) {
  final service = FcmService(ref);
  service.init();
  return service;
});

class FcmService {
  final Ref ref;
  StreamSubscription<RemoteMessage>? _onMessageSub;
  StreamSubscription<RemoteMessage>? _onMessageOpenedAppSub;

  FcmService(this.ref);

  void init() {
    FirebaseMessaging.instance.getToken().then((token) async {
      print("FCM Token: $token");
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString("FCM_TOKEN", token ?? '');
    });

    _onMessageSub = FirebaseMessaging.onMessage.listen((message) async {
      print("Received foreground message: ${message.data}");
      await _updateNotificationCount();
    });

    _onMessageOpenedAppSub =
        FirebaseMessaging.onMessageOpenedApp.listen((message) async {
      print("Notification opened: ${message.data}");
      await _updateNotificationCount();
    });
  }

  Future<void> _updateNotificationCount() async {
    final prefs = await SharedPreferences.getInstance();
    final latitude = prefs.getString('Lat');
    final longitude = prefs.getString('Long');
    final role = prefs.getInt('user_role');

    if (role != null && role != 0) {
      final value = await WebService.getHomeNotification(
        role,
        latitude ?? '0.0',
        longitude ?? '0.0',
      );

      ref
          .read(pgListProvider.notifier)
          .setNotificationCount(value.data.notificationCount);
    }
  }

  void dispose() {
    _onMessageSub?.cancel();
    _onMessageOpenedAppSub?.cancel();
  }
}
