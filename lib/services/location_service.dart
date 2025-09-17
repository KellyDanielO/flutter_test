import 'dart:io';

import 'package:background_location/background_location.dart';
import 'package:flutter/foundation.dart';
import 'package:open_settings_plus/open_settings_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/material.dart';

class LocationService {
  // Singleton instance
  static final LocationService _instance = LocationService._internal();
  factory LocationService() => _instance;
  LocationService._internal();

  static final androidSettings = OpenSettingsPlusAndroid();
  static final iosSettings = OpenSettingsPlusIOS();
  BuildContext? context;

  // Set context for showing dialogs
  void setContext(BuildContext ctx) {
    context = ctx;
  }

  void _openAppSettings() {
    if (Platform.isAndroid) {
      androidSettings.appSettings();
    } else if (Platform.isIOS) {
      iosSettings.appSettings();
    }
  }

  void _openLocationServices() {
    if (Platform.isAndroid) {
      androidSettings.locationSource();
    } else if (Platform.isIOS) {
      iosSettings.locationServices();
    }
  }

  Future<bool> requestPermission() async {
    // Check if location services are enabled globally
    final serviceEnabled = await Permission.location.serviceStatus;
    if (serviceEnabled.isDisabled) {
      // GPS disabled on device → open system location settings
      _showLocationServicesDialog();
      return false;
    }

    // Request "When in use" first
    var whenInUseStatus = await Permission.locationWhenInUse.status;
    if (whenInUseStatus.isDenied) {
      whenInUseStatus = await Permission.locationWhenInUse.request();
    }

    if (whenInUseStatus.isPermanentlyDenied) {
      _showPermanentlyDeniedDialog("When in Use");
      return false;
    }

    if (!whenInUseStatus.isGranted) {
      _showPermissionDeniedDialog("When in Use");
      return false;
    }

    // Now request "Always" permission
    var alwaysStatus = await Permission.locationAlways.status;
    if (alwaysStatus.isDenied) {
      // Show explanation before requesting "Always" permission
      final shouldRequest = await _showAlwaysPermissionExplanation();
      if (!shouldRequest) return false;

      alwaysStatus = await Permission.locationAlways.request();
    }

    if (alwaysStatus.isPermanentlyDenied) {
      _showPermanentlyDeniedDialog("Always");
      return false;
    }

    if (!alwaysStatus.isGranted) {
      _showPermissionDeniedDialog("Always");
      return false;
    }

    return true;
  }

  Future<bool> _showAlwaysPermissionExplanation() async {
    if (context == null) return true;

    return await showDialog<bool>(
          context: context!,
          builder: (context) => AlertDialog(
            title: const Text("Background Location Access Needed"),
            content: const Text(
              "To track your location even when the app is closed or in the background, "
              "we need 'Always' location permission. This allows us to accurately record "
              "your work hours and locations.\n\n"
              "You can change this later in your device settings.",
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text("Not Now"),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text("Allow"),
              ),
            ],
          ),
        ) ??
        false;
  }

  void _showLocationServicesDialog() {
    if (context == null) {
      _openLocationServices();
      return;
    }

    showDialog(
      context: context!,
      builder: (context) => AlertDialog(
        title: const Text("Location Services Disabled"),
        content: const Text(
          "Your device's location services are turned off. "
          "Please enable location services to use this feature.\n\n"
          "Go to: Settings > Location > Turn On",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _openLocationServices();
            },
            child: const Text("Open Settings"),
          ),
        ],
      ),
    );
  }

  void _showPermanentlyDeniedDialog(String permissionType) {
    if (context == null) {
      _openAppSettings();
      return;
    }

    showDialog(
      context: context!,
      builder: (context) => AlertDialog(
        title: const Text("Permission Required"),
        content: Text(
          "You've previously denied $permissionType location permission. "
          "To use this feature, please enable it in your app settings.\n\n"
          "Go to: Settings > This App > Location > Select 'Always'",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _openAppSettings();
            },
            child: const Text("Open Settings"),
          ),
        ],
      ),
    );
  }

  void _showPermissionDeniedDialog(String permissionType) {
    if (context == null) return;

    showDialog(
      context: context!,
      builder: (context) => AlertDialog(
        title: const Text("Permission Denied"),
        content: Text(
          "You denied $permissionType location permission. "
          "This feature requires location access to work properly.",
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  Future<void> startTracking(
    Function(double lat, double lon) onLocationUpdate,
  ) async {
    try {
      // Ensure permissions are granted
      bool granted = await requestPermission();
      if (!granted) {
        throw Exception("Location permission not granted");
      }

      // Start background service
      await BackgroundLocation.startLocationService(distanceFilter: 15);

      BackgroundLocation.getLocationUpdates((location) {
        if (location.latitude != null && location.longitude != null) {
          onLocationUpdate(location.latitude!, location.longitude!);
        }
      });
    } catch (e) {
      if (kDebugMode) {
        print("Error starting location tracking: $e");
      }
      _showErrorDialog("Failed to start location tracking");
    }
  }

  void _showErrorDialog(String message) {
    if (context == null) return;

    showDialog(
      context: context!,
      builder: (context) => AlertDialog(
        title: const Text("Error"),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("OK"),
          ),
        ],
      ),
    );
  }

  /// Stop background tracking
  Future<void> stopTracking() async {
    try {
      await BackgroundLocation.stopLocationService();
    } catch (e) {
      if (kDebugMode) {
        print("Error stopping location tracking: $e");
      }
    }
  }
}
