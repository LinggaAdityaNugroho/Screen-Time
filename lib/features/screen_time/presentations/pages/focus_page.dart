import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/focus_time_provider.dart';

class FocusPage extends ConsumerStatefulWidget {
  const FocusPage({super.key});

  @override
  ConsumerState<FocusPage> createState() => _FocusPageState();
}

class _FocusPageState extends ConsumerState<FocusPage> {
  int focusMinutes = 25;
  int breakMinutes = 5;

  int seconds = 1500;
  bool isRunning = false;
  bool isBreak = false;

  Timer? timer;

  String formatTime(int sec) {
    int m = sec ~/ 60;
    int s = sec % 60;
    return "${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}";
  }

  void startTimer() {
    if (isRunning) return;

    setState(() => isRunning = true);

    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (seconds == 0) {
        switchMode();
      } else {
        setState(() => seconds--);
      }
    });
  }

  void pauseTimer() {
    timer?.cancel();
    setState(() => isRunning = false);
  }

  void resetTimer() {
    timer?.cancel();
    setState(() {
      seconds = focusMinutes * 60;
      isRunning = false;
      isBreak = false;
    });
  }

  Future<void> switchMode() async {
    timer?.cancel();

    if (!isBreak) {
      //   // 🔥 TAMBAH KE DASHBOARD (FOCUS TIME)
      ref.read(focusTimeProvider.notifier).state += focusMinutes * 60;

      //   await NotificationService.showLimitAlert(
      //     "Focus selesai! Saatnya break ${breakMinutes} menit ☕",
      //   );
      // } else {
      //   await NotificationService.showLimitAlert("Break selesai! Balik fokus 💪");
    }

    setState(() {
      if (isBreak) {
        seconds = focusMinutes * 60;
        isBreak = false;
      } else {
        seconds = breakMinutes * 60;
        isBreak = true;
      }
      isRunning = false;
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void _setFocusMinutes(int m) {
    setState(() {
      focusMinutes = m;
      if (!isBreak) seconds = m * 60;
    });
  }

  void _setBreakMinutes(int m) {
    setState(() {
      breakMinutes = m;
      if (isBreak) seconds = m * 60;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111319),
      appBar: AppBar(
        title: const Text("Focus Mode"),
        backgroundColor: Colors.transparent,
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),

          // 🔧 SETTINGS
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _timeSelector("Focus", focusMinutes, _setFocusMinutes),
              _timeSelector("Break", breakMinutes, _setBreakMinutes),
            ],
          ),

          const SizedBox(height: 40),

          // 🧠 MODE TEXT
          Text(
            isBreak ? "Break Time ☕" : "Focus Time 🍅",
            style: const TextStyle(color: Colors.white54, fontSize: 16),
          ),

          const SizedBox(height: 20),

          // ⏱ TIMER
          Text(
            formatTime(seconds),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 64,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 40),

          // ▶️ CONTROLS
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed: isRunning ? pauseTimer : startTimer,
                child: Text(isRunning ? "Pause" : "Start"),
              ),
              const SizedBox(width: 10),
              ElevatedButton(onPressed: resetTimer, child: const Text("Reset")),
            ],
          ),
        ],
      ),
    );
  }

  // 🔧 UI SELECTOR
  Widget _timeSelector(String label, int value, Function(int) onChanged) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Colors.white54)),
        DropdownButton<int>(
          value: value,
          dropdownColor: const Color(0xFF1E212A),
          items: [1, 5, 10, 15, 25, 30, 45, 60]
              .map(
                (e) => DropdownMenuItem(
                  value: e,
                  child: Text(
                    "$e min",
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              )
              .toList(),
          onChanged: (val) {
            if (val != null) onChanged(val);
          },
        ),
      ],
    );
  }
}
