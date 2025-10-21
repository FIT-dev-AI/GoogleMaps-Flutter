import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import '../models/restaurant.dart';
import '../widgets/restaurant_info_card.dart';
import '../services/location_service.dart';
import '../services/directions_service.dart';
import '../services/marker_service.dart';
import '../utils/constants.dart';

/// Màn hình hiển thị nhà hàng CÓ Google Maps
/// Sử dụng Google Maps Flutter để hiển thị vị trí và tương tác
class WithMapsScreen extends StatefulWidget {
  const WithMapsScreen({super.key});

  @override
  State<WithMapsScreen> createState() => _WithMapsScreenState();
}

class _WithMapsScreenState extends State<WithMapsScreen> with TickerProviderStateMixin {
  // Controllers
  late GoogleMapController _mapController;
  
  // Data
  late List<Restaurant> restaurants;
  
  // Map state
  Set<Marker> markers = {};
  Set<Polyline> polylines = {};
  Restaurant? selectedRestaurant;
  Position? userPosition;
  bool isLoading = true;
  String? errorMessage;
  MapType currentMapType = MapType.normal;
  
  // Vị trí mặc định (Trung tâm Quận 1, TP.HCM)
  static const LatLng defaultLocation = LatLng(
    AppConstants.defaultUserLatitude,
    AppConstants.defaultUserLongitude,
  );

  @override
  void initState() {
    super.initState();
    
    // Khởi tạo data
    restaurants = Restaurant.getSampleRestaurants();
    
    // Khởi tạo map
    _initializeMap();
  }

  Future<void> _initializeMap() async {
    try {
      // Lấy vị trí hiện tại
      final locationService = LocationService();
      userPosition = await locationService.getCurrentLocation();
      
      // Tạo markers cho nhà hàng
      _createRestaurantMarkers();
      
      setState(() {
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
        errorMessage = 'Lỗi khi khởi tạo bản đồ: ${e.toString()}';
      });
    }
  }



  Future<void> _createRestaurantMarkers() async {
    final newMarkers = <Marker>{};
    final markerService = MarkerService();

    // Marker cho vị trí người dùng
    if (userPosition != null) {
      final userMarker = await markerService.createUserLocationMarker(
        LatLng(userPosition!.latitude, userPosition!.longitude),
      );
      newMarkers.add(userMarker);
    }

    // Markers cho các nhà hàng
    for (final restaurant in restaurants) {
      final marker = await markerService.createRestaurantMarker(
        restaurant,
        onTap: () => _onMarkerTapped(restaurant),
      );
      newMarkers.add(marker);
    }
    
    setState(() {
      markers = newMarkers;
    });
  }


  void _onMarkerTapped(Restaurant restaurant) {
    setState(() {
      selectedRestaurant = restaurant;
    });

    // Di chuyển camera đến marker được chọn
    _mapController.animateCamera(
      CameraUpdate.newLatLngZoom(
        LatLng(restaurant.latitude, restaurant.longitude),
        AppConstants.markerZoom,
      ),
    );
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    
    // Di chuyển camera đến vị trí người dùng
    if (userPosition != null) {
      _mapController.animateCamera(
        CameraUpdate.newLatLngZoom(
          LatLng(userPosition!.latitude, userPosition!.longitude),
          AppConstants.defaultZoom,
        ),
      );
    }
  }

  void _centerOnUserLocation() {
    if (userPosition != null) {
      _mapController.animateCamera(
        CameraUpdate.newLatLngZoom(
          LatLng(userPosition!.latitude, userPosition!.longitude),
          AppConstants.defaultZoom,
        ),
      );
    }
  }

  void _showDirections(Restaurant restaurant) {
    if (userPosition == null) {
      _showSnackBar('Không thể lấy vị trí hiện tại');
      return;
    }

    final directionsService = DirectionsService();
    final userLatLng = LatLng(userPosition!.latitude, userPosition!.longitude);
    final restaurantLatLng = LatLng(restaurant.latitude, restaurant.longitude);

    // Tạo polyline cong
    final polyline = directionsService.createCurvedPolyline(
      'route_to_${restaurant.id}',
      userLatLng,
      restaurantLatLng,
    );

    setState(() {
      polylines = {polyline};
    });

    // Fit camera để hiển thị cả hai điểm
    _mapController.animateCamera(
      CameraUpdate.newLatLngBounds(
        LatLngBounds(
          southwest: LatLng(
            [userPosition!.latitude, restaurant.latitude].reduce((a, b) => a < b ? a : b),
            [userPosition!.longitude, restaurant.longitude].reduce((a, b) => a < b ? a : b),
          ),
          northeast: LatLng(
            [userPosition!.latitude, restaurant.latitude].reduce((a, b) => a > b ? a : b),
            [userPosition!.longitude, restaurant.longitude].reduce((a, b) => a > b ? a : b),
          ),
        ),
        100.0, // padding
      ),
    );

    _showSnackBar('Đã hiển thị đường đi đến ${restaurant.name}');
  }

  void _toggleMapType() {
    setState(() {
      currentMapType = currentMapType == MapType.normal 
          ? MapType.satellite 
          : currentMapType == MapType.satellite 
              ? MapType.hybrid 
              : MapType.normal;
    });
  }

  void _clearDirections() {
    setState(() {
      polylines.clear();
    });
  }

  void _showSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AppConstants.primaryColor,
          behavior: SnackBarBehavior.fixed, // Thay đổi từ floating thành fixed
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppConstants.withMapsTitle),
            Text(
              AppConstants.withMapsSubtitle,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.normal),
            ),
          ],
        ),
        actions: [
          // Nút thay đổi kiểu bản đồ
          IconButton(
            onPressed: _toggleMapType,
            icon: const Icon(Icons.layers),
            tooltip: 'Đổi kiểu bản đồ',
          ),
          // Nút xóa đường đi
          if (polylines.isNotEmpty)
            IconButton(
              onPressed: _clearDirections,
              icon: const Icon(Icons.clear),
              tooltip: 'Xóa đường đi',
            ),
          // Nút thông tin ưu điểm
          IconButton(
            onPressed: () => _showAdvantagesDialog(context),
            icon: const Icon(Icons.info_outline),
          ),
        ],
      ),
      body: Stack(
        children: [
          // Google Map
          if (isLoading)
            _buildLoadingState()
          else if (errorMessage != null)
            _buildErrorState()
          else
            _buildMapView(),

          // Thông tin nhà hàng được chọn
          if (selectedRestaurant != null)
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: RestaurantInfoCard(
                restaurant: selectedRestaurant!,
                onDirectionsPressed: () => _showDirections(selectedRestaurant!),
                onClose: () => setState(() {
                  selectedRestaurant = null;
                  _clearDirections();
                }),
              ),
            ),

          // Header thông tin
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: _buildMapHeader(),
          ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          // Nút về vị trí người dùng
          FloatingActionButton(
            heroTag: 'location',
            onPressed: _centerOnUserLocation,
            backgroundColor: Colors.white,
            foregroundColor: AppConstants.primaryColor,
            mini: true,
            child: const Icon(Icons.my_location),
          ),
          const SizedBox(height: AppConstants.smallPadding),
          
          // Nút danh sách nhà hàng
          FloatingActionButton(
            heroTag: 'list',
            onPressed: _showRestaurantList,
            child: const Icon(Icons.restaurant),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppConstants.primaryColor),
          ),
          SizedBox(height: AppConstants.mediumPadding),
          Text(
            'Đang tải bản đồ...',
            style: AppConstants.bodyStyle,
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: AppConstants.mediumPadding),
          Text(
            'Lỗi tải bản đồ',
            style: AppConstants.titleStyle.copyWith(
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: AppConstants.smallPadding),
          Text(
            errorMessage ?? 'Đã có lỗi xảy ra',
            style: AppConstants.bodyStyle.copyWith(
              color: Colors.grey[500],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppConstants.mediumPadding),
          ElevatedButton(
            onPressed: () {
              setState(() {
                isLoading = true;
                errorMessage = null;
              });
              _initializeMap();
            },
            child: const Text('Thử lại'),
          ),
        ],
      ),
    );
  }

  Widget _buildMapView() {
    return GoogleMap(
      onMapCreated: _onMapCreated,
      initialCameraPosition: CameraPosition(
        target: userPosition != null
            ? LatLng(userPosition!.latitude, userPosition!.longitude)
            : defaultLocation,
        zoom: AppConstants.defaultZoom,
      ),
      markers: markers,
      polylines: polylines,
      mapType: currentMapType,
      myLocationEnabled: false, // Tắt vì chúng ta có marker tùy chỉnh
      myLocationButtonEnabled: false, // Tắt vì chúng ta có FAB tùy chỉnh
      zoomControlsEnabled: true,
      compassEnabled: true,
      mapToolbarEnabled: false,
      onTap: (_) {
        // Đóng thông tin nhà hàng khi tap vào bản đồ
        if (selectedRestaurant != null) {
          setState(() {
            selectedRestaurant = null;
            _clearDirections();
          });
        }
      },
    );
  }

  Widget _buildMapHeader() {
    return Container(
      margin: const EdgeInsets.all(AppConstants.mediumPadding),
      padding: const EdgeInsets.all(AppConstants.mediumPadding),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(AppConstants.mediumRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(AppConstants.smallPadding),
            decoration: BoxDecoration(
              color: AppConstants.primaryColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(AppConstants.smallRadius),
            ),
            child: const Icon(
              Icons.map,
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
                  'Bản đồ tương tác',
                  style: AppConstants.subtitleStyle.copyWith(
                    color: AppConstants.primaryColor,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${restaurants.length} nhà hàng • Nhấn marker để xem chi tiết',
                  style: AppConstants.captionStyle,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showRestaurantList() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.6,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(AppConstants.largeRadius),
            topRight: Radius.circular(AppConstants.largeRadius),
          ),
        ),
        child: Column(
          children: [
            // Header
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
                  const Icon(
                    Icons.restaurant,
                    color: Colors.white,
                  ),
                  const SizedBox(width: AppConstants.smallPadding),
                  const Expanded(
                    child: Text(
                      'Danh sách nhà hàng',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(
                      Icons.close,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
            
            // Danh sách
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(AppConstants.mediumPadding),
                itemCount: restaurants.length,
                itemBuilder: (context, index) {
                  final restaurant = restaurants[index];
                  return Card(
                    child: ListTile(
                      leading: Text(
                        restaurant.emoji,
                        style: const TextStyle(fontSize: 24),
                      ),
                      title: Text(restaurant.name),
                      subtitle: Text('${restaurant.cuisine} • ${restaurant.distanceDisplay}'),
                      trailing: Text(
                        restaurant.rating.toStringAsFixed(1),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppConstants.primaryColor,
                        ),
                      ),
                      onTap: () {
                        Navigator.pop(context);
                        _onMarkerTapped(restaurant);
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAdvantagesDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(
              Icons.check_circle,
              color: AppConstants.successColor,
            ),
            SizedBox(width: AppConstants.smallPadding),
            Text('Ưu điểm của Google Maps'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Phiên bản có Google Maps mang lại:',
              style: AppConstants.bodyStyle.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: AppConstants.smallPadding),
            Text(
              '✅ Bản đồ tương tác trực quan\n'
              '✅ Xem vị trí địa lý chính xác\n'
              '✅ Tính khoảng cách thực tế\n'
              '✅ Chỉ đường đơn giản\n'
              '✅ So sánh vị trí dễ dàng\n'
              '✅ Bối cảnh không gian rõ ràng\n'
              '✅ Nhiều kiểu bản đồ khác nhau',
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
