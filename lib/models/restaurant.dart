/// Model đại diện cho một nhà hàng trong ứng dụng QuickEats
class Restaurant {
  final String id;
  final String name;
  final String address;
  final String fullAddress;
  final String cuisine;
  final double rating;
  final String emoji;
  final double latitude;
  final double longitude;
  final String estimatedDeliveryTime;
  final double distanceFromUser;
  final String priceRange;
  final String phoneNumber;
  final String description;
  final List<String> specialties;
  final String markerColor;
  final bool isOpen;
  final String openingHours;

  Restaurant({
    required this.id,
    required this.name,
    required this.address,
    required this.fullAddress,
    required this.cuisine,
    required this.rating,
    required this.emoji,
    required this.latitude,
    required this.longitude,
    required this.estimatedDeliveryTime,
    required this.distanceFromUser,
    required this.priceRange,
    required this.phoneNumber,
    required this.description,
    required this.specialties,
    required this.markerColor,
    required this.isOpen,
    required this.openingHours,
  });

  /// Tạo danh sách nhà hàng mẫu cho demo với tọa độ chính xác TP.HCM
  static List<Restaurant> getSampleRestaurants() {
    return [
      Restaurant(
        id: '1',
        name: 'Pizza Hut',
        address: 'Nguyễn Huệ, Q1',
        fullAddress: '123 Nguyễn Huệ, Phường Bến Nghé, Quận 1, TP.HCM',
        cuisine: 'Món Ý',
        rating: 4.3,
        emoji: '🍕',
        latitude: 10.7769,
        longitude: 106.7009,
        estimatedDeliveryTime: '25-30 phút',
        distanceFromUser: 0.8,
        priceRange: '₫₫',
        phoneNumber: '1900 6099',
        description: 'Pizza Ý chính thống với nhiều topping đa dạng',
        specialties: ['Pizza Supreme', 'Pasta Carbonara', 'Garlic Bread'],
        markerColor: 'red',
        isOpen: true,
        openingHours: '10:00 - 22:00',
      ),
      Restaurant(
        id: '2',
        name: 'KFC',
        address: 'Lê Lợi, Q1',
        fullAddress: '456 Lê Lợi, Phường Bến Nghé, Quận 1, TP.HCM',
        cuisine: 'Thức ăn nhanh',
        rating: 4.1,
        emoji: '🍔',
        latitude: 10.7734,
        longitude: 106.7019,
        estimatedDeliveryTime: '15-20 phút',
        distanceFromUser: 0.5,
        priceRange: '₫₫',
        phoneNumber: '1900 5888',
        description: 'Gà rán giòn tan, thức ăn nhanh Mỹ',
        specialties: ['Original Recipe', 'Hot Wings', 'Zinger Burger'],
        markerColor: 'orange',
        isOpen: true,
        openingHours: '07:00 - 23:00',
      ),
      Restaurant(
        id: '3',
        name: 'Phở 24',
        address: 'Pasteur, Q3',
        fullAddress: '789 Pasteur, Phường Võ Thị Sáu, Quận 3, TP.HCM',
        cuisine: 'Món Việt',
        rating: 4.5,
        emoji: '🍜',
        latitude: 10.7698,
        longitude: 106.6953,
        estimatedDeliveryTime: '20-25 phút',
        distanceFromUser: 1.2,
        priceRange: '₫',
        phoneNumber: '028 3829 4888',
        description: 'Phở truyền thống Việt Nam, nước dùng đậm đà',
        specialties: ['Phở Đặc Biệt', 'Phở Gà', 'Bún Bò Huế'],
        markerColor: 'green',
        isOpen: true,
        openingHours: '06:00 - 23:00',
      ),
      Restaurant(
        id: '4',
        name: 'Sushi World',
        address: 'Đồng Khởi, Q1',
        fullAddress: '321 Đồng Khởi, Phường Bến Nghé, Quận 1, TP.HCM',
        cuisine: 'Món Nhật',
        rating: 4.7,
        emoji: '🍣',
        latitude: 10.7751,
        longitude: 106.7045,
        estimatedDeliveryTime: '30-35 phút',
        distanceFromUser: 0.9,
        priceRange: '₫₫₫',
        phoneNumber: '028 3823 4567',
        description: 'Sushi tươi ngon, phong cách Nhật Bản chính thống',
        specialties: ['Salmon Sashimi', 'California Roll', 'Tempura'],
        markerColor: 'pink',
        isOpen: true,
        openingHours: '11:00 - 22:00',
      ),
      Restaurant(
        id: '5',
        name: 'Curry House',
        address: 'Hai Bà Trưng, Q3',
        fullAddress: '654 Hai Bà Trưng, Phường Tân Định, Quận 1, TP.HCM',
        cuisine: 'Món Ấn Độ',
        rating: 4.2,
        emoji: '🥘',
        latitude: 10.7712,
        longitude: 106.6988,
        estimatedDeliveryTime: '25-30 phút',
        distanceFromUser: 1.5,
        priceRange: '₫₫',
        phoneNumber: '028 3925 7890',
        description: 'Cà ri Ấn Độ cay nồng, bánh naan thơm ngon',
        specialties: ['Chicken Tikka Masala', 'Biryani', 'Naan Bread'],
        markerColor: 'yellow',
        isOpen: true,
        openingHours: '11:00 - 21:30',
      ),
      Restaurant(
        id: '6',
        name: 'Cafe Central',
        address: 'Lý Tự Trọng, Q1',
        fullAddress: '88 Lý Tự Trọng, Phường Bến Nghé, Quận 1, TP.HCM',
        cuisine: 'Cà phê & Bánh',
        rating: 4.4,
        emoji: '☕',
        latitude: 10.7756,
        longitude: 106.7021,
        estimatedDeliveryTime: '15-20 phút',
        distanceFromUser: 0.6,
        priceRange: '₫₫',
        phoneNumber: '028 3821 6789',
        description: 'Cà phê rang xay, bánh ngọt tươi mỗi ngày',
        specialties: ['Cappuccino', 'Tiramisu', 'Croissant'],
        markerColor: 'brown',
        isOpen: true,
        openingHours: '06:30 - 22:00',
      ),
    ];
  }

  /// Lấy chuỗi đánh giá sao dạng emoji
  String get starsDisplay {
    final fullStars = rating.floor();
    final hasHalfStar = (rating - fullStars) >= 0.5;
    
    String stars = '⭐' * fullStars;
    if (hasHalfStar) {
      stars += '✨';
    }
    
    return '$stars (${rating.toStringAsFixed(1)})';
  }

  /// Lấy thông tin khoảng cách định dạng
  String get distanceDisplay => '${distanceFromUser.toStringAsFixed(1)} km';
}
