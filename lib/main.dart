import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:bishkek_air/app.dart';
import 'package:bishkek_air/services/background_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp();
    await FirebaseMessaging.instance.requestPermission();
    await BackgroundService.initialize();
  } catch (_) {
    // Firebase не настроен — приложение работает без push/фона.
  }

  runApp(const CleanAirApp());
}
