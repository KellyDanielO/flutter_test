import 'package:flutter/material.dart';

import '../services/location_service.dart' show LocationService;
import '../utils/tracking_manager.dart' show TrackingManager;

class TrackingProvider extends ChangeNotifier {
  bool _isTracking = false;
  bool get isTracking => _isTracking;

  final _locationService = LocationService();
  final _trackingManager = TrackingManager();

  void clockIn() async {
    try {
      final granted = await _locationService.requestPermission();
      if (!granted) return;

      _isTracking = true;
      notifyListeners();
      _trackingManager.startZoneTimer();

      await _locationService.startTracking((lat, long) {
        _trackingManager.onLocationUpdate(lat, long);
      });
    } catch (e) {
      _isTracking = false;
      notifyListeners();
    }
  }

  void clockOut() async {
    try {
      await _trackingManager.flushToHive();

      await _locationService.stopTracking();
      _trackingManager.stopZoneTimer();

      _isTracking = false;
      notifyListeners();
    } catch (e) {
      _isTracking = false;
      notifyListeners();
    }
  }
}
