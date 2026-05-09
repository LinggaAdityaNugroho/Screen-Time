import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pedometer/pedometer.dart';
import 'package:shared_preferences/shared_preferences.dart';

// STATUS (walking / stopped)
final pedestrianStatusProvider = StreamProvider<PedestrianStatus>((ref) {
  return Pedometer.pedestrianStatusStream;
});

// RAW STEP (total sejak reboot)
final rawStepCountProvider = StreamProvider<StepCount>((ref) {
  return Pedometer.stepCountStream;
});

// ✅ REALTIME STEPS HARI INI (FIXED)
final todayStepsProvider = StreamProvider<int>((ref) async* {
  final prefs = await SharedPreferences.getInstance();

  await for (final stepCount in Pedometer.stepCountStream) {
    int totalNow = stepCount.steps;

    String todayKey =
        "steps_start_${DateTime.now().year}_${DateTime.now().month}_${DateTime.now().day}";

    int? startSteps = prefs.getInt(todayKey);

    if (startSteps == null) {
      await prefs.setInt(todayKey, totalNow);
      yield 0;
      continue;
    }

    // Handle reboot HP
    if (totalNow < startSteps) {
      await prefs.setInt(todayKey, totalNow);
      yield 0;
      continue;
    }

    yield totalNow - startSteps;
  }
});
