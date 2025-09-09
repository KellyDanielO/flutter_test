import 'package:hive/hive.dart';

part 'geo_fence.g.dart';

@HiveType(typeId: 1)
class GeoFence extends HiveObject {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final String name;
  
  @HiveField(2)
  final double latitude;
  
  @HiveField(3)
  final double longitude;
  
  @HiveField(4)
  final double radius;
  
  @HiveField(5)
  final String category;

  GeoFence({
    required this.id,
    required this.name,
    required this.latitude,
    required this.longitude,
    required this.radius,
    required this.category,
  });
}