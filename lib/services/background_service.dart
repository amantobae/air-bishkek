import 'package:background_fetch/background_fetch.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:bishkek_air/services/waqi_service.dart';

/// Headless-задача для background_fetch (вызывается в отдельном isolate).
@pragma('vm:entry-point')
void backgroundFetchHeadlessTask(HeadlessTask task) async {
  final taskId = task.taskId;
  final isTimeout = task.timeout;
  if (isTimeout) {
    BackgroundFetch.finish(taskId);
    return;
  }
  try {
    final waqi = WaqiService();
    if (waqi.hasToken) {
      await waqi.fetchByGeo(42.8746, 74.5698);
    }
    waqi.dispose();
  } catch (_) {}
  BackgroundFetch.finish(taskId);
}

/// Фоновое обновление и silent push.
class BackgroundService {
  static Future<void> initialize({
    void Function()? onDataUpdated,
  }) async {
    await BackgroundFetch.configure(
      BackgroundFetchConfig(
        minimumFetchInterval: 15,
        stopOnTerminate: false,
        startOnBoot: true,
        enableHeadless: true,
        requiresBatteryNotLow: false,
        requiresCharging: false,
        requiresStorageNotLow: false,
        requiresDeviceIdle: false,
        requiredNetworkType: NetworkType.ANY,
      ),
      (String taskId) async {
        if (kDebugMode) {
          debugPrint('[BackgroundFetch] task: $taskId');
        }
        onDataUpdated?.call();
        BackgroundFetch.finish(taskId);
      },
      (String taskId) async {
        BackgroundFetch.finish(taskId);
      },
    );

    BackgroundFetch.registerHeadlessTask(backgroundFetchHeadlessTask);

    FirebaseMessaging.onBackgroundMessage(_firebaseBackgroundHandler);
    FirebaseMessaging.onMessage.listen((_) => onDataUpdated?.call());
  }
}

@pragma('vm:entry-point')
Future<void> _firebaseBackgroundHandler(RemoteMessage message) async {
  if (kDebugMode) {
    debugPrint('[FCM] background: ${message.messageId}');
  }
}
