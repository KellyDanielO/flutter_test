import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';
import '../models/daily_time_stamp.dart' show DailySummary;

class SummaryProvider extends ChangeNotifier {
  DailySummary? todaySummary;
  List<DailySummary> allSummaries = [];
  late Box<DailySummary> _box;

  SummaryProvider() {
    _init();
  }

  Future<void> _init() async {
    _box = await Hive.openBox<DailySummary>('summaries');
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());

    todaySummary = _box.get(today);
    _updateSummariesList();

    _box.watch().listen((_) {
      _updateSummariesList();
      notifyListeners();
    });

    notifyListeners();
  }

  void _updateSummariesList() {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    todaySummary = _box.get(today);
    allSummaries = _box.values.cast<DailySummary>().toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  String formatTime(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    // final s = seconds % 60;
    return "${h}h ${m}m";
  }

}