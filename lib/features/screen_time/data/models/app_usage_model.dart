import 'dart:typed_data';

class AppUsageModel {
  final String appName;
  final String packageName;
  final int totalMinutes;
  final int openCount;
  final String date;

  final Uint8List? icon;

  AppUsageModel({
    required this.appName,
    required this.packageName,
    required this.totalMinutes,
    required this.openCount,
    required this.date,
    this.icon,
  });

  factory AppUsageModel.fromMap(Map<String, dynamic> map) {
    return AppUsageModel(
      appName: map['appName'] ?? '',

      packageName: map['packageName'] ?? '',

      totalMinutes: (map['totalMinutes'] ?? 0).toInt(),

      openCount: (map['openCount'] ?? 0).toInt(),

      date: map['date'] ?? '',

      icon: map['icon'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'appName': appName,
      'packageName': packageName,
      'totalMinutes': totalMinutes,
      'openCount': openCount,
      'date': date,
      'icon': icon,
    };
  }
}
