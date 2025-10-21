import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:location/location.dart' as loc;

/// Service quản lý vị trí người dùng và permissions
class LocationService {
  static final LocationService _instance = LocationService._internal();
  factory LocationService() => _instance;
  LocationService._internal();

  loc.Location location = loc.Location();
  Position? _currentPosition;
  
  /// Lấy vị trí hiện tại của người dùng
  Future<Position?> getCurrentLocation() async {
    try {
      // Kiểm tra và yêu cầu quyền
      final hasPermission = await _requestLocationPermission();
      if (!hasPermission) {
        throw Exception('Quyền truy cập vị trí bị từ chối');
      }

      // Kiểm tra dịch vụ vị trí
      final serviceEnabled = await _checkLocationService();
      if (!serviceEnabled) {
        throw Exception('Dịch vụ vị trí đã bị tắt');
      }

      // Lấy vị trí hiện tại
      _currentPosition = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
        timeLimit: const Duration(seconds: 10),
      );

      return _currentPosition;
    } catch (e) {
      // Log error (in production, use proper logging framework)
      debugPrint('Lỗi lấy vị trí: $e');
      // Fallback về vị trí mặc định TP.HCM
      _currentPosition = Position(
        latitude: 10.7769,
        longitude: 106.7009,
        timestamp: DateTime.now(),
        accuracy: 0,
        altitude: 0,
        heading: 0,
        speed: 0,
        speedAccuracy: 0,
        altitudeAccuracy: 0,
        headingAccuracy: 0,
      );
      return _currentPosition;
    }
  }

  /// Theo dõi vị trí liên tục
  Stream<Position> watchLocation() {
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10, // Cập nhật khi di chuyển >10m
      ),
    );
  }

  /// Tính khoảng cách giữa hai điểm
  double calculateDistance(
    double startLat,
    double startLng,
    double endLat,
    double endLng,
  ) {
    return Geolocator.distanceBetween(
      startLat,
      startLng,
      endLat,
      endLng,
    ) / 1000; // Chuyển sang km
  }

  /// Kiểm tra và yêu cầu quyền truy cập vị trí
  Future<bool> _requestLocationPermission() async {
    // Kiểm tra quyền hiện tại
    var status = await Permission.location.status;
    
    if (status.isGranted) {
      return true;
    }

    if (status.isDenied) {
      // Yêu cầu quyền
      status = await Permission.location.request();
      return status.isGranted;
    }

    if (status.isPermanentlyDenied) {
      // Mở cài đặt để người dùng cấp quyền thủ công
      await openAppSettings();
      return false;
    }

    return false;
  }

  /// Kiểm tra dịch vụ vị trí có được bật không
  Future<bool> _checkLocationService() async {
    bool serviceEnabled = await location.serviceEnabled();
    if (!serviceEnabled) {
      serviceEnabled = await location.requestService();
    }
    return serviceEnabled;
  }

  /// Lấy vị trí đã cache
  Position? get currentPosition => _currentPosition;

  /// Kiểm tra có vị trí hợp lệ không
  bool get hasValidLocation => _currentPosition != null;
}
