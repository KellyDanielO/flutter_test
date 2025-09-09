import 'package:hive/hive.dart';

part 'daily_time_stamp.g.dart';

@HiveType(typeId: 0)
class DailySummary extends HiveObject {
  @HiveField(0)
  final String date;

  @HiveField(1)
  final Map<String, int> categorySeconds;

  DailySummary({required this.date, Map<String, int>? categorySeconds})
    : categorySeconds =
          categorySeconds ?? {'Home': 0, 'Office': 0, 'Traveling': 0};

  int get homeSeconds => categorySeconds['Home'] ?? 0;
  int get officeSeconds => categorySeconds['Office'] ?? 0;
  int get travelSeconds => categorySeconds['Traveling'] ?? 0;

  // Helper method to add time to a category
  void addTime(String category, int seconds) {
    categorySeconds[category] = (categorySeconds[category] ?? 0) + seconds;
  }
}
