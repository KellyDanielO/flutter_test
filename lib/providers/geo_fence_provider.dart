import 'package:flutter/foundation.dart';
import '../models/geo_fence.dart' show GeoFence;
import '../utils/tracking_manager.dart' show TrackingManager;

class GeoFenceProvider extends ChangeNotifier {
  final TrackingManager _trackingManager = TrackingManager();
  List<GeoFence> _fences = [];

  GeoFenceProvider() {
    loadFences();
  }

  List<GeoFence> get fences => _fences;

  Future<void> loadFences() async {
    _fences = await _trackingManager.getGeoFences();
    notifyListeners();
  }

  Future<void> addFence(GeoFence fence) async {
    await _trackingManager.addGeoFence(fence);

    await loadFences();
  }

  Future<void> removeFence(String id) async {
    await _trackingManager.removeGeoFence(id);
    await loadFences();
  }

  Future<void> updateFence(GeoFence updatedFence) async {
    await removeFence(updatedFence.id);
    await addFence(updatedFence);
  }
}
