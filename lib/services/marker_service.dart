import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../models/restaurant.dart';

/// Service tạo custom markers cho bản đồ
class MarkerService {
  static final MarkerService _instance = MarkerService._internal();
  factory MarkerService() => _instance;
  MarkerService._internal();

  /// Cache để lưu các BitmapDescriptor đã tạo
  final Map<String, BitmapDescriptor> _markerCache = {};

  /// Tạo marker cho nhà hàng với custom icon
  Future<Marker> createRestaurantMarker(
    Restaurant restaurant, {
    VoidCallback? onTap,
  }) async {
    final icon = await _getRestaurantIcon(restaurant);
    
    return Marker(
      markerId: MarkerId(restaurant.id),
      position: LatLng(restaurant.latitude, restaurant.longitude),
      icon: icon,
      infoWindow: InfoWindow(
        title: '${restaurant.emoji} ${restaurant.name}',
        snippet: '${restaurant.cuisine} • ${restaurant.rating}⭐ • ${restaurant.priceRange}',
      ),
      onTap: onTap,
    );
  }

  /// Tạo marker cho vị trí người dùng
  Future<Marker> createUserLocationMarker(
    LatLng position, {
    double accuracy = 0,
  }) async {
    final icon = await _getUserLocationIcon();
    
    return Marker(
      markerId: const MarkerId('user_location'),
      position: position,
      icon: icon,
      infoWindow: const InfoWindow(
        title: 'Vị trí của bạn',
        snippet: 'Bạn đang ở đây',
      ),
      anchor: const Offset(0.5, 0.5), // Căn giữa marker
    );
  }

  /// Tạo marker được highlight (khi được chọn)
  Future<Marker> createHighlightedMarker(
    Restaurant restaurant, {
    VoidCallback? onTap,
  }) async {
    final icon = await _getHighlightedIcon(restaurant);
    
    return Marker(
      markerId: MarkerId('${restaurant.id}_highlighted'),
      position: LatLng(restaurant.latitude, restaurant.longitude),
      icon: icon,
      infoWindow: InfoWindow(
        title: '${restaurant.emoji} ${restaurant.name} ⭐',
        snippet: '${restaurant.cuisine} • ${restaurant.rating}⭐ • ${restaurant.priceRange}',
      ),
      onTap: onTap,
      // zIndex deprecated, removed
    );
  }

  /// Lấy icon cho nhà hàng dựa trên loại
  Future<BitmapDescriptor> _getRestaurantIcon(Restaurant restaurant) async {
    final cacheKey = 'restaurant_${restaurant.markerColor}';
    
    if (_markerCache.containsKey(cacheKey)) {
      return _markerCache[cacheKey]!;
    }

    BitmapDescriptor icon;
    
    switch (restaurant.markerColor.toLowerCase()) {
      case 'red':
        icon = await _createCustomIcon(
          restaurant.emoji,
          Colors.red,
          Colors.white,
        );
        break;
      case 'orange':
        icon = await _createCustomIcon(
          restaurant.emoji,
          Colors.orange,
          Colors.white,
        );
        break;
      case 'green':
        icon = await _createCustomIcon(
          restaurant.emoji,
          Colors.green,
          Colors.white,
        );
        break;
      case 'pink':
        icon = await _createCustomIcon(
          restaurant.emoji,
          Colors.pink,
          Colors.white,
        );
        break;
      case 'yellow':
        icon = await _createCustomIcon(
          restaurant.emoji,
          Colors.amber,
          Colors.black87,
        );
        break;
      case 'brown':
        icon = await _createCustomIcon(
          restaurant.emoji,
          Colors.brown,
          Colors.white,
        );
        break;
      default:
        icon = BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed);
    }

    _markerCache[cacheKey] = icon;
    return icon;
  }

  /// Lấy icon cho vị trí người dùng
  Future<BitmapDescriptor> _getUserLocationIcon() async {
    const cacheKey = 'user_location';
    
    if (_markerCache.containsKey(cacheKey)) {
      return _markerCache[cacheKey]!;
    }

    final icon = await _createUserLocationIcon();
    _markerCache[cacheKey] = icon;
    return icon;
  }

  /// Lấy icon highlighted
  Future<BitmapDescriptor> _getHighlightedIcon(Restaurant restaurant) async {
    final cacheKey = 'highlighted_${restaurant.markerColor}';
    
    if (_markerCache.containsKey(cacheKey)) {
      return _markerCache[cacheKey]!;
    }

    final icon = await _createHighlightedIcon(restaurant);
    _markerCache[cacheKey] = icon;
    return icon;
  }

  /// Tạo custom icon với emoji và màu nền
  Future<BitmapDescriptor> _createCustomIcon(
    String emoji,
    Color backgroundColor,
    Color textColor,
  ) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    final size = 120.0;

    // Vẽ nền tròn
    final backgroundPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.fill;
    
    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4;

    canvas.drawCircle(
      Offset(size / 2, size / 2),
      size / 2 - 2,
      backgroundPaint,
    );

    canvas.drawCircle(
      Offset(size / 2, size / 2),
      size / 2 - 2,
      borderPaint,
    );

    // Vẽ emoji
    final textPainter = TextPainter(
      text: TextSpan(
        text: emoji,
        style: TextStyle(
          fontSize: size * 0.5,
          color: textColor,
        ),
      ),
      textDirection: TextDirection.ltr,
    );

    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        (size - textPainter.width) / 2,
        (size - textPainter.height) / 2,
      ),
    );

    final picture = recorder.endRecording();
    final image = await picture.toImage(size.toInt(), size.toInt());
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);

    return BitmapDescriptor.bytes(bytes!.buffer.asUint8List());
  }

  /// Tạo icon cho vị trí người dùng
  Future<BitmapDescriptor> _createUserLocationIcon() async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    const size = 80.0;

    // Vẽ vòng tròn ngoài (accuracy circle)
    final outerPaint = Paint()
      ..color = Colors.blue.withValues(alpha: 0.3)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(
      const Offset(size / 2, size / 2),
      size / 2,
      outerPaint,
    );

    // Vẽ vòng tròn trong (vị trí chính xác)
    final innerPaint = Paint()
      ..color = Colors.blue
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    canvas.drawCircle(
      const Offset(size / 2, size / 2),
      size / 4,
      innerPaint,
    );

    canvas.drawCircle(
      const Offset(size / 2, size / 2),
      size / 4,
      borderPaint,
    );

    final picture = recorder.endRecording();
    final image = await picture.toImage(size.toInt(), size.toInt());
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);

    return BitmapDescriptor.bytes(bytes!.buffer.asUint8List());
  }

  /// Tạo icon highlighted với hiệu ứng glow
  Future<BitmapDescriptor> _createHighlightedIcon(Restaurant restaurant) async {
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    const size = 140.0;

    // Vẽ hiệu ứng glow
    final glowPaint = Paint()
      ..color = const Color(0xFFFF6B35).withValues(alpha: 0.6)
      ..style = PaintingStyle.fill
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    canvas.drawCircle(
      const Offset(size / 2, size / 2),
      size / 2 - 5,
      glowPaint,
    );

    // Vẽ nền chính
    Color backgroundColor;
    switch (restaurant.markerColor.toLowerCase()) {
      case 'red':
        backgroundColor = Colors.red;
        break;
      case 'orange':
        backgroundColor = Colors.orange;
        break;
      case 'green':
        backgroundColor = Colors.green;
        break;
      case 'pink':
        backgroundColor = Colors.pink;
        break;
      case 'yellow':
        backgroundColor = Colors.amber;
        break;
      case 'brown':
        backgroundColor = Colors.brown;
        break;
      default:
        backgroundColor = Colors.red;
    }

    final backgroundPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.fill;
    
    final borderPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5;

    canvas.drawCircle(
      const Offset(size / 2, size / 2),
      size / 3,
      backgroundPaint,
    );

    canvas.drawCircle(
      const Offset(size / 2, size / 2),
      size / 3,
      borderPaint,
    );

    // Vẽ emoji
    final textPainter = TextPainter(
      text: TextSpan(
        text: restaurant.emoji,
        style: TextStyle(
          fontSize: size * 0.35,
          color: Colors.white,
        ),
      ),
      textDirection: TextDirection.ltr,
    );

    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(
        (size - textPainter.width) / 2,
        (size - textPainter.height) / 2,
      ),
    );

    final picture = recorder.endRecording();
    final image = await picture.toImage(size.toInt(), size.toInt());
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);

    return BitmapDescriptor.bytes(bytes!.buffer.asUint8List());
  }

  /// Xóa cache markers
  void clearCache() {
    _markerCache.clear();
  }
}
