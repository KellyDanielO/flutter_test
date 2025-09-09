import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/tracking_provider.dart' show TrackingProvider;
import '../services/location_service.dart' show LocationService;
import 'geo_fence_screen.dart' show GeoFenceScreen;
import 'summary_screen.dart' show SummaryScreen;

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    LocationService().setContext(context);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.detached) {
      final trackingProvider = context.read<TrackingProvider>();
      trackingProvider.clockOut();
    }
  }

  @override
  Widget build(BuildContext context) {
    final trackingProvider = Provider.of<TrackingProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text("Location Tracker")),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 15,
          children: [
            Center(
              child: trackingProvider.isTracking
                  ? ElevatedButton(
                      onPressed: () => trackingProvider.clockOut(),
                      child: const Text("Clock Out"),
                    )
                  : ElevatedButton(
                      onPressed: () => trackingProvider.clockIn(),
                      child: const Text("Clock In"),
                    ),
            ),
            if (!trackingProvider.isTracking)
              ElevatedButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const GeoFenceScreen()),
                  );
                },
                child: const Text("Manage Geo-Fences"),
              ),
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SummaryScreen()),
                );
              },
              child: const Text("View Summary"),
            ),
          ],
        ),
      ),
    );
  }
}
