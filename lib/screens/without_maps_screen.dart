import 'package:flutter/material.dart';
import '../models/restaurant.dart';
import '../widgets/restaurant_list_item.dart';
import '../utils/constants.dart';

/// Màn hình hiển thị danh sách nhà hàng KHÔNG CÓ Google Maps
/// Sử dụng ListView đơn giản để hiển thị thông tin nhà hàng
class WithoutMapsScreen extends StatefulWidget {
  const WithoutMapsScreen({super.key});

  @override
  State<WithoutMapsScreen> createState() => _WithoutMapsScreenState();
}

class _WithoutMapsScreenState extends State<WithoutMapsScreen> {
  late List<Restaurant> restaurants;
  List<Restaurant> filteredRestaurants = [];
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    restaurants = Restaurant.getSampleRestaurants();
    filteredRestaurants = restaurants;
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {
      filteredRestaurants = restaurants
          .where((restaurant) =>
              restaurant.name.toLowerCase().contains(_searchController.text.toLowerCase()) ||
              restaurant.cuisine.toLowerCase().contains(_searchController.text.toLowerCase()) ||
              restaurant.address.toLowerCase().contains(_searchController.text.toLowerCase()))
          .toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppConstants.withoutMapsTitle),
            Text(
              AppConstants.withoutMapsSubtitle,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.normal),
            ),
          ],
        ),
        actions: [
          // Nút thông tin về hạn chế
          IconButton(
            onPressed: () => _showLimitationsDialog(context),
            icon: const Icon(Icons.help_outline),
          ),
        ],
      ),
      body: Column(
        children: [
          // Header thông tin
          _buildHeader(),
          
          // Thanh tìm kiếm
          _buildSearchBar(),
          
          // Danh sách nhà hàng
          Expanded(
            child: _buildRestaurantList(),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppConstants.mediumPadding),
      decoration: BoxDecoration(
        color: AppConstants.primaryColor.withValues(alpha: 0.1),
        border: Border(
          bottom: BorderSide(
            color: AppConstants.primaryColor.withValues(alpha: 0.2),
            width: 1,
          ),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(AppConstants.smallPadding),
                decoration: BoxDecoration(
                  color: Colors.orange[100],
                  borderRadius: BorderRadius.circular(AppConstants.smallRadius),
                ),
                child: const Icon(
                  Icons.list,
                  color: AppConstants.primaryColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: AppConstants.mediumPadding),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Danh sách truyền thống',
                      style: AppConstants.titleStyle.copyWith(
                        color: AppConstants.primaryColor,
                      ),
                    ),
                    Text(
                      'Thông tin cơ bản, không có bối cảnh vị trí',
                      style: AppConstants.captionStyle.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.smallPadding),
          
          // Thống kê
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildStatItem('Tổng cộng', '${restaurants.length} nhà hàng'),
              _buildStatItem('Hiển thị', '${filteredRestaurants.length} kết quả'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: AppConstants.subtitleStyle.copyWith(
            color: AppConstants.primaryColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: AppConstants.captionStyle,
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      padding: const EdgeInsets.all(AppConstants.mediumPadding),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: 'Tìm kiếm nhà hàng, món ăn, địa chỉ...',
          prefixIcon: const Icon(Icons.search),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  onPressed: () {
                    _searchController.clear();
                  },
                  icon: const Icon(Icons.clear),
                )
              : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppConstants.mediumRadius),
            borderSide: BorderSide(
              color: AppConstants.primaryColor.withValues(alpha: 0.3),
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppConstants.mediumRadius),
            borderSide: const BorderSide(
              color: AppConstants.primaryColor,
              width: 2,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRestaurantList() {
    if (filteredRestaurants.isEmpty) {
      return _buildEmptyState();
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: AppConstants.largePadding),
      itemCount: filteredRestaurants.length,
      itemBuilder: (context, index) {
        final restaurant = filteredRestaurants[index];
        return RestaurantListItem(
          restaurant: restaurant,
          onTap: () => _showRestaurantDetails(context, restaurant),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: AppConstants.mediumPadding),
          Text(
            'Không tìm thấy nhà hàng nào',
            style: AppConstants.titleStyle.copyWith(
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: AppConstants.smallPadding),
          Text(
            'Thử thay đổi từ khóa tìm kiếm',
            style: AppConstants.bodyStyle.copyWith(
              color: Colors.grey[500],
            ),
          ),
        ],
      ),
    );
  }

  void _showRestaurantDetails(BuildContext context, Restaurant restaurant) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(AppConstants.largeRadius),
            topRight: Radius.circular(AppConstants.largeRadius),
          ),
        ),
        padding: const EdgeInsets.all(AppConstants.largePadding),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Text(
                  restaurant.emoji,
                  style: const TextStyle(fontSize: 32),
                ),
                const SizedBox(width: AppConstants.mediumPadding),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        restaurant.name,
                        style: AppConstants.titleStyle,
                      ),
                      Text(
                        restaurant.cuisine,
                        style: AppConstants.bodyStyle.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.smallPadding,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppConstants.primaryColor,
                    borderRadius: BorderRadius.circular(AppConstants.smallRadius),
                  ),
                  child: Text(
                    restaurant.rating.toStringAsFixed(1),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: AppConstants.mediumPadding),
            
            // Thông tin chi tiết
            _buildDetailRow(Icons.location_on, 'Địa chỉ', restaurant.address),
            _buildDetailRow(Icons.star, 'Đánh giá', restaurant.starsDisplay),
            
            const SizedBox(height: AppConstants.mediumPadding),
            
            // Hạn chế của phiên bản không có Maps
            Container(
              padding: const EdgeInsets.all(AppConstants.mediumPadding),
              decoration: BoxDecoration(
                color: Colors.orange[50],
                borderRadius: BorderRadius.circular(AppConstants.mediumRadius),
                border: Border.all(
                  color: Colors.orange[200]!,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.warning_amber,
                        color: Colors.orange[600],
                        size: 20,
                      ),
                      const SizedBox(width: AppConstants.smallPadding),
                      Text(
                        'Hạn chế của phiên bản này:',
                        style: AppConstants.subtitleStyle.copyWith(
                          color: Colors.orange[800],
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppConstants.smallPadding),
                  Text(
                    '• Không thể xem vị trí trên bản đồ\n'
                    '• Không biết khoảng cách chính xác\n'
                    '• Không có chỉ đường\n'
                    '• Khó hình dung vị trí địa lý',
                    style: AppConstants.bodyStyle.copyWith(
                      color: Colors.orange[700],
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: AppConstants.mediumPadding),
            
            // Nút đóng
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Đóng'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 16,
            color: AppConstants.primaryColor,
          ),
          const SizedBox(width: AppConstants.smallPadding),
          Text(
            '$label: ',
            style: AppConstants.bodyStyle.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: AppConstants.bodyStyle,
            ),
          ),
        ],
      ),
    );
  }

  void _showLimitationsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(
              Icons.info_outline,
              color: AppConstants.primaryColor,
            ),
            const SizedBox(width: AppConstants.smallPadding),
            const Text('Phiên bản không có Maps'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Đây là phiên bản truyền thống với các hạn chế:',
              style: AppConstants.bodyStyle.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppConstants.smallPadding),
            Text(
              '❌ Không có bản đồ tương tác\n'
              '❌ Không thể xem vị trí địa lý\n'
              '❌ Không biết khoảng cách chính xác\n'
              '❌ Không có chỉ đường\n'
              '❌ Khó so sánh vị trí các nhà hàng\n'
              '❌ Không có bối cảnh không gian',
              style: AppConstants.bodyStyle,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Đóng'),
          ),
        ],
      ),
    );
  }
}
