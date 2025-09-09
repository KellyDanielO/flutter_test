import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:intl/intl.dart';
import 'package:geolocator/geolocator.dart';
import '../models/daily_time_stamp.dart' show DailySummary;
import '../models/geo_fence.dart' show GeoFence;

class TrackingManager {
  DateTime? _lastUpdateTime;
  String? _lastZone;
  Timer? _zoneCheckTimer;

  DailySummary? _bufferedSummary;
  List<GeoFence> _geoFences = [];

  final _defaultFences = [
    GeoFence(
      id: 'home',
      name: 'Home',
      latitude: 4.8505646537634055,
      longitude: 7.23067837977895,
      radius: 50,
      category: 'Home',
    ),
    GeoFence(
      id: 'office',
      name: 'Office',
      latitude: 4.848811348141413,
      longitude: 7.228411893962121,
      radius: 50,
      category: 'Office',
    ),
  ];

  static final TrackingManager _instance = TrackingManager._internal();
  factory TrackingManager() => _instance;


  TrackingManager._internal() {
    _loadGeoFences();
  }
  
  Future<void> _loadGeoFences() async {
    try {
      final box = await Hive.openBox<GeoFence>('geo_fences');
      _geoFences = box.values.toList();

      if (kDebugMode) {
        print('Loaded ${_geoFences.length} geo-fences:');
        for (var fence in _geoFences) {
          print(' - ${fence.name} (${fence.latitude}, ${fence.longitude})');
        }
      }

      if (_geoFences.isEmpty) {
        _geoFences = _defaultFences;
        for (var fence in _defaultFences) {
          await box.put(fence.id, fence);
        }
      }
    } catch (e) {
      _geoFences = _defaultFences;
    }
  }

  Future<void> addGeoFence(GeoFence fence) async {
    final box = await Hive.openBox<GeoFence>('geo_fences');
    await box.put(fence.id, fence);
    _geoFences.add(fence);
  }

  Future<void> removeGeoFence(String id) async {
    final box = await Hive.openBox<GeoFence>('geo_fences');
    await box.delete(id);
    _geoFences.removeWhere((fence) => fence.id == id);
  }

  Future<List<GeoFence>> getGeoFences() async {
    if (_geoFences.isEmpty) await _loadGeoFences();
    return _geoFences;
  }

  /// Start periodic ticking so time is tracked even if no location update comes
  void startZoneTimer() {
    _zoneCheckTimer?.cancel();
    _zoneCheckTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (_lastUpdateTime != null && _lastZone != null) {
        final now = DateTime.now();
        if (now.difference(_lastUpdateTime!).inSeconds > 55) {
          final delta = now.difference(_lastUpdateTime!).inSeconds;
          _lastUpdateTime = now;
          _addTimeToBuffer(zone: _lastZone!, seconds: delta);
        }
      }
    });
  }

  void stopZoneTimer() {
    _zoneCheckTimer?.cancel();
    _zoneCheckTimer = null;
  }

  Future<void> onLocationUpdate(double lat, double long) async {
    final now = DateTime.now();
    final zone = _getZone(lat, long);
    if (kDebugMode) {
      print('Location: ($lat, $long) → Zone: "$zone"');
      print('Available fences: ${_geoFences.map((f) => f.name).toList()}');
    }
    if (_lastUpdateTime != null && _lastZone != null) {
      final delta = now.difference(_lastUpdateTime!).inSeconds;
      _addTimeToBuffer(zone: _lastZone!, seconds: delta);
    }

    _lastUpdateTime = now;
    _lastZone = zone;
  }

  String _getZone(double lat, double long) {
    for (var fence in _geoFences) {
      final distance = Geolocator.distanceBetween(
        lat,
        long,
        fence.latitude,
        fence.longitude,
      );

      if (kDebugMode) {
        print(
          'Distance to ${fence.name}: ${distance.toStringAsFixed(2)}m (radius: ${fence.radius}m)',
        );
      }

      if (distance <= fence.radius) {
        if (kDebugMode) {
          print('Inside ${fence.name} zone');
        }
        return fence.name;
      }
    }

    if (kDebugMode) {
      print('Outside all zones, marking as Traveling');
    }
    return "Traveling";
  }

  Future<void> _addTimeToBuffer({
    required String zone,
    required int seconds,
  }) async {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());

    if (_bufferedSummary == null || _bufferedSummary!.date != today) {
      await _loadSummaryForToday();
    }

    _bufferedSummary!.addTime(zone, seconds);

    // Auto-save periodically to prevent data loss
    await _saveBufferToHive();
  }

  Future<void> _loadSummaryForToday() async {
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final box = await Hive.openBox<DailySummary>('summaries');

    _bufferedSummary = box.get(today) ?? DailySummary(date: today);
  }

  Future<void> _captureRemainingTime() async {
    if (_lastUpdateTime != null && _lastZone != null) {
      final now = DateTime.now();
      final delta = now.difference(_lastUpdateTime!).inSeconds;
      if (delta > 0) {
        await _addTimeToBuffer(zone: _lastZone!, seconds: delta);
      }
    }
  }

  Future<void> _saveBufferToHive() async {
    if (_bufferedSummary == null) {
      await _loadSummaryForToday();
    }

    final box = await Hive.openBox<DailySummary>('summaries');
    await box.put(_bufferedSummary!.date, _bufferedSummary!);
  }

  Future<void> flushToHive() async {
    await _captureRemainingTime();

    await _saveBufferToHive();

    _lastUpdateTime = null;
    _lastZone = null;
  }
}
