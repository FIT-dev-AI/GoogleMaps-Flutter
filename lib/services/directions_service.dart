import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// Service tạo đường đi và polylines
class DirectionsService {
  static final DirectionsService _instance = DirectionsService._internal();
  factory DirectionsService() => _instance;
  DirectionsService._internal();

  /// Tạo polyline đơn giản giữa hai điểm (đường thẳng)
  Polyline createSimplePolyline(
    String polylineId,
    LatLng start,
    LatLng end, {
    Color color = const Color(0xFFFF6B35),
    int width = 5,
  }) {
    return Polyline(
      polylineId: PolylineId(polylineId),
      points: [start, end],
      color: color,
      width: width,
      patterns: [
        PatternItem.dash(20),
        PatternItem.gap(10),
      ],
      startCap: Cap.roundCap,
      endCap: Cap.roundCap,
    );
  }

  /// Tạo polyline cong (mô phỏng đường đi thực tế)
  Polyline createCurvedPolyline(
    String polylineId,
    LatLng start,
    LatLng end, {
    Color color = const Color(0xFFFF6B35),
    int width = 5,
  }) {
    // Tạo các điểm trung gian để tạo đường cong
    final waypoints = _generateWaypoints(start, end);
    
    return Polyline(
      polylineId: PolylineId(polylineId),
      points: waypoints,
      color: color,
      width: width,
      startCap: Cap.roundCap,
      endCap: Cap.roundCap,
      jointType: JointType.round,
    );
  }

  /// Tạo polyline với hiệu ứng gradient
  Polyline createGradientPolyline(
    String polylineId,
    LatLng start,
    LatLng end, {
    Color startColor = const Color(0xFF4CAF50),
    Color endColor = const Color(0xFFFF6B35),
    int width = 6,
  }) {
    final waypoints = _generateWaypoints(start, end);
    
    return Polyline(
      polylineId: PolylineId(polylineId),
      points: waypoints,
      color: startColor, // Sẽ dùng startColor, gradient effect cần custom implementation
      width: width,
      startCap: Cap.roundCap,
      endCap: Cap.roundCap,
      patterns: [
        PatternItem.dot,
        PatternItem.gap(10),
      ],
    );
  }

  /// Tạo nhiều polylines với animation effect
  List<Polyline> createAnimatedPolylines(
    String baseId,
    LatLng start,
    LatLng end,
    int segments, {
    Color color = const Color(0xFFFF6B35),
    int width = 4,
  }) {
    final waypoints = _generateWaypoints(start, end);
    final List<Polyline> polylines = [];
    
    final segmentSize = (waypoints.length / segments).ceil();
    
    for (int i = 0; i < segments; i++) {
      final startIndex = i * segmentSize;
      final endIndex = math.min((i + 1) * segmentSize, waypoints.length);
      
      if (startIndex < waypoints.length) {
        final segmentPoints = waypoints.sublist(startIndex, endIndex);
        
        polylines.add(
          Polyline(
            polylineId: PolylineId('${baseId}_segment_$i'),
            points: segmentPoints,
            color: color.withValues(alpha: 0.7 - (i * 0.1)), // Fade effect
            width: width,
            startCap: Cap.roundCap,
            endCap: Cap.roundCap,
          ),
        );
      }
    }
    
    return polylines;
  }

  /// Tính toán khoảng cách và thời gian ước tính
  Map<String, dynamic> calculateRouteInfo(LatLng start, LatLng end) {
    final distance = _calculateDistance(
      start.latitude,
      start.longitude,
      end.latitude,
      end.longitude,
    );
    
    // Tốc độ trung bình trong thành phố: 25 km/h
    final estimatedTime = (distance / 25 * 60).round(); // phút
    
    return {
      'distance': distance,
      'distanceText': '${distance.toStringAsFixed(1)} km',
      'duration': estimatedTime,
      'durationText': '$estimatedTime phút',
    };
  }

  /// Tạo các điểm trung gian để tạo đường cong tự nhiên
  List<LatLng> _generateWaypoints(LatLng start, LatLng end) {
    final List<LatLng> waypoints = [start];
    
    // Tạo 3-5 điểm trung gian để đường đi trông tự nhiên hơn
    final latDiff = end.latitude - start.latitude;
    final lngDiff = end.longitude - start.longitude;
    
    // Thêm một chút offset để tạo đường cong
    final midLat = start.latitude + (latDiff * 0.5);
    final midLng = start.longitude + (lngDiff * 0.5);
    
    // Tạo điểm cong (offset vuông góc với đường thẳng)
    final offset = math.max(latDiff.abs(), lngDiff.abs()) * 0.1;
    final curvePoint1 = LatLng(
      midLat + offset * 0.5,
      midLng - offset * 0.3,
    );
    
    final curvePoint2 = LatLng(
      midLat - offset * 0.3,
      midLng + offset * 0.5,
    );
    
    // Thêm các điểm trung gian
    waypoints.addAll([
      LatLng(start.latitude + latDiff * 0.25, start.longitude + lngDiff * 0.25),
      curvePoint1,
      LatLng(start.latitude + latDiff * 0.5, start.longitude + lngDiff * 0.5),
      curvePoint2,
      LatLng(start.latitude + latDiff * 0.75, start.longitude + lngDiff * 0.75),
    ]);
    
    waypoints.add(end);
    return waypoints;
  }

  /// Tính khoảng cách giữa hai điểm (Haversine formula)
  double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    const double earthRadius = 6371; // km
    
    final dLat = _degreesToRadians(lat2 - lat1);
    final dLon = _degreesToRadians(lon2 - lon1);
    
    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_degreesToRadians(lat1)) *
            math.cos(_degreesToRadians(lat2)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    
    return earthRadius * c;
  }

  double _degreesToRadians(double degrees) {
    return degrees * (math.pi / 180);
  }
}
