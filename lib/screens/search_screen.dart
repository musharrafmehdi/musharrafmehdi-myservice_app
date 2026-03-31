import 'package:flutter/material.dart';
import '../utils/colors.dart';
// Real data imports
import '../models/city_model.dart';
import '../models/hotel_model.dart';
import '../models/property_model.dart';
import '../data/sample_data.dart'; // Added: Import sample data
import '../screens/city_detail_screen.dart';
import '../screens/hotel_detail_screen.dart';
import '../screens/property_detail_screen.dart';
import 'main_navigation.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({Key? key}) : super(key: key);

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _searchController = TextEditingController();
  String _checkInDate = ' ';
  String _checkOutDate = ' ';
  int _adults = 0;
  int _children = 0;
  int _infants = 0;

  // Search results
  List<CityModel> _searchedCities = [];
  List<HotelModel> _searchedHotels = [];
  List<PropertyModel> _searchedProperties = [];
  bool _isSearching = false;

  // Track if mandatory steps are completed
  bool _datesSelected = false;
  bool _guestsSelected = false;

  @override
  void initState() {
    super.initState();
    // Listen to text changes to toggle button
    _searchController.addListener(() {
      setState(() {}); // Rebuild to show/hide buttons
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // NEW - When user presses Enter or clicks Next
  void _handleSearchSubmit() {
    if (_searchController.text.trim().isNotEmpty) {
      // Show When modal
      _showWhenPicker();
    }
  }

  // Search functionality (runs after all selections)
  void _performSearch() {
    final query = _searchController.text.toLowerCase().trim();

    setState(() {
      _isSearching = query.isNotEmpty;

      if (query.isEmpty) {
        _searchedCities = [];
        _searchedHotels = [];
        _searchedProperties = [];
      } else {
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
      }
    });
  }

  void _showFilterModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const _FilterModal(),
    );
  }

  void _showWhenPicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      isDismissible: false,
      enableDrag: false,
      builder: (context) => WillPopScope(
        onWillPop: () async => false,
        child: _WhenPickerModal(
          checkInDate: _checkInDate,
          checkOutDate: _checkOutDate,
          onDatesSelected: (checkIn, checkOut) {
            setState(() {
              _checkInDate = checkIn;
              _checkOutDate = checkOut;
              _datesSelected = true;
            });
            Navigator.pop(context);

            // After dates selected, show Who modal
            Future.delayed(const Duration(milliseconds: 300), () {
              _showWhoPicker();
            });
          },
          onCancel: () {
            // Cancel - reset everything
            setState(() {
              _datesSelected = false;
              _guestsSelected = false;
            });
            Navigator.pop(context);
          },
        ),
      ),
    );
  }

  void _showWhoPicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      isDismissible: false,
      enableDrag: false,
      builder: (context) => WillPopScope(
        onWillPop: () async => false,
        child: _WhoPickerModal(
          adults: _adults,
          children: _children,
          infants: _infants,
          onDone: (adults, children, infants) {
            setState(() {
              _adults = adults;
              _children = children;
              _infants = infants;
              _guestsSelected = true;
            });
            Navigator.pop(context); // Close Who modal

            // After guests selected, go back to HomeScreen with search data
            Navigator.pop(context, {
              'location': _searchController.text,
              'checkInDate': _checkInDate,
              'checkOutDate': _checkOutDate,
              'adults': _adults,
              'children': _children,
              'infants': _infants,
            });
          },
          onCancel: () {
            // Cancel - reset everything
            setState(() {
              _checkInDate = ' ';
              _checkOutDate = ' ';
              _adults = 0;
              _children = 0;
              _infants = 0;
              _datesSelected = false;
              _guestsSelected = false;
            });
            Navigator.pop(context);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // MODIFIED: Modal bottom sheet container with rounded top corners (TEMPLATE STYLE!)
    return Container(
      height: MediaQuery.of(context).size.height * 0.95, // 95% of screen height
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            children: [
              // NEW: Close button in top-right corner
              Padding(
                padding: const EdgeInsets.only(right: 16, top: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Drag indicator (centered)
                    Expanded(
                      child: Center(
                        child: Container(
                          width: 40,
                          height: 4,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                    ),
                    // Close button
                    IconButton(
                      icon: Icon(
                        Icons.close,
                        color: AppColors.dark,
                        size: 28,
                      ),
                      onPressed: () => Navigator.pop(context),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              ),
              // Search Bar with Filter and MyService AI - EXACT SAME DESIGN
              Padding(
                padding: const EdgeInsets.all(16),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.grey.shade50,
                    borderRadius: BorderRadius.circular(30),
                    border: Border.all(
                      color: Colors.grey.shade300,
                      width: 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      // Filter Icon (Left)
                      IconButton(
                        icon: Icon(
                          Icons.tune,
                          color: AppColors.dark,
                          size: 28,
                        ),
                        onPressed: _showFilterModal,
                      ),

                      // Search TextField
                      Expanded(
                        child: TextField(
                          controller: _searchController,
                          autofocus: false,
                          textInputAction: TextInputAction.search,
                          onSubmitted: (value) => _handleSearchSubmit(),
                          decoration: InputDecoration(
                            hintText: 'Where are you going?',
                            hintStyle: TextStyle(
                              color: Colors.grey.shade400,
                              fontSize: 15,
                              fontWeight: FontWeight.w400,
                            ),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 16,
                            ),
                          ),
                        ),
                      ),

                      // Dynamic Button: MyService AI OR Green Search Icon
                      _searchController.text.isEmpty
                          ? Container(
                        // MyService AI Button - Show when empty
                        margin: const EdgeInsets.only(right: 8),
                        child: Material(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(20),
                          child: InkWell(
                            onTap: () {
                              // Redirect to Main Navigation AI Tab
                              Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const MainNavigation(initialIndex: 1),
                                ),
                                    (route) => false, // Remove all previous routes
                              );
                            },
                            borderRadius: BorderRadius.circular(20),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.chat_bubble_outline,
                                    color: Colors.white,
                                    size: 16,
                                  ),
                                  const SizedBox(width: 6),
                                  const Text(
                                    'MyService AI',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      )
                          : Container(
                        // Green Search Icon - Show when typing
                        margin: const EdgeInsets.only(right: 8),
                        child: Material(
                          color: AppColors.primary,
                          shape: const CircleBorder(),
                          child: InkWell(
                            onTap: _handleSearchSubmit,
                            borderRadius: BorderRadius.circular(50),
                            child: Container(
                              padding: const EdgeInsets.all(12),
                              child: Icon(
                                Icons.search,
                                color: Colors.white,
                                size: 28,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Always show original content (recent search)
              Expanded(
                child: _buildOriginalContent(),
              ),
            ],  // End of Column children
          ),    // End of Column widget
        ),      // End of SafeArea widget
      ),        // End of Scaffold widget
    );          // End of Container widget and return statement
  }

  // Search Results Widget
  Widget _buildSearchResults() {
    final totalResults = _searchedCities.length +
        _searchedHotels.length +
        _searchedProperties.length;

    if (totalResults == 0) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 64, color: AppColors.grey),
            const SizedBox(height: 16),
            Text(
              'No results found',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.dark,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Try different search terms', style: TextStyle(fontSize: 14, color: AppColors.grey),
            ),
          ],
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Results summary
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '$totalResults results found',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.dark,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '📅 $_checkInDate - $_checkOutDate',
                style: TextStyle(fontSize: 13, color: AppColors.grey),
              ),
              Text(
                '👥 $_adults adults, $_children children, $_infants infants',
                style: TextStyle(fontSize: 13, color: AppColors.grey),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),

        // Cities
        if (_searchedCities.isNotEmpty) ...[
          _buildSectionHeader('Cities', _searchedCities.length),
          const SizedBox(height: 12),
          ..._searchedCities.map((city) => _buildCityCard(city)),
          const SizedBox(height: 24),
        ],

        // Hotels
        if (_searchedHotels.isNotEmpty) ...[
          _buildSectionHeader('Hotels', _searchedHotels.length),
          const SizedBox(height: 12),
          ..._searchedHotels.map((hotel) => _buildHotelCard(hotel)),
          const SizedBox(height: 24),
        ],

        // Properties
        if (_searchedProperties.isNotEmpty) ...[
          _buildSectionHeader('Properties', _searchedProperties.length),
          const SizedBox(height: 12),
          ..._searchedProperties.map((property) => _buildPropertyCard(property)),
        ],
      ],
    );
  }

  Widget _buildSectionHeader(String title, int count) {
    return Row(
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            count.toString(),
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCityCard(CityModel city) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => CityDetailScreen(city: city),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.lightGrey),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.network(
                city.imageUrl,
                width: 80,
                height: 80,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 80,
                    height: 80,
                    color: AppColors.lightGrey,
                    child: Icon(Icons.location_city, color: AppColors.grey),
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    city.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    city.country,
                    style: TextStyle(fontSize: 14, color: AppColors.grey),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.star, size: 14, color: AppColors.rating),
                      const SizedBox(width: 4),
                      Text(
                        '${city.rating} · ${city.properties}+ properties',
                        style: TextStyle(fontSize: 12, color: AppColors.grey),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, size: 16, color: AppColors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildHotelCard(HotelModel hotel) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => HotelDetailScreen(hotel: hotel),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.lightGrey),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.network(
                hotel.imageUrl,
                width: 80,
                height: 80,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 80,
                    height: 80,
                    color: AppColors.lightGrey,
                    child: Icon(Icons.hotel, color: AppColors.grey),
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (hotel.isLuxury)
                    Container(
                      margin: const EdgeInsets.only(bottom: 4),
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.rating,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'LUXURY',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  Text(
                    hotel.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    hotel.location,
                    style: TextStyle(fontSize: 14, color: AppColors.grey),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.star, size: 14, color: AppColors.rating),
                      const SizedBox(width: 4),
                      Text(
                        '${hotel.rating} (${hotel.reviews})',
                        style: TextStyle(fontSize: 12, color: AppColors.grey),
                      ),
                      const Spacer(),
                      Text(
                        '\$${hotel.pricePerNight.toInt()}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      Text(
                        '/night',
                        style: TextStyle(fontSize: 11, color: AppColors.grey),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPropertyCard(PropertyModel property) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => PropertyDetailsScreen(property: property),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.lightGrey),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.network(
                property.images.first,
                width: 80,
                height: 80,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 80,
                    height: 80,
                    color: AppColors.lightGrey,
                    child: Icon(Icons.home, color: AppColors.grey),
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (property.isSuperhost)
                    Container(
                      margin: const EdgeInsets.only(bottom: 4),
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.success,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'SUPERHOST',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  Text(
                    property.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    property.location,
                    style: TextStyle(fontSize: 14, color: AppColors.grey),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.star, size: 14, color: AppColors.rating),
                      const SizedBox(width: 4),
                      Text(
                        '${property.rating} (${property.reviews})',
                        style: TextStyle(fontSize: 12, color: AppColors.grey),
                      ),
                      const Spacer(),
                      Text(
                        '\$${property.price.toInt()}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      Text(
                        '/night',
                        style: TextStyle(fontSize: 11, color: AppColors.grey),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ORIGINAL Content - Recent Search Section
  Widget _buildOriginalContent() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Recent Search Section
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Recent Search',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 16),
                // Show recent cities from sampleCities
                ...sampleCities.take(5).map((city) => _RecentSearchItem(
                  cityName: city.name,
                  country: city.country,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CityDetailScreen(city: city),
                      ),
                    );
                  },
                )),
              ],
            ),
          ),

          // Spacer to push bottom section down
          const SizedBox(height: 24),

          // When and Who Section at Bottom - NEW DESIGN
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                // When Card
                _buildNewWhenCard(),
                const SizedBox(height: 12),
                // Who Card
                _buildNewWhoCard(),
                const SizedBox(height: 24),
                // Clear all and Next buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: () {
                        setState(() {
                          _checkInDate = ' ';
                          _checkOutDate = ' ';
                          _adults = 0;
                          _children = 0;
                          _infants = 0;
                          _datesSelected = false;
                          _guestsSelected = false;
                        });
                      },
                      child: const Text(
                        'Clear all',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: (_datesSelected && _guestsSelected)
                          ? () {
                        _performSearch();
                        Navigator.pop(context);
                      }
                          : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 48,
                          vertical: 16,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Next',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // NEW: When Card with Template Design
  Widget _buildNewWhenCard() {
    return InkWell(
      onTap: _showWhenPicker,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                Icons.calendar_today_outlined,
                color: Colors.orange.shade700,
                size: 28,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'When?',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    (_checkInDate.trim().isEmpty || _checkInDate == ' ')
                        ? 'Select Date'
                        : '$_checkInDate - $_checkOutDate',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // NEW: Who Card with Template Design
  Widget _buildNewWhoCard() {
    return InkWell(
      onTap: _showWhoPicker,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey.shade300),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                Icons.person_outline,
                color: Colors.green.shade700,
                size: 28,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Who?',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    _adults == 0 && _children == 0 && _infants == 0
                        ? '1 guest'
                        : _buildGuestSummary(),
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _buildGuestSummary() {
    List<String> parts = [];
    if (_adults > 0) parts.add('$_adults adult${_adults > 1 ? 's' : ''}');
    if (_children > 0) parts.add('$_children child${_children > 1 ? 'ren' : ''}');
    if (_infants > 0) parts.add('$_infants infant${_infants > 1 ? 's' : ''}');
    return parts.join(', ');
  }
}

// ALL ORIGINAL WIDGETS - EXACT SAME (continuing from your file...)

// When Picker Modal - Modified for cancel button
class _WhenPickerModal extends StatefulWidget {
  final String checkInDate;
  final String checkOutDate;
  final Function(String, String) onDatesSelected;
  final VoidCallback? onCancel;

  const _WhenPickerModal({
    required this.checkInDate,
    required this.checkOutDate,
    required this.onDatesSelected,
    this.onCancel,
  });

  @override
  State<_WhenPickerModal> createState() => _WhenPickerModalState();
}

class _WhenPickerModalState extends State<_WhenPickerModal> {
  DateTime _currentMonth = DateTime.now();
  DateTime? _checkInDate;
  DateTime? _checkOutDate;

  void _previousMonth() {
    setState(() {
      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month - 1);
    });
  }

  void _nextMonth() {
    setState(() {
      _currentMonth = DateTime(_currentMonth.year, _currentMonth.month + 1);
    });
  }

  String _getMonthYear() {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'
    ];
    return '${months[_currentMonth.month - 1]} ${_currentMonth.year}';
  }

  void _handleDateTap(DateTime date) {
    setState(() {
      if (_checkInDate == null) {
        _checkInDate = date;
        _checkOutDate = null;
      } else if (_checkOutDate == null) {
        if (date.isAfter(_checkInDate!)) {
          _checkOutDate = date;
        } else {
          _checkInDate = date;
          _checkOutDate = null;
        }
      } else {
        _checkInDate = date;
        _checkOutDate = null;
      }
    });
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Find Perfect Hotels',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (widget.onCancel != null)
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: widget.onCancel,
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Icon(Icons.calendar_today_outlined, color: AppColors.primary),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'When?',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Text(
                              'Check in: ',
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.grey,
                              ),
                            ),
                            Text(
                              _checkInDate != null ? _formatDate(_checkInDate!) : 'Add date',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Colors.black,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Text(
                              'Check out: ',
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.grey,
                              ),
                            ),
                            Text(
                              _checkOutDate != null ? _formatDate(_checkOutDate!) : 'Add date',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: Colors.black,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),

          Divider(color: AppColors.lightGrey),

          // Calendar
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.chevron_left),
                        onPressed: _previousMonth,
                      ),
                      Text(
                        _getMonthYear(),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.chevron_right),
                        onPressed: _nextMonth,
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun']
                        .map((day) => SizedBox(
                      width: 40,
                      child: Text(
                        day,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.grey,
                        ),
                      ),
                    ))
                        .toList(),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: _buildCalendar(),
                  ),
                ],
              ),
            ),
          ),

          // Bottom buttons
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.lightGrey)),
            ),
            child: Row(
              children: [
                TextButton(
                  onPressed: () {
                    setState(() {
                      _checkInDate = null;
                      _checkOutDate = null;
                    });
                  },
                  child: Text(
                    'Clear all',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.dark,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
                const Spacer(),
                ElevatedButton(
                  onPressed: (_checkInDate != null && _checkOutDate != null)
                      ? () {
                    widget.onDatesSelected(
                      _formatDate(_checkInDate!),
                      _formatDate(_checkOutDate!),
                    );
                  }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2D5F3F),
                    disabledBackgroundColor: Colors.grey.shade300,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Next',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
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

  Widget _buildCalendar() {
    final firstDay = DateTime(_currentMonth.year, _currentMonth.month, 1);
    final lastDay = DateTime(_currentMonth.year, _currentMonth.month + 1, 0);
    final daysInMonth = lastDay.day;
    final startWeekday = firstDay.weekday;

    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        childAspectRatio: 1,
      ),
      itemCount: daysInMonth + startWeekday - 1,
      itemBuilder: (context, index) {
        if (index < startWeekday - 1) {
          return const SizedBox();
        }

        final day = index - startWeekday + 2;
        final date = DateTime(_currentMonth.year, _currentMonth.month, day);

        final isCheckIn = _checkInDate != null &&
            _checkInDate!.year == date.year &&
            _checkInDate!.month == date.month &&
            _checkInDate!.day == date.day;

        final isCheckOut = _checkOutDate != null &&
            _checkOutDate!.year == date.year &&
            _checkOutDate!.month == date.month &&
            _checkOutDate!.day == date.day;

        final isBetween = _checkInDate != null &&
            _checkOutDate != null &&
            date.isAfter(_checkInDate!) &&
            date.isBefore(_checkOutDate!);

        Color? backgroundColor;
        if (isCheckIn || isCheckOut) {
          backgroundColor = const Color(0xFF13AD5C);
        } else if (isBetween) {
          backgroundColor = const Color(0xFF13AD5C).withOpacity(0.2);
        }

        return GestureDetector(
          onTap: () => _handleDateTap(date),
          child: Container(
            margin: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: backgroundColor ?? Colors.transparent,
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                day.toString(),
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: (isCheckIn || isCheckOut) ? FontWeight.w600 : FontWeight.normal,
                  color: (isCheckIn || isCheckOut) ? Colors.white : Colors.black,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

// Who Picker Modal - Modified with Search button
class _WhoPickerModal extends StatefulWidget {
  final int adults;
  final int children;
  final int infants;
  final Function(int, int, int) onDone;
  final VoidCallback? onCancel;

  const _WhoPickerModal({
    required this.adults,
    required this.children,
    required this.infants,
    required this.onDone,
    this.onCancel,
  });

  @override
  State<_WhoPickerModal> createState() => _WhoPickerModalState();
}

class _WhoPickerModalState extends State<_WhoPickerModal> {
  late int _adults;
  late int _children;
  late int _infants;

  @override
  void initState() {
    super.initState();
    _adults = widget.adults == 0 ? 1 : widget.adults;
    _children = widget.children;
    _infants = widget.infants;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.65,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Find Perfect Hotels',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    if (widget.onCancel != null)
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: widget.onCancel,
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Icon(Icons.person_outline, color: AppColors.primary),
                    const SizedBox(width: 12),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Who?',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Text(
                          '${_adults + _children + _infants} guest${(_adults + _children + _infants) > 1 ? 's' : ''}',
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),

          Divider(color: AppColors.lightGrey),

          // Guest Counters
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  _buildCounter(
                    'Adults',
                    'Ages 12 or above',
                    _adults,
                        () => setState(() {
                      if (_adults > 1) _adults--;
                    }),
                        () => setState(() => _adults++),
                  ),
                  const SizedBox(height: 20),
                  _buildCounter(
                    'Children',
                    'Under age 12',
                    _children,
                        () => setState(() {
                      if (_children > 0) _children--;
                    }),
                        () => setState(() => _children++),
                  ),
                  const SizedBox(height: 20),
                  _buildCounter(
                    'Infants',
                    'Under age 2',
                    _infants,
                        () => setState(() {
                      if (_infants > 0) _infants--;
                    }),
                        () => setState(() => _infants++),
                  ),
                ],
              ),
            ),
          ),

          // Bottom buttons - CHANGED: "Search" instead of "Next"
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: AppColors.lightGrey)),
            ),
            child: Row(
              children: [
                TextButton(
                  onPressed: () {
                    setState(() {
                      _adults = 1;
                      _children = 0;
                      _infants = 0;
                    });
                  },
                  child: Text(
                    'Clear all',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.dark,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
                const Spacer(),
                ElevatedButton(
                  onPressed: () => widget.onDone(_adults, _children, _infants),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF13AD5C),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Search', // CHANGED from "Next" to "Search"
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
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

  Widget _buildCounter(
      String title,
      String subtitle,
      int count,
      VoidCallback onDecrement,
      VoidCallback onIncrement,
      ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 14,
                color: AppColors.grey,
              ),
            ),
          ],
        ),
        Row(
          children: [
            IconButton(
              onPressed: onDecrement,
              icon: Icon(
                Icons.remove_circle_outline,
                color: (count > (title == 'Adults' ? 1 : 0))
                    ? AppColors.dark
                    : AppColors.grey,
              ),
            ),
            Text(
              count.toString(),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
            IconButton(
              onPressed: onIncrement,
              icon: Icon(
                Icons.add_circle_outline,
                color: AppColors.dark,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// Filter Modal, Region Card, Destination Item - ALL EXACT SAME FROM YOUR FILE
// (Keeping all the original code from your file - exact copy)

class _FilterModal extends StatefulWidget {
  const _FilterModal();

  @override
  State<_FilterModal> createState() => _FilterModalState();
}

class _FilterModalState extends State<_FilterModal> {
  RangeValues _priceRange = const RangeValues(50, 500);
  Set<String> _selectedAmenities = {};
  Set<String> _selectedPropertyTypes = {};
  Set<String> _selectedRoomTypes = {};
  String _selectedCancellation = 'Flexible';
  double _minRating = 3.0;
  bool _instantBook = false;
  bool _selfCheckIn = false;
  bool _superhost = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.9,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppColors.lightGrey),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: () {
                    setState(() {
                      _priceRange = const RangeValues(50, 500);
                      _selectedAmenities.clear();
                      _selectedPropertyTypes.clear();
                      _selectedRoomTypes.clear();
                      _selectedCancellation = 'Flexible';
                      _minRating = 3.0;
                      _instantBook = false;
                      _selfCheckIn = false;
                      _superhost = false;
                    });
                  },
                  child: const Text(
                    'Clear all',
                    style: TextStyle(
                      fontSize: 16,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
                const Text(
                  'Filters',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle('Price range'),
                  const SizedBox(height: 8),
                  Text(
                    '\$${_priceRange.start.round()} - \$${_priceRange.end.round()}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  RangeSlider(
                    values: _priceRange,
                    min: 0,
                    max: 1000,
                    divisions: 100,
                    activeColor: AppColors.primary,
                    onChanged: (values) {
                      setState(() => _priceRange = values);
                    },
                  ),

                  const SizedBox(height: 24),
                  Divider(color: AppColors.lightGrey),
                  const SizedBox(height: 24),

                  _buildSectionTitle('Property type'),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      'House', 'Apartment', 'Villa', 'Hotel', 'Resort',
                      'Condo', 'Cottage', 'Townhouse', 'Bungalow', 'Cabin',
                    ].map((type) => _buildChip(
                      type,
                      _selectedPropertyTypes.contains(type),
                          () {
                        setState(() {
                          if (_selectedPropertyTypes.contains(type)) {
                            _selectedPropertyTypes.remove(type);
                          } else {
                            _selectedPropertyTypes.add(type);
                          }
                        });
                      },
                    )).toList(),
                  ),

                  const SizedBox(height: 24),
                  Divider(color: AppColors.lightGrey),
                  const SizedBox(height: 24),

                  _buildSectionTitle('Room type'),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      'Entire place', 'Private room', 'Shared room', 'Hotel room',
                    ].map((type) => _buildChip(
                      type,
                      _selectedRoomTypes.contains(type),
                          () {
                        setState(() {
                          if (_selectedRoomTypes.contains(type)) {
                            _selectedRoomTypes.remove(type);
                          } else {
                            _selectedRoomTypes.add(type);
                          }
                        });
                      },
                    )).toList(),
                  ),

                  const SizedBox(height: 24),
                  Divider(color: AppColors.lightGrey),
                  const SizedBox(height: 24),

                  _buildSectionTitle('Amenities'),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      'WiFi', 'Kitchen', 'Air conditioning', 'Heating', 'TV',
                      'Washer', 'Dryer', 'Free parking', 'Paid parking', 'Pool',
                      'Hot tub', 'Gym', 'Elevator', 'Wheelchair accessible',
                      'Pets allowed', 'Smoking allowed', 'Breakfast', 'Workspace',
                      'Fireplace', 'Iron', 'Hair dryer', 'Hangers', 'Bed linens',
                      'Extra pillows', 'Cleaning products', 'Shampoo', 'Body soap',
                      'Hot water', 'Essentials', 'First aid kit', 'Fire extinguisher',
                      'Smoke alarm', 'Carbon monoxide alarm', 'Lock on bedroom',
                    ].map((amenity) => _buildChip(
                      amenity,
                      _selectedAmenities.contains(amenity),
                          () {
                        setState(() {
                          if (_selectedAmenities.contains(amenity)) {
                            _selectedAmenities.remove(amenity);
                          } else {
                            _selectedAmenities.add(amenity);
                          }
                        });
                      },
                    )).toList(),
                  ),

                  const SizedBox(height: 24),
                  Divider(color: AppColors.lightGrey),
                  const SizedBox(height: 24),

                  _buildSectionTitle('Booking options'),
                  const SizedBox(height: 12),
                  _buildSwitchTile(
                    'Instant Book',
                    'Listings you can book without waiting for host approval',
                    _instantBook,
                        (value) => setState(() => _instantBook = value),
                  ),
                  _buildSwitchTile(
                    'Self check-in',
                    'Easy access to the property once you arrive',
                    _selfCheckIn,
                        (value) => setState(() => _selfCheckIn = value),
                  ),
                  _buildSwitchTile(
                    'Superhost',
                    'Stay with recognized hosts',
                    _superhost,
                        (value) => setState(() => _superhost = value),
                  ),

                  const SizedBox(height: 24),
                  Divider(color: AppColors.lightGrey),
                  const SizedBox(height: 24),

                  _buildSectionTitle('Cancellation policy'),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      'Flexible', 'Moderate', 'Strict', 'Super strict',
                    ].map((policy) => _buildChip(
                      policy,
                      _selectedCancellation == policy,
                          () {
                        setState(() => _selectedCancellation = policy);
                      },
                    )).toList(),
                  ),

                  const SizedBox(height: 24),
                  Divider(color: AppColors.lightGrey),
                  const SizedBox(height: 24),

                  _buildSectionTitle('Minimum rating'),
                  const SizedBox(height: 8),
                  Text(
                    '${_minRating.toStringAsFixed(1)}+',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Slider(
                    value: _minRating,
                    min: 1.0,
                    max: 5.0,
                    divisions: 40,
                    activeColor: AppColors.primary,
                    onChanged: (value) {
                      setState(() => _minRating = value);
                    },
                  ),

                  const SizedBox(height: 24),
                  Divider(color: AppColors.lightGrey),
                  const SizedBox(height: 24),

                  _buildSectionTitle('Accessibility features'),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      'Step-free access', 'Wide doorways', 'Accessible bathroom',
                      'Grab bars', 'Roll-in shower', 'Raised toilet',
                      'Lowered bed', 'Elevator access',
                    ].map((feature) => _buildChip(
                      feature,
                      _selectedAmenities.contains(feature),
                          () {
                        setState(() {
                          if (_selectedAmenities.contains(feature)) {
                            _selectedAmenities.remove(feature);
                          } else {
                            _selectedAmenities.add(feature);
                          }
                        });
                      },
                    )).toList(),
                  ),

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),

          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border(
                top: BorderSide(color: AppColors.lightGrey),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${_selectedAmenities.length + _selectedPropertyTypes.length + _selectedRoomTypes.length} filters applied',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.grey,
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Filters applied!')),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    'Show results',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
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

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildChip(String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary.withOpacity(0.1) : Colors.white,
          border: Border.all(
            color: selected ? AppColors.primary : AppColors.lightGrey,
            width: selected ? 2 : 1,
          ),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
            color: selected ? AppColors.primary : AppColors.dark,
          ),
        ),
      ),
    );
  }

  Widget _buildSwitchTile(
      String title,
      String subtitle,
      bool value,
      Function(bool) onChanged,
      ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.grey,
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: AppColors.primary,
          ),
        ],
      ),
    );
  }
}

// Recent Search Item Widget - Template Design
class _RecentSearchItem extends StatelessWidget {
  final String cityName;
  final String country;
  final VoidCallback onTap;

  const _RecentSearchItem({
    Key? key,
    required this.cityName,
    required this.country,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                Icons.location_on,
                color: Colors.blue.shade700,
                size: 28,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    cityName,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                  Text(
                    country,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
