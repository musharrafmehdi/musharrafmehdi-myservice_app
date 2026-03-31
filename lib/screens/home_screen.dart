import 'package:flutter/material.dart';
import '../utils/colors.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../models/property_model.dart';
import '../models/city_model.dart';
import '../models/hotel_model.dart';
import '../data/sample_data.dart'; // Added: Import sample data
import '../widgets/property_card.dart';
import '../widgets/city_card.dart';
import '../widgets/hotel_card.dart';
import 'search_screen.dart';
import 'all_cities_screen.dart';
import 'all_hotels_screen.dart';
import 'all_properties_screen.dart';
import 'all_beach_destinations_screen.dart';
import 'all_mountain_retreat_screen.dart';

/// Home Screen
class HomeScreen extends StatefulWidget {
  final ScrollController? scrollController;

  const HomeScreen({
    super.key,
    this.scrollController,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with AutomaticKeepAliveClientMixin {
  late ScrollController _scrollController;

  // Search functionality
  bool _showSearchResults = false;
  Map<String, dynamic>? _searchData;
  List<CityModel> _searchedCities = [];
  List<HotelModel> _searchedHotels = [];
  List<PropertyModel> _searchedProperties = [];

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _scrollController = widget.scrollController ?? ScrollController();
  }

  @override
  void dispose() {
    if (widget.scrollController == null) {
      _scrollController.dispose();
    }
    super.dispose();
  }

  // Perform search with received data
  void _performSearch(Map<String, dynamic> data) {
    final query = data['location'].toString().toLowerCase().trim();

    setState(() {
      // Search Cities
      _searchedCities = [
        ...sampleCities,
        ...beachDestinations,
        ...mountainDestinations,
      ].where((city) {
        return city.name.toLowerCase().contains(query) ||
            city.country.toLowerCase().contains(query) ||
            city.description.toLowerCase().contains(query);
      }).toList();

      // Search Hotels
      _searchedHotels = sampleHotels.where((hotel) {
        return hotel.name.toLowerCase().contains(query) ||
            hotel.location.toLowerCase().contains(query) ||
            hotel.amenities.any((a) => a.toLowerCase().contains(query));
      }).toList();

      // Search Properties
      _searchedProperties = sampleProperties.where((property) {
        return property.title.toLowerCase().contains(query) ||
            property.location.toLowerCase().contains(query) ||
            property.propertyType.toLowerCase().contains(query);
      }).toList();
    });
  }

  // Show search modal
  void _showSearchModal() async {
    final searchData = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      isDismissible: true,
      enableDrag: true,
      builder: (context) => const SearchScreen(),
    );

    if (searchData != null && searchData is Map<String, dynamic>) {
      _performSearch(searchData);
      setState(() {
        _showSearchResults = true;
        _searchData = searchData;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Scaffold(
      backgroundColor: Colors.white,
      body: _showSearchResults
          ? _buildSearchResultsScreen()
          : _buildNormalHomeScreen(),
    );
  }

  // Search Results Screen
  Widget _buildSearchResultsScreen() {
    final totalResults = _searchedCities.length +
        _searchedHotels.length +
        _searchedProperties.length;

    return CustomScrollView(
      controller: _scrollController,
      slivers: [
        // Back Button App Bar
        SliverAppBar(
          pinned: true,
          backgroundColor: Colors.white,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () {
              setState(() {
                _showSearchResults = false;
                _searchData = null;
              });
            },
          ),
          title: const Text(
            'Search Results',
            style: TextStyle(
              color: Colors.black,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),

        // Search Summary
        SliverToBoxAdapter(
          child: Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.primary.withOpacity(0.08),
                  AppColors.primary.withOpacity(0.12),
                ],
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppColors.primary.withOpacity(0.2),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        Icons.search_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      '$totalResults results found',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.dark,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Builder(
                  builder: (context) {
                    final location = _searchData!['location'];
                    return _buildInfoRow(
                      icon: Icons.location_on_rounded,
                      text: '$location',
                      isBold: true,
                    );
                  },
                ),
                const SizedBox(height: 12),
                Builder(
                  builder: (context) {
                    final checkIn = _searchData!['checkInDate'];
                    final checkOut = _searchData!['checkOutDate'];
                    return _buildInfoRow(
                      icon: Icons.calendar_today_rounded,
                      text: '$checkIn - $checkOut',
                    );
                  },
                ),
                const SizedBox(height: 12),
                Builder(
                  builder: (context) {
                    final adults = _searchData!['adults'];
                    final children = _searchData!['children'];
                    final infants = _searchData!['infants'];
                    return _buildInfoRow(
                      icon: Icons.people_rounded,
                      text: '$adults adults, $children children, $infants infants',
                    );
                  },
                ),
              ],
            ),
          ),
        ),

        // No Results
        if (totalResults == 0)
          SliverFillRemaining(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.lightGrey.withOpacity(0.3),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.search_off_rounded,
                      size: 60,
                      color: AppColors.grey,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'No results found',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppColors.dark,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Try adjusting your search criteria',
                    style: TextStyle(
                      fontSize: 15,
                      color: AppColors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ),

        // Cities Results
        if (_searchedCities.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      Icons.location_city_rounded,
                      color: AppColors.primary,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Cities',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Text(
                      _searchedCities.length.toString(),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverGrid(
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 18,
                crossAxisSpacing: 18,
                childAspectRatio: 0.75,
              ),
              delegate: SliverChildBuilderDelegate(
                    (context, index) {
                  return CityCard(city: _searchedCities[index]);
                },
                childCount: _searchedCities.length,
              ),
            ),
          ),
        ],

        // Hotels Results
        if (_searchedHotels.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      Icons.hotel_rounded,
                      color: AppColors.primary,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Hotels',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Text(
                      _searchedHotels.length.toString(),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                    (context, index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 18),
                    child: HotelCard(hotel: _searchedHotels[index]),
                  );
                },
                childCount: _searchedHotels.length,
              ),
            ),
          ),
        ],

        // Properties Results
        if (_searchedProperties.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Icon(
                      Icons.home_rounded,
                      color: AppColors.primary,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Properties',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.3),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Text(
                      _searchedProperties.length.toString(),
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                    (context, index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 18),
                    child: PropertyCard(property: _searchedProperties[index]),
                  );
                },
                childCount: _searchedProperties.length,
              ),
            ),
          ),
        ],

        const SliverToBoxAdapter(child: SizedBox(height: 100)),
      ],
    );
  }

  Widget _buildNormalHomeScreen() {
    return CustomScrollView(
      controller: _scrollController,
      slivers: [
        _buildSliverAppBar(),
        _buildSectionHeader(
          title: 'Cities',
          subtitle: 'Popular destinations',
          onSeeAllPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AllCitiesScreen()),
            );
          },
        ),
        _buildHorizontalList(
          itemCount: sampleCities.length,
          width: 150,
          itemBuilder: (context, index) {
            return CityCard(city: sampleCities[index]);
          },
        ),
        _buildSectionHeader(
          title: 'Hotels',
          subtitle: 'Top-rated Accommodations',
          onSeeAllPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AllHotelsScreen()),
            );
          },
        ),
        _buildHorizontalList(
          itemCount: sampleHotels.length,
          height: 300,
          width: 150,
          itemBuilder: (context, index) {
            return HotelCard(hotel: sampleHotels[index]);
          },
        ),
        _buildSectionHeader(
          title: 'Beach',
          subtitle: 'Relax by the ocean',
          onSeeAllPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => const AllBeachDestinationsScreen()),
            );
          },
        ),
        _buildHorizontalList(
          itemCount: beachDestinations.length,
          width: 150,
          itemBuilder: (context, index) {
            return CityCard(city: beachDestinations[index]);
          },
        ),
        _buildSectionHeader(
          title: 'Mountain',
          subtitle: 'Escape to the mountains',
          onSeeAllPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (context) => const AllMountainRetreatScreen()),
            );
          },
        ),
        _buildHorizontalList(
          itemCount: mountainDestinations.length,
          width: 150,
          itemBuilder: (context, index) {
            return CityCard(city: mountainDestinations[index]);
          },
        ),
        _buildSectionHeader(
          title: 'Properties',
          subtitle: 'Extraordinary stays',
          onSeeAllPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const AllPropertiesScreen()),
            );
          },
        ),
        _buildHorizontalList(
          itemCount: sampleProperties.length,
          height: 300,
          width: 150,
          itemBuilder: (context, index) {
            return PropertyCard(property: sampleProperties[index]);
          },
        ),
        const SliverToBoxAdapter(child: SizedBox(height: 100)),
      ],
    );
  }

  Widget _buildSliverAppBar() {
    return SliverPersistentHeader(
      pinned: true,
      floating: false,
      delegate: _SearchHeaderDelegate(
        onSearchTap: _showSearchModal,
      ),
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required String subtitle,
    VoidCallback? onSeeAllPressed,
  }) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: Colors.black,
                          letterSpacing: -0.5,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.grey,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Material(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  child: InkWell(
                    onTap: onSeeAllPressed,
                    borderRadius: BorderRadius.circular(20),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'See all',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 16,
                            color: AppColors.primary,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHorizontalList({
    required int itemCount,
    required Widget Function(BuildContext, int) itemBuilder,
    double? height,
    double? width,
  }) {
    return SliverToBoxAdapter(
      child: SizedBox(
        height: height ?? 190,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 20),
          itemCount: itemCount,
          cacheExtent: 500,
          addAutomaticKeepAlives: true,
          addRepaintBoundaries: true,
          physics: const BouncingScrollPhysics(),
          itemBuilder: (context, index) {
            return Container(
              width: width ?? 100,
              margin: EdgeInsets.only(
                right: index == itemCount - 1 ? 0 : 12,
              ),
              child: itemBuilder(context, index),
            );
          },
        ),
      ),
    );
  }

  Widget _buildInfoRow({
    required IconData icon,
    required String text,
    bool isBold = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.7),
        borderRadius: BorderRadius.circular(14), // CHANGED: 10 → 14
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 16,
            color: AppColors.primary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isBold ? FontWeight.w600 : FontWeight.w400,
                color: isBold ? Colors.black : AppColors.grey.withOpacity(0.9),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// Search Header Delegate - Glassmorphic style like navigation
class _SearchHeaderDelegate extends SliverPersistentHeaderDelegate {
  final VoidCallback onSearchTap;

  _SearchHeaderDelegate({
    required this.onSearchTap,
  });

  @override
  double get minExtent => 80.0;

  @override
  double get maxExtent => 96.0;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    final double shrinkProgress = (shrinkOffset / (maxExtent - minExtent)).clamp(0.0, 1.0);
    final double currentExtent = (maxExtent - shrinkOffset).clamp(minExtent, maxExtent);

    final double searchBarHeight = 56 - (shrinkProgress * 6);
    final double searchBarTopPadding = 24 - (shrinkProgress * 8);
    final double searchIconSize = 24 - (shrinkProgress * 2);
    final double searchFontSize = 16 - (shrinkProgress * 2);
    final double searchBarRadius = 16 - (shrinkProgress * 2);

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: currentExtent,
        minHeight: currentExtent,
      ),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.white,
              Colors.white.withOpacity(0.98),
            ],
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, searchBarTopPadding, 20, 12),
          child: GestureDetector(
            onTap: onSearchTap,
            child: Container(
              height: searchBarHeight,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(searchBarRadius),
                border: Border.all(
                  color: AppColors.lightGrey.withOpacity(0.3),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                  BoxShadow(
                    color: Colors.white,
                    blurRadius: 4,
                    offset: const Offset(0, -1),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const SizedBox(width: 16),
                  SvgPicture.asset(
                    'assets/icons/search.svg',
                    width: searchIconSize,
                    height: searchIconSize,
                    colorFilter: const ColorFilter.mode(Color(0xFF13AD5C), BlendMode.srcIn),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Where to?',
                      style: TextStyle(
                        fontSize: searchFontSize,
                        fontWeight: FontWeight.w600,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(_SearchHeaderDelegate oldDelegate) {
    return false;
  }
}
