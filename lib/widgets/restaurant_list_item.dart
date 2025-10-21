import 'package:flutter/material.dart';
import '../models/restaurant.dart';
import '../utils/constants.dart';

/// Widget hiển thị thông tin nhà hàng trong danh sách (ListView)
/// Được sử dụng trong màn hình "Không có Google Maps"
class RestaurantListItem extends StatelessWidget {
  final Restaurant restaurant;
  final VoidCallback? onTap;

  const RestaurantListItem({
    super.key,
    required this.restaurant,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(
        horizontal: AppConstants.mediumPadding,
        vertical: AppConstants.smallPadding,
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.mediumRadius),
        child: Padding(
          padding: const EdgeInsets.all(AppConstants.mediumPadding),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Emoji và rating
              Column(
                children: [
                  Text(
                    restaurant.emoji,
                    style: const TextStyle(fontSize: 32),
                  ),
                  const SizedBox(height: AppConstants.smallPadding),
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
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(width: AppConstants.mediumPadding),
              
              // Thông tin nhà hàng
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Tên nhà hàng
                    Text(
                      restaurant.name,
                      style: AppConstants.titleStyle.copyWith(
                        color: AppConstants.primaryColor,
                      ),
                    ),
                    
                    const SizedBox(height: 4),
                    
                    // Loại món ăn
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppConstants.smallPadding,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppConstants.cardColor,
                        borderRadius: BorderRadius.circular(AppConstants.smallRadius),
                      ),
                      child: Text(
                        restaurant.cuisine,
                        style: AppConstants.captionStyle.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: AppConstants.smallPadding),
                    
                    // Địa chỉ
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          size: 16,
                          color: Colors.grey,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            restaurant.address,
                            style: AppConstants.bodyStyle.copyWith(
                              color: Colors.grey[600],
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: AppConstants.smallPadding),
                    
                    // Đánh giá sao
                    Text(
                      restaurant.starsDisplay,
                      style: AppConstants.bodyStyle,
                    ),
                  ],
                ),
              ),
              
              // Mũi tên chỉ đường (chỉ trang trí)
              Container(
                padding: const EdgeInsets.all(AppConstants.smallPadding),
                decoration: BoxDecoration(
                  color: AppConstants.cardColor,
                  borderRadius: BorderRadius.circular(AppConstants.smallRadius),
                ),
                child: const Icon(
                  Icons.arrow_forward_ios,
                  size: 16,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
