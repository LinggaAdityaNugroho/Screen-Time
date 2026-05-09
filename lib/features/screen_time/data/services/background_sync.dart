import 'package:firebase_core/firebase_core.dart';
import 'package:workmanager/workmanager.dart';
import 'firebase_service.dart';
import 'usage_service.dart';
import '../../../../firebase_options.dart';

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      await Firebase.initializeApp(
        options: DefaultFirebaseOptions.currentPlatform,
      );

      final usageService = UsageService();
      final firebaseService = FirebaseService();

      final apps = await usageService.getUsageByDate(DateTime.now());

      await firebaseService.syncUsage(apps);

      return Future.value(true);
    } catch (e) {
      print("Background Task Error: $e");
      return Future.value(false);
    }
  });
}
