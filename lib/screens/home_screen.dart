import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';

import 'history_screen.dart';
import '../services/location_service.dart';
import '../services/checkin_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.title});

  final String title;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String locationText = 'Fetching location data...';

  double? currentLatitude;
  double? currentLongitude;
  
  static const double allowedLatitude = 1.5336;
  static const double allowedLongitude = 103.6819;
  static const double allowedRadius = 100.0;

  final LocationService _locationService = LocationService();
  
  // 地图控制器，用于遥控地图镜头
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    _getLocation();
  }

  Future<void> _getLocation() async {
    setState(() {
      locationText = 'Fetching location...';
    });

    try {
      final data = await _locationService.getFullLocationData();
      setState(() {
        currentLatitude = data['latitude'];
        currentLongitude = data['longitude'];
        locationText = data['address'];
      });
      
      // 只要获取到新位置，就让地图镜头平滑移动到你这里
      _mapController.move(LatLng(currentLatitude!, currentLongitude!), 16.0);

    } catch (e) {
      setState(() {
        locationText = 'Error: ${e.toString()}';
      });
    }
  }

  Future<void> checkIn() async {
    if (currentLatitude == null || currentLongitude == null) return;

    final distance = Geolocator.distanceBetween(
      currentLatitude!,
      currentLongitude!,
      allowedLatitude,
      allowedLongitude,
    );

    if (distance <= allowedRadius) {
      await CheckInService.addCheckIn(locationText);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Center(child: Text("Check-In Successful"))),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Center(
              child: Text("Check-In Unsuccessful: Outside Allowed Area"),
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: Colors.lightBlue,
        foregroundColor: Colors.white,
      ),
      body: Stack(
        children: [
          FlutterMap(
            // 把控制器绑定给地图
            mapController: _mapController, 
            options: MapOptions(
              // 如果还没定位，默认看南方大学学院
              initialCenter: LatLng(
                currentLatitude ?? allowedLatitude, 
                currentLongitude ?? allowedLongitude,
              ),
              initialZoom: 16.0,
            ),
            children: [
              TileLayer(
                urlTemplate: "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",
                userAgentPackageName: 'com.example.internship_prog2033',
              ),
              CircleLayer(
                circles: [
                  CircleMarker(
                    point: LatLng(currentLatitude ?? allowedLatitude, currentLongitude ?? allowedLongitude),
                    radius: 100,
                    useRadiusInMeter: true, // 这是地理围栏
                    color: Colors.blue.withOpacity(0.15), // 浅蓝色的圆圈
                    borderStrokeWidth: 1.5,
                    borderColor: Colors.blue,
                  ),
                ],
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: LatLng(currentLatitude ?? allowedLatitude, currentLongitude ?? allowedLongitude),
                    width: 30, // 调整蓝点的大小，看得清楚即可，太大了不专业
                    height: 30,
                    child: Center(
                      // ⭐ 关键修改：用嵌套的 Container 来画蓝点
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white, // 白色的外圈，让蓝点更醒目
                          shape: BoxShape.circle,
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black12, // 加上一点点阴影，看起来更有质感
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            )
                          ],
                        ),
                        padding: const EdgeInsets.all(4), // 白边的大小
                        child: Container(
                          decoration: const BoxDecoration(
                            color: Colors.blue, // 中间的蓝点
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),

          Positioned(
            bottom: 30,
            left: 20,
            right: 20,
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.95),
                borderRadius: BorderRadius.circular(15),
                boxShadow: const [
                  BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, 5))
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    locationText,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 14),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 45,
                    child: MaterialButton(
                      onPressed: _getLocation,
                      color: Colors.lightBlue,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      child: const Text('Refresh Location', style: TextStyle(color: Colors.white)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 45,
                    child: MaterialButton(
                      onPressed: checkIn,
                      color: Colors.lightBlue,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      child: const Text('Check In', style: TextStyle(color: Colors.white)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 45,
                    child: MaterialButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const HistoryScreen()),
                        );
                      },
                      color: Colors.lightBlue,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      child: const Text('View History', style: TextStyle(color: Colors.white)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}