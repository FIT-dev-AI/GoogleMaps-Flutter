import 'package:flutter/material.dart';
import '../models/restaurant.dart';
import '../utils/constants.dart';

/// Widget hiển thị thông tin chi tiết nhà hàng nâng cao
/// Được sử dụng trong màn hình Google Maps khi người dùng nhấn vào marker
class RestaurantInfoCard extends StatelessWidget {
  final Restaurant restaurant;
  final VoidCallback? onDirectionsPressed;
  final VoidCallback? onCallPressed;
  final VoidCallback? onOrderPressed;
  final VoidCallback? onClose;
  final String? routeDistance;
  final String? routeDuration;

  const RestaurantInfoCard({
    super.key,
    required this.restaurant,
    this.onDirectionsPressed,
    this.onCallPressed,
    this.onOrderPressed,
    this.onClose,
    this.routeDistance,
    this.routeDuration,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(AppConstants.mediumPadding),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.largeRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header với nút đóng
          Container(
            padding: const EdgeInsets.all(AppConstants.mediumPadding),
            decoration: BoxDecoration(
              color: AppConstants.primaryColor,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(AppConstants.largeRadius),
                topRight: Radius.circular(AppConstants.largeRadius),
              ),
            ),
            child: Row(
              children: [
                Text(
                  restaurant.emoji,
                  style: const TextStyle(fontSize: 24),
                ),
                const SizedBox(width: AppConstants.smallPadding),
                Expanded(
                  child: Text(
                    restaurant.name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (onClose != null)
                  IconButton(
                    onPressed: onClose,
                    icon: const Icon(
                      Icons.close,
                      color: Colors.white,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
              ],
            ),
          ),
          
            // Nội dung thông tin nâng cao
          Padding(
            padding: const EdgeInsets.all(AppConstants.mediumPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Hàng đầu: Loại món ăn, đánh giá, trạng thái mở cửa
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppConstants.smallPadding,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppConstants.cardColor,
                        borderRadius: BorderRadius.circular(AppConstants.smallRadius),
                      ),
                      child: Text(
                        restaurant.cuisine,
                        style: AppConstants.bodyStyle.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppConstants.smallPadding),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppConstants.smallPadding,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: restaurant.isOpen ? Colors.green : Colors.red,
                        borderRadius: BorderRadius.circular(AppConstants.smallRadius),
                      ),
                      child: Text(
                        restaurant.isOpen ? 'Mở cửa' : 'Đóng cửa',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Icon(
                          Icons.star,
                          color: Colors.amber,
                          size: 16,
                        ),
                        Text(
                          restaurant.rating.toStringAsFixed(1),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                
                const SizedBox(height: AppConstants.mediumPadding),
                
                // Mô tả nhà hàng
                Text(
                  restaurant.description,
                  style: AppConstants.bodyStyle.copyWith(
                    color: Colors.grey[600],
                    fontStyle: FontStyle.italic,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                
                const SizedBox(height: AppConstants.mediumPadding),
                
                // Thông tin chi tiết
                _buildInfoRow(
                  Icons.location_on,
                  'Địa chỉ',
                  restaurant.fullAddress,
                ),
                
                const SizedBox(height: AppConstants.smallPadding),
                
                _buildInfoRow(
                  Icons.straighten,
                  'Khoảng cách',
                  routeDistance ?? 'Cách ${restaurant.distanceDisplay}',
                ),
                
                const SizedBox(height: AppConstants.smallPadding),
                
                _buildInfoRow(
                  Icons.access_time,
                  'Thời gian giao',
                  routeDuration ?? restaurant.estimatedDeliveryTime,
                ),
                
                const SizedBox(height: AppConstants.smallPadding),
                
                _buildInfoRow(
                  Icons.attach_money,
                  'Mức giá',
                  restaurant.priceRange,
                ),
                
                const SizedBox(height: AppConstants.smallPadding),
                
                _buildInfoRow(
                  Icons.schedule,
                  'Giờ mở cửa',
                  restaurant.openingHours,
                ),
                
                // Món đặc biệt
                if (restaurant.specialties.isNotEmpty) ...[
                  const SizedBox(height: AppConstants.mediumPadding),
                  Text(
                    'Món đặc biệt:',
                    style: AppConstants.bodyStyle.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppConstants.smallPadding),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    children: restaurant.specialties.map((specialty) {
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppConstants.primaryColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(AppConstants.smallRadius),
                          border: Border.all(
                            color: AppConstants.primaryColor.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Text(
                          specialty,
                          style: TextStyle(
                            fontSize: 11,
                            color: AppConstants.primaryColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
                
                const SizedBox(height: AppConstants.largePadding),
                
                // Các nút hành động
                Row(
                  children: [
                    // Nút gọi điện
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onCallPressed,
                        icon: const Icon(Icons.phone, size: 18),
                        label: const Text('Gọi'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppConstants.primaryColor,
                          side: BorderSide(color: AppConstants.primaryColor),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                    
                    const SizedBox(width: AppConstants.smallPadding),
                    
                    // Nút chỉ đường
                    Expanded(
                      flex: 2,
                      child: ElevatedButton.icon(
                        onPressed: onDirectionsPressed,
                        icon: const Icon(Icons.directions, size: 18),
                        label: const Text('Chỉ đường'),
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: AppConstants.smallPadding),
                
                // Nút đặt hàng
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: onOrderPressed,
                    icon: const Icon(Icons.shopping_cart, size: 18),
                    label: const Text('Đặt hàng ngay'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 16,
          color: AppConstants.primaryColor,
        ),
        const SizedBox(width: AppConstants.smallPadding),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: AppConstants.bodyStyle,
              children: [
                TextSpan(
                  text: '$label: ',
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppConstants.textColor,
                  ),
                ),
                TextSpan(
                  text: value,
                  style: const TextStyle(
                    color: AppConstants.textColor,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
