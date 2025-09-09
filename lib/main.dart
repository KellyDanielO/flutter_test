import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import 'models/daily_time_stamp.dart';
import 'models/geo_fence.dart' show GeoFenceAdapter;
import 'providers/geo_fence_provider.dart' show GeoFenceProvider;
import 'providers/summary_provider.dart' show SummaryProvider;
import 'providers/tracking_provider.dart' show TrackingProvider;
import 'screens/home_screen.dart' show HomeScreen;

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  Hive.registerAdapter(DailySummaryAdapter());
  Hive.registerAdapter(GeoFenceAdapter());
    // await Hive.deleteBoxFromDisk('summaries');
    // await Hive.deleteBoxFromDisk('geo_fences');

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => TrackingProvider()),
        ChangeNotifierProvider(
          create: (context) =>
              GeoFenceProvider(),
        ),
        ChangeNotifierProvider(create: (_) => SummaryProvider()),
      ],
      child: MaterialApp(
        title: 'Flutter Demo',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: theme.colorScheme.primary,
              foregroundColor: theme.colorScheme.onPrimary,
              minimumSize: Size(double.infinity, 50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
