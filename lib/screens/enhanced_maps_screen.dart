import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/restaurant.dart';
import '../widgets/restaurant_info_card.dart';
import '../services/location_service.dart';
import '../services/directions_service.dart';
import '../services/marker_service.dart';
import '../utils/constants.dart';

/// Màn hình Google Maps nâng cao với đầy đủ tính năng
class EnhancedMapsScreen extends StatefulWidget {
  const EnhancedMapsScreen({super.key});

  @override
  State<EnhancedMapsScreen> createState() => _EnhancedMapsScreenState();
}

class _EnhancedMapsScreenState extends State<EnhancedMapsScreen> with TickerProviderStateMixin {
  // Controllers và Services
  late GoogleMapController _mapController;
  late LocationService _locationService;
  late DirectionsService _directionsService;
  late MarkerService _markerService;
  
  // Data
  late List<Restaurant> restaurants;
  List<Restaurant> filteredRestaurants = [];
  
  // Map state
  Set<Marker> markers = {};
  Set<Polyline> polylines = {};
  Restaurant? selectedRestaurant;
  Position? userPosition;
  bool isLoading = true;
  String? errorMessage;
  MapType currentMapType = MapType.normal;
  
  // UI state
  bool isTrackingUser = false;
  bool showTrafficLayer = false;
  String? currentRouteDistance;
  String? currentRouteDuration;
  bool showSearchBar = false;
  
  // Search và Filter
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  double _maxDistance = 5.0;
  double _minRating = 1.0;
  String _selectedCuisine = 'Tất cả';
  
  // Animation
  late AnimationController _markerAnimationController;
  late AnimationController _searchAnimationController;
  late Animation<double> _searchAnimation;
  
  // Vị trí mặc định
  static const LatLng defaultLocation = LatLng(
    AppConstants.defaultUserLatitude,
    AppConstants.defaultUserLongitude,
  );

  @override
  void initState() {
    super.initState();
    
    // Khởi tạo data
    restaurants = Restaurant.getSampleRestaurants();
    filteredRestaurants = restaurants;
    
    // Khởi tạo services
    _locationService = LocationService();
    _directionsService = DirectionsService();
    _markerService = MarkerService();
    
    // Khởi tạo animations
    _markerAnimationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    
    _searchAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _searchAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _searchAnimationController,
      curve: Curves.easeInOut,
    ));
    
    // Khởi tạo listeners
    _searchController.addListener(_onSearchChanged);
    
    // Khởi tạo map
    _initializeMap();
  }

  @override
  void dispose() {
    _markerAnimationController.dispose();
    _searchAnimationController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _initializeMap() async {
    try {
      // Lấy vị trí người dùng
      userPosition = await _locationService.getCurrentLocation();
      
      // Tạo markers
      await _createAllMarkers();
      
      // Bắt đầu animation
      _markerAnimationController.forward();
      
      setState(() {
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
        errorMessage = 'Lỗi khởi tạo bản đồ: ${e.toString()}';
      });
    }
  }

  Future<void> _createAllMarkers() async {
    final newMarkers = <Marker>{};
    
    // Tạo marker vị trí người dùng
    if (userPosition != null) {
      final userMarker = await _markerService.createUserLocationMarker(
        LatLng(userPosition!.latitude, userPosition!.longitude),
      );
      newMarkers.add(userMarker);
    }
    
    // Tạo markers nhà hàng
    for (final restaurant in filteredRestaurants) {
      final marker = await _markerService.createRestaurantMarker(
        restaurant,
        onTap: () => _onRestaurantSelected(restaurant),
      );
      newMarkers.add(marker);
    }
    
    setState(() {
      markers = newMarkers;
    });
  }

  void _onSearchChanged() {
    setState(() {
      _searchQuery = _searchController.text.toLowerCase();
      _applyFilters();
    });
  }

  void _applyFilters() {
    setState(() {
      filteredRestaurants = restaurants.where((restaurant) {
        // Filter theo search query
        if (_searchQuery.isNotEmpty) {
          final matchesSearch = restaurant.name.toLowerCase().contains(_searchQuery) ||
              restaurant.cuisine.toLowerCase().contains(_searchQuery) ||
              restaurant.address.toLowerCase().contains(_searchQuery);
          if (!matchesSearch) return false;
        }
        
        // Filter theo khoảng cách
        if (restaurant.distanceFromUser > _maxDistance) return false;
        
        // Filter theo rating
        if (restaurant.rating < _minRating) return false;
        
        // Filter theo cuisine
        if (_selectedCuisine != 'Tất cả' && restaurant.cuisine != _selectedCuisine) {
          return false;
        }
        
        return true;
      }).toList();
    });
    
    // Cập nhật markers với animation
    _updateMarkersWithAnimation();
    
    // Show feedback
    _showSnackBar(
      'Đã áp dụng bộ lọc: ${filteredRestaurants.length}/${restaurants.length} nhà hàng'
    );
  }

  /// Update markers with smooth animation
  Future<void> _updateMarkersWithAnimation() async {
    // Clear current markers first
    setState(() {
      markers.clear();
    });
    
    // Small delay for visual effect
    await Future.delayed(const Duration(milliseconds: 200));
    
    // Create new markers for filtered restaurants
    await _createAllMarkers();
    
    // Start marker animation
    _markerAnimationController.reset();
    _markerAnimationController.forward();
  }

  /// Reset all filters to default values
  void _resetFilters() {
    setState(() {
      _maxDistance = 5.0;
      _minRating = 1.0;
      _selectedCuisine = 'Tất cả';
      _searchQuery = '';
      _searchController.clear();
      filteredRestaurants = restaurants;
    });
    
    // Update markers
    _updateMarkersWithAnimation();
    
    _showSnackBar('Đã đặt lại tất cả bộ lọc');
  }

  void _onRestaurantSelected(Restaurant restaurant) {
    setState(() {
      selectedRestaurant = restaurant;
      currentRouteDistance = null;
      currentRouteDuration = null;
    });

    // Di chuyển camera
    _mapController.animateCamera(
      CameraUpdate.newLatLngZoom(
        LatLng(restaurant.latitude, restaurant.longitude),
        AppConstants.markerZoom,
      ),
    );

    // Tạo highlighted marker
    _createHighlightedMarker(restaurant);
  }

  Future<void> _createHighlightedMarker(Restaurant restaurant) async {
    final highlightedMarker = await _markerService.createHighlightedMarker(
      restaurant,
      onTap: () => _onRestaurantSelected(restaurant),
    );
    
    setState(() {
      // Xóa marker cũ và thêm highlighted marker
      markers.removeWhere((marker) => marker.markerId.value == restaurant.id);
      markers.add(highlightedMarker);
    });
  }

  void _onMapCreated(GoogleMapController controller) {
    _mapController = controller;
    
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
      
      setState(() {
        isTrackingUser = true;
      });
    }
  }

  Future<void> _showDirections(Restaurant restaurant) async {
    if (userPosition == null) {
      _showSnackBar('Không thể lấy vị trí hiện tại');
      return;
    }

    final userLatLng = LatLng(userPosition!.latitude, userPosition!.longitude);
    final restaurantLatLng = LatLng(restaurant.latitude, restaurant.longitude);

    // Tạo polyline
    final polyline = _directionsService.createCurvedPolyline(
      'route_to_${restaurant.id}',
      userLatLng,
      restaurantLatLng,
    );

    // Tính toán thông tin route
    final routeInfo = _directionsService.calculateRouteInfo(userLatLng, restaurantLatLng);

    setState(() {
      polylines = {polyline};
      currentRouteDistance = routeInfo['distanceText'];
      currentRouteDuration = routeInfo['durationText'];
    });

    // Fit camera để hiển thị toàn bộ route
    _fitCameraToRoute(userLatLng, restaurantLatLng);
    
    _showSnackBar('Đã tạo đường đi đến ${restaurant.name}');
  }

  void _fitCameraToRoute(LatLng start, LatLng end) {
    final bounds = LatLngBounds(
      southwest: LatLng(
        start.latitude < end.latitude ? start.latitude : end.latitude,
        start.longitude < end.longitude ? start.longitude : end.longitude,
      ),
      northeast: LatLng(
        start.latitude > end.latitude ? start.latitude : end.latitude,
        start.longitude > end.longitude ? start.longitude : end.longitude,
      ),
    );

    _mapController.animateCamera(
      CameraUpdate.newLatLngBounds(bounds, 100.0),
    );
  }

  void _clearDirections() {
    setState(() {
      polylines.clear();
      currentRouteDistance = null;
      currentRouteDuration = null;
    });
  }

  void _toggleMapType() {
    setState(() {
      switch (currentMapType) {
        case MapType.normal:
          currentMapType = MapType.satellite;
          break;
        case MapType.satellite:
          currentMapType = MapType.hybrid;
          break;
        case MapType.hybrid:
          currentMapType = MapType.normal;
          break;
        default:
          currentMapType = MapType.normal;
      }
    });
  }

  void _toggleTrafficLayer() {
    setState(() {
      showTrafficLayer = !showTrafficLayer;
    });
  }

  void _toggleSearchBar() {
    setState(() {
      showSearchBar = !showSearchBar;
    });
    
    if (showSearchBar) {
      _searchAnimationController.forward();
    } else {
      _searchAnimationController.reverse();
      _searchController.clear();
    }
  }

  Future<void> _callRestaurant(Restaurant restaurant) async {
    final phoneUrl = Uri.parse('tel:${restaurant.phoneNumber}');
    if (await canLaunchUrl(phoneUrl)) {
      await launchUrl(phoneUrl);
    } else {
      _showSnackBar('Không thể gọi điện thoại');
    }
  }

  void _orderFromRestaurant(Restaurant restaurant) {
    _showSnackBar('Tính năng đặt hàng đang được phát triển');
  }

  void _showSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AppConstants.primaryColor,
          behavior: SnackBarBehavior.fixed,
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
          // Nút reset filters (chỉ hiện khi có filter active)
          if (filteredRestaurants.length < restaurants.length)
            IconButton(
              onPressed: _resetFilters,
              icon: const Icon(Icons.clear_all),
              tooltip: 'Xóa bộ lọc',
            ),
          // Nút search
          IconButton(
            onPressed: _toggleSearchBar,
            icon: Icon(showSearchBar ? Icons.close : Icons.search),
            tooltip: 'Tìm kiếm',
          ),
        // Nút filter
        Stack(
          children: [
            IconButton(
              onPressed: _showFilterDialog,
              icon: const Icon(Icons.filter_list),
              tooltip: 'Bộ lọc',
            ),
            if (filteredRestaurants.length < restaurants.length)
              Positioned(
                right: 8,
                top: 8,
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: AppConstants.primaryColor,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
          // Nút map type
          IconButton(
            onPressed: _toggleMapType,
            icon: const Icon(Icons.layers),
            tooltip: 'Đổi kiểu bản đồ',
          ),
        ],
      ),
      body: Column(
        children: [
          // Fixed height header (only show when not searching)
          if (!showSearchBar)
            _buildFixedMapHeader(),
          
          // Map content area
          Expanded(
            child: Stack(
              children: [
                // Google Map (takes full available space)
                if (isLoading)
                  _buildLoadingState()
                else if (errorMessage != null)
                  _buildErrorState()
                else
                  _buildMapView(),

                // Search bar overlay (only when active)
                if (showSearchBar)
                  _buildSearchBar(),

                // Restaurant info card (bottom overlay)
                if (selectedRestaurant != null)
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: RestaurantInfoCard(
                      restaurant: selectedRestaurant!,
                      routeDistance: currentRouteDistance,
                      routeDuration: currentRouteDuration,
                      onDirectionsPressed: () => _showDirections(selectedRestaurant!),
                      onCallPressed: () => _callRestaurant(selectedRestaurant!),
                      onOrderPressed: () => _orderFromRestaurant(selectedRestaurant!),
                      onClose: () {
                        setState(() {
                          selectedRestaurant = null;
                          _clearDirections();
                        });
                        _createAllMarkers(); // Reset markers
                      },
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
      floatingActionButton: _buildFloatingActionButtons(),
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
          Text('Đang tải bản đồ và vị trí...', style: AppConstants.bodyStyle),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 64, color: Colors.grey[400]),
          const SizedBox(height: AppConstants.mediumPadding),
          Text('Lỗi tải bản đồ', style: AppConstants.titleStyle.copyWith(color: Colors.grey[600])),
          const SizedBox(height: AppConstants.smallPadding),
          Text(
            errorMessage ?? 'Đã có lỗi xảy ra',
            style: AppConstants.bodyStyle.copyWith(color: Colors.grey[500]),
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
      trafficEnabled: showTrafficLayer,
      myLocationEnabled: false,
      myLocationButtonEnabled: false,
      zoomControlsEnabled: true,
      compassEnabled: true,
      mapToolbarEnabled: false,
      onTap: (_) {
        if (selectedRestaurant != null) {
          setState(() {
            selectedRestaurant = null;
            _clearDirections();
          });
          _createAllMarkers();
        }
      },
      onCameraMove: (_) {
        if (isTrackingUser) {
          setState(() {
            isTrackingUser = false;
          });
        }
      },
    );
  }

  Widget _buildSearchBar() {
    return Positioned(
      top: AppConstants.smallPadding,
      left: AppConstants.mediumPadding,
      right: AppConstants.mediumPadding,
      child: AnimatedBuilder(
        animation: _searchAnimation,
        builder: (context, child) {
          return Transform.translate(
            offset: Offset(0, -20 * (1 - _searchAnimation.value)),
            child: Opacity(
              opacity: _searchAnimation.value,
              child: Container(
                height: 56, // Fixed height for consistency
                padding: const EdgeInsets.symmetric(horizontal: AppConstants.mediumPadding),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppConstants.mediumRadius),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.15),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Tìm nhà hàng, món ăn...',
                    hintStyle: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 16,
                    ),
                    prefixIcon: Icon(
                      Icons.search,
                      color: AppConstants.primaryColor,
                      size: 22,
                    ),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            onPressed: () => _searchController.clear(),
                            icon: Icon(
                              Icons.clear,
                              color: Colors.grey[600],
                              size: 20,
                            ),
                          )
                        : null,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 0,
                      vertical: 16,
                    ),
                  ),
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.black87,
                  ),
                  autofocus: true,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  /// Fixed height header that sits above the map (not overlaying)
  Widget _buildFixedMapHeader() {
    return Container(
      height: 90, // Fixed height to prevent layout issues
      margin: const EdgeInsets.fromLTRB(
        AppConstants.mediumPadding,
        AppConstants.smallPadding,
        AppConstants.mediumPadding,
        AppConstants.smallPadding,
      ),
      padding: const EdgeInsets.all(AppConstants.mediumPadding),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.mediumRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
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
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Bản đồ tương tác nâng cao',
                  style: AppConstants.subtitleStyle.copyWith(
                    color: AppConstants.primaryColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Text(
                      '${filteredRestaurants.length}/${restaurants.length} nhà hàng',
                      style: AppConstants.captionStyle.copyWith(
                        color: Colors.grey[600],
                        fontSize: 13,
                      ),
                    ),
                    if (filteredRestaurants.length < restaurants.length) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppConstants.primaryColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Đã lọc',
                          style: TextStyle(
                            color: AppConstants.primaryColor,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          // Status indicator
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 4,
            ),
            decoration: BoxDecoration(
              color: Colors.green.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Colors.green,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  'Sẵn sàng',
                  style: TextStyle(
                    color: Colors.green[700],
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingActionButtons() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        // Nút toggle traffic
        FloatingActionButton(
          heroTag: 'traffic',
          onPressed: _toggleTrafficLayer,
          backgroundColor: showTrafficLayer ? AppConstants.primaryColor : Colors.white,
          foregroundColor: showTrafficLayer ? Colors.white : AppConstants.primaryColor,
          mini: true,
          child: const Icon(Icons.traffic),
        ),
        
        const SizedBox(height: AppConstants.smallPadding),
        
        // Nút về vị trí người dùng
        FloatingActionButton(
          heroTag: 'location',
          onPressed: _centerOnUserLocation,
          backgroundColor: isTrackingUser ? AppConstants.primaryColor : Colors.white,
          foregroundColor: isTrackingUser ? Colors.white : AppConstants.primaryColor,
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
    );
  }

  void _showFilterDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (BuildContext context, StateSetter setModalState) {
          return Container(
            height: MediaQuery.of(context).size.height * 0.65,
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
                      const Icon(Icons.filter_list, color: Colors.white),
                      const SizedBox(width: AppConstants.smallPadding),
                      const Expanded(
                        child: Text(
                          'Bộ lọc tìm kiếm',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: const Icon(Icons.close, color: Colors.white),
                      ),
                    ],
                  ),
                ),
                
                // Filter content
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(AppConstants.mediumPadding),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Khoảng cách
                        Text(
                          'Khoảng cách tối đa: ${_maxDistance.toStringAsFixed(1)} km',
                          style: AppConstants.subtitleStyle.copyWith(
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 8),
                        SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            activeTrackColor: AppConstants.primaryColor,
                            inactiveTrackColor: AppConstants.primaryColor.withValues(alpha: 0.3),
                            thumbColor: AppConstants.primaryColor,
                            overlayColor: AppConstants.primaryColor.withValues(alpha: 0.2),
                            valueIndicatorColor: AppConstants.primaryColor,
                            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 12),
                            overlayShape: const RoundSliderOverlayShape(overlayRadius: 24),
                          ),
                          child: Slider(
                            value: _maxDistance,
                            min: 0.5,
                            max: 10.0,
                            divisions: 19,
                            label: '${_maxDistance.toStringAsFixed(1)} km',
                            onChanged: (value) {
                              setModalState(() {
                                _maxDistance = value;
                              });
                            },
                          ),
                        ),
                        
                        const SizedBox(height: AppConstants.mediumPadding),
                        
                        // Rating
                        Text(
                          'Đánh giá tối thiểu: ${_minRating.toStringAsFixed(1)} sao',
                          style: AppConstants.subtitleStyle.copyWith(
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 8),
                        SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            activeTrackColor: Colors.amber,
                            inactiveTrackColor: Colors.amber.withValues(alpha: 0.3),
                            thumbColor: Colors.amber,
                            overlayColor: Colors.amber.withValues(alpha: 0.2),
                            valueIndicatorColor: Colors.amber,
                            thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 12),
                            overlayShape: const RoundSliderOverlayShape(overlayRadius: 24),
                          ),
                          child: Slider(
                            value: _minRating,
                            min: 1.0,
                            max: 5.0,
                            divisions: 8,
                            label: '${_minRating.toStringAsFixed(1)} ⭐',
                            onChanged: (value) {
                              setModalState(() {
                                _minRating = value;
                              });
                            },
                          ),
                        ),
                        
                        const SizedBox(height: AppConstants.mediumPadding),
                        
                        // Cuisine type
                        Text(
                          'Loại ẩm thực:',
                          style: AppConstants.subtitleStyle.copyWith(
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: AppConstants.smallPadding),
                        DropdownButtonFormField<String>(
                          value: _selectedCuisine,
                          decoration: InputDecoration(
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(AppConstants.smallRadius),
                              borderSide: BorderSide(color: Colors.grey[300]!),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(AppConstants.smallRadius),
                              borderSide: BorderSide(color: AppConstants.primaryColor, width: 2),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 16,
                            ),
                          ),
                          items: [
                            'Tất cả',
                            'Món Ý', 
                            'Thức ăn nhanh', 
                            'Món Việt', 
                            'Món Nhật', 
                            'Món Ấn Độ', 
                            'Cà phê & Bánh'
                          ].map((cuisine) => DropdownMenuItem<String>(
                                value: cuisine,
                                child: Text(
                                  cuisine,
                                  style: const TextStyle(fontSize: 16),
                                ),
                              )).toList(),
                          onChanged: (value) {
                            setModalState(() {
                              _selectedCuisine = value ?? 'Tất cả';
                            });
                          },
                        ),
                        
                        const Spacer(),
                        
                        // Action buttons
                        Row(
                          children: [
                            // Reset button
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () {
                                  setModalState(() {
                                    _maxDistance = 5.0;
                                    _minRating = 1.0;
                                    _selectedCuisine = 'Tất cả';
                                  });
                                },
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  side: BorderSide(color: AppConstants.primaryColor),
                                ),
                                child: Text(
                                  'Đặt lại',
                                  style: TextStyle(
                                    color: AppConstants.primaryColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                            
                            const SizedBox(width: AppConstants.mediumPadding),
                            
                            // Apply button
                            Expanded(
                              flex: 2,
                              child: ElevatedButton(
                                onPressed: () {
                                  _applyFilters();
                                  Navigator.pop(context);
                                },
                                style: ElevatedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  backgroundColor: AppConstants.primaryColor,
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text(
                                  'Áp dụng bộ lọc',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showRestaurantList() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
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
                  const Icon(Icons.restaurant, color: Colors.white),
                  const SizedBox(width: AppConstants.smallPadding),
                  Expanded(
                    child: Text(
                      'Danh sách nhà hàng (${filteredRestaurants.length})',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.white),
                  ),
                ],
              ),
            ),
            
            // List
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(AppConstants.mediumPadding),
                itemCount: filteredRestaurants.length,
                itemBuilder: (context, index) {
                  final restaurant = filteredRestaurants[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: AppConstants.smallPadding),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: AppConstants.primaryColor,
                        child: Text(restaurant.emoji, style: const TextStyle(fontSize: 20)),
                      ),
                      title: Text(restaurant.name),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${restaurant.cuisine} • ${restaurant.priceRange}'),
                          Row(
                            children: [
                              Icon(Icons.star, color: Colors.amber, size: 16),
                              Text(' ${restaurant.rating} • ${restaurant.distanceDisplay}'),
                            ],
                          ),
                        ],
                      ),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: restaurant.isOpen ? Colors.green : Colors.red,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          restaurant.isOpen ? 'Mở cửa' : 'Đóng cửa',
                          style: const TextStyle(color: Colors.white, fontSize: 12),
                        ),
                      ),
                      onTap: () {
                        Navigator.pop(context);
                        _onRestaurantSelected(restaurant);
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
}
