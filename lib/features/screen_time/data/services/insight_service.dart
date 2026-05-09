import 'package:intl/intl.dart';

class InsightResult {
  final int totalMinutes;
  final String topApp;
  final int topHour;
  final String habit;
  final String mainSummary;

  InsightResult({
    required this.totalMinutes,
    required this.topApp,
    required this.topHour,
    required this.habit,
    required this.mainSummary,
  });
}

class InsightService {
  InsightResult analyze(List<Map<String, dynamic>> rows) {
    if (rows.isEmpty) {
      return InsightResult(
        totalMinutes: 0,
        topApp: "-",
        topHour: 0,
        habit: "Belum ada data aktivitas hari ini.",
        mainSummary: "Mulai gunakan HP untuk melihat analisa.",
      );
    }

    int total = 0;
    Map<String, int> appMap = {};
    Map<int, int> hourMap = {};

    for (var r in rows) {
      DateTime start = DateTime.fromMillisecondsSinceEpoch(r['start_time']);
      DateTime end = DateTime.fromMillisecondsSinceEpoch(r['end_time']);

      int minutes = end.difference(start).inMinutes;
      if (minutes <= 0) continue;

      total += minutes;

      // 1. Hitung App Terbanyak
      String app = r['package_name'];
      appMap[app] = (appMap[app] ?? 0) + minutes;

      // 2. Hitung Jam Paling Sibuk (Peak Hour)
      DateTime current = start;
      while (current.isBefore(end)) {
        DateTime nextHour = DateTime(
          current.year,
          current.month,
          current.day,
          current.hour + 1,
        );
        DateTime segmentEnd = nextHour.isBefore(end) ? nextHour : end;
        int m = segmentEnd.difference(current).inMinutes;

        hourMap[current.hour] = (hourMap[current.hour] ?? 0) + m;
        current = segmentEnd;
      }
    }

    // Cari Top App
    var topAppEntry = appMap.entries.reduce(
      (a, b) => a.value > b.value ? a : b,
    );
    String topAppId = topAppEntry.key;
    int topAppMinutes = topAppEntry.value;

    // Cari Top Hour
    int topHour = hourMap.entries
        .reduce((a, b) => a.value > b.value ? a : b)
        .key;

    // Format Nama App (Ambil kata terakhir dari package)
    String cleanAppName = topAppId.split('.').last;
    cleanAppName = cleanAppName[0].toUpperCase() + cleanAppName.substring(1);

    // Generate Analisa
    String timeStr = "$topHour:00";
    String habitDescription = _generateTimeHabit(topHour);
    String appInsight = _generateAppInsight(topAppId);

    return InsightResult(
      totalMinutes: total,
      topApp: cleanAppName,
      topHour: topHour,
      habit: "$habitDescription\n$appInsight",
      mainSummary:
          "Penggunaan terbanyak pada jam $timeStr menggunakan aplikasi $cleanAppName selama ${_formatDuration(topAppMinutes)}.",
    );
  }

  String _formatDuration(int minutes) {
    if (minutes >= 60) {
      return "${minutes ~/ 60} jam ${minutes % 60} menit";
    }
    return "$minutes menit";
  }

  String _generateTimeHabit(int topHour) {
    if (topHour >= 22 || topHour <= 3)
      return "Waktu istirahat terganggu aktivitas HP 😴";
    if (topHour >= 4 && topHour <= 6)
      return "Kamu pengguna 'Early Bird', aktif setelah bangun tidur 🌅";
    if (topHour >= 7 && topHour <= 11)
      return "Fokus tinggi pada produktivitas pagi hari ☀️";
    if (topHour >= 12 && topHour <= 14)
      return "Penggunaan HP dominan saat jam istirahat siang 🍱";
    if (topHour >= 15 && topHour <= 17)
      return "Aktivitas meningkat di sore hari ☕";
    if (topHour >= 18 && topHour <= 21)
      return "Waktu santai malam dihabiskan dengan layar HP 🌙";
    return "Pola penggunaan cukup merata sepanjang hari 📱";
  }

  String _generateAppInsight(String app) {
    final lower = app.toLowerCase();
    if (lower.contains("whatsapp"))
      return "Komunikasi chat sangat dominan hari ini 💬";
    if (lower.contains("instagram"))
      return "Cukup banyak menghabiskan waktu scrolling feed 📸";
    if (lower.contains("tiktok"))
      return "Waspada 'doom scrolling' pada video pendek 🎬";
    if (lower.contains("youtube"))
      return "Fokus pada konsumsi konten video/streaming ▶️";
    if (lower.contains("spotify"))
      return "Sering menemani aktivitas dengan musik 🎧";
    if (lower.contains("game") || lower.contains("mobilelegends"))
      return "Waktu bermain game cukup intens 🎮";
    if (lower.contains("chrome") || lower.contains("browser"))
      return "Banyak mencari informasi di internet 🌐";

    return "Aplikasi ini menjadi prioritas utamamu hari ini 📱";
  }
}
