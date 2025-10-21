import 'package:flutter/material.dart';

/// Constants và cấu hình cho ứng dụng QuickEats Demo
class AppConstants {
  // ========== THÔNG TIN ỨNG DỤNG ==========
  static const String appName = 'QuickEats';
  static const String appSubtitle = 'Giao đồ ăn nhanh chóng';
  
  // ========== BẢNG MÀU ==========
  static const Color primaryColor = Color(0xFFFF6B35); // Cam chính
  static const Color primaryDarkColor = Color(0xFFFF8A65); // Cam đậm
  static const Color backgroundColor = Color(0xFFFFFFFF); // Trắng
  static const Color textColor = Color(0xFF333333); // Xám đậm
  static const Color cardColor = Color(0xFFF5F5F5); // Xám nhạt
  static const Color successColor = Color(0xFF4CAF50); // Xanh lá
  static const Color warningColor = Color(0xFFFF9800); // Cam cảnh báo
  
  // ========== TỌA ĐỘ TP.HCM ==========
  // Vị trí trung tâm Quận 1 - vị trí người dùng mặc định
  static const double defaultUserLatitude = 10.7769;
  static const double defaultUserLongitude = 106.7009;
  
  // ========== CẤU HÌNH GOOGLE MAPS ==========
  static const double defaultZoom = 14.0;
  static const double markerZoom = 16.0;
  
  // ========== THÔNG ĐIỆP UI ==========
  static const String welcomeTitle = 'Chào mừng đến với QuickEats!';
  static const String welcomeSubtitle = 'So sánh trải nghiệm với và không có Google Maps';
  
  static const String withoutMapsTitle = 'Danh sách Nhà hàng';
  static const String withoutMapsSubtitle = 'Phiên bản không có bản đồ';
  
  static const String withMapsTitle = 'Bản đồ Nhà hàng';
  static const String withMapsSubtitle = 'Phiên bản có Google Maps';
  
  // ========== THÔNG ĐIỆP LỖII ==========
  static const String locationPermissionDenied = 'Quyền truy cập vị trí bị từ chối';
  static const String locationServiceDisabled = 'Dịch vụ vị trí đã bị tắt';
  static const String mapLoadingError = 'Lỗi khi tải bản đồ';
  
  // ========== ANIMATION DURATIONS ==========
  static const Duration shortAnimation = Duration(milliseconds: 300);
  static const Duration mediumAnimation = Duration(milliseconds: 500);
  static const Duration longAnimation = Duration(milliseconds: 800);
  
  // ========== SPACING & SIZING ==========
  static const double smallPadding = 8.0;
  static const double mediumPadding = 16.0;
  static const double largePadding = 24.0;
  
  static const double smallRadius = 8.0;
  static const double mediumRadius = 12.0;
  static const double largeRadius = 16.0;
  
  static const double buttonHeight = 56.0;
  static const double cardElevation = 4.0;
  
  // ========== TEXT STYLES ==========
  static const TextStyle headlineStyle = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.bold,
    color: textColor,
  );
  
  static const TextStyle titleStyle = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    color: textColor,
  );
  
  static const TextStyle subtitleStyle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w500,
    color: textColor,
  );
  
  static const TextStyle bodyStyle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    color: textColor,
  );
  
  static const TextStyle captionStyle = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.normal,
    color: Colors.grey,
  );
}

/// Theme configuration cho ứng dụng
class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      primarySwatch: Colors.orange,
      primaryColor: AppConstants.primaryColor,
      scaffoldBackgroundColor: AppConstants.backgroundColor,
      fontFamily: 'Roboto',
      
      // AppBar Theme
      appBarTheme: const AppBarTheme(
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
        elevation: 2,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
      
      // Card Theme
      cardTheme: CardThemeData(
        color: AppConstants.backgroundColor,
        elevation: AppConstants.cardElevation,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.mediumRadius),
        ),
      ),
      
      // Elevated Button Theme
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppConstants.primaryColor,
          foregroundColor: Colors.white,
          minimumSize: const Size(double.infinity, AppConstants.buttonHeight),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.mediumRadius),
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      
      // Floating Action Button Theme
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: AppConstants.primaryColor,
        foregroundColor: Colors.white,
      ),
      
      // Text Theme
      textTheme: const TextTheme(
        headlineLarge: AppConstants.headlineStyle,
        titleLarge: AppConstants.titleStyle,
        titleMedium: AppConstants.subtitleStyle,
        bodyLarge: AppConstants.bodyStyle,
        bodySmall: AppConstants.captionStyle,
      ),
    );
  }
}
