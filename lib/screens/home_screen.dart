import 'package:flutter/material.dart';
import '../utils/constants.dart';
import 'without_maps_screen.dart';
import 'enhanced_maps_screen.dart';

/// Màn hình chính của ứng dụng QuickEats
/// Hiển thị 2 tùy chọn để so sánh trải nghiệm với và không có Google Maps
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppConstants.primaryColor.withValues(alpha: 0.1),
              AppConstants.backgroundColor,
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.largePadding),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo và tiêu đề ứng dụng
                _buildHeader(),
                
                const SizedBox(height: AppConstants.largePadding * 2),
                
                // Mô tả
                _buildDescription(),
                
                const SizedBox(height: AppConstants.largePadding * 2),
                
                // Nút điều hướng đến màn hình không có Maps
                _buildNavigationButton(
                  context: context,
                  title: 'Xem KHÔNG CÓ Bản đồ',
                  subtitle: 'Danh sách nhà hàng truyền thống',
                  icon: Icons.list,
                  color: Colors.grey[600]!,
                  onPressed: () => _navigateToWithoutMaps(context),
                ),
                
                const SizedBox(height: AppConstants.mediumPadding),
                
                // Nút điều hướng đến màn hình có Maps
                _buildNavigationButton(
                  context: context,
                  title: 'Xem CÓ Google Maps',
                  subtitle: 'Trải nghiệm với bản đồ tương tác',
                  icon: Icons.map,
                  color: AppConstants.primaryColor,
                  onPressed: () => _navigateToWithMaps(context),
                  isPrimary: true,
                ),
                
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        // Logo emoji
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            color: AppConstants.primaryColor,
            borderRadius: BorderRadius.circular(50),
            boxShadow: [
              BoxShadow(
                color: AppConstants.primaryColor.withValues(alpha: 0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: const Center(
            child: Text(
              '🍽️',
              style: TextStyle(fontSize: 40),
            ),
          ),
        ),
        
        const SizedBox(height: AppConstants.mediumPadding),
        
        // Tên ứng dụng
        Text(
          AppConstants.appName,
          style: AppConstants.headlineStyle.copyWith(
            fontSize: 32,
            color: AppConstants.primaryColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        
        // Subtitle
        Text(
          AppConstants.appSubtitle,
          style: AppConstants.subtitleStyle.copyWith(
            color: Colors.grey[600],
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildDescription() {
    return Container(
      padding: const EdgeInsets.all(AppConstants.mediumPadding),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.mediumRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            AppConstants.welcomeTitle,
            style: AppConstants.titleStyle.copyWith(
              color: AppConstants.primaryColor,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppConstants.smallPadding),
          Text(
            AppConstants.welcomeSubtitle,
            style: AppConstants.bodyStyle.copyWith(
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildNavigationButton({
    required BuildContext context,
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
    bool isPrimary = false,
  }) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: isPrimary ? color : Colors.white,
          foregroundColor: isPrimary ? Colors.white : color,
          padding: const EdgeInsets.all(AppConstants.mediumPadding),
          elevation: isPrimary ? 8 : 2,
          shadowColor: isPrimary ? color.withValues(alpha: 0.3) : Colors.black.withValues(alpha: 0.1),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppConstants.smallPadding),
              decoration: BoxDecoration(
                color: isPrimary ? Colors.white.withValues(alpha: 0.2) : color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppConstants.smallRadius),
              ),
              child: Icon(
                icon,
                size: 24,
                color: isPrimary ? Colors.white : color,
              ),
            ),
            const SizedBox(width: AppConstants.mediumPadding),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isPrimary ? Colors.white : color,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: isPrimary ? Colors.white.withValues(alpha: 0.8) : Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: isPrimary ? Colors.white : color,
            ),
          ],
        ),
      ),
    );
  }


  void _navigateToWithoutMaps(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const WithoutMapsScreen(),
      ),
    );
  }

  void _navigateToWithMaps(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const EnhancedMapsScreen(),
      ),
    );
  }
}
