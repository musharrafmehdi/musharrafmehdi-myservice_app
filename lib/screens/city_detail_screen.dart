import 'package:flutter/material.dart';
import '../models/city_model.dart';
import '../utils/colors.dart';

/// City Detail Screen - Shows comprehensive city information
/// Content inspired by worldsbestcities.com with user's theme
class CityDetailScreen extends StatefulWidget {
  final CityModel city;

  const CityDetailScreen({super.key, required this.city});

  @override
  State<CityDetailScreen> createState() => _CityDetailScreenState();
}

class _CityDetailScreenState extends State<CityDetailScreen> {
  int _currentImageIndex = 0;
  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          // Image Header with City Name
          _buildImageHeader(),

          // City Details
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),

                // City Name & Country
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.city.name,
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        widget.city.country,
                        style: TextStyle(
                          fontSize: 18,
                          color: AppColors.grey,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Rating & Stats Card
                _buildRatingStatsCard(),

                const SizedBox(height: 24),

                // Key Facts Section
                _buildSectionTitle('Key Facts'),
                _buildKeyFact(
                  icon: Icons.people_outline,
                  title: 'Population',
                  value: _getCityPopulation(),
                ),
                _buildKeyFact(
                  icon: Icons.location_city,
                  title: 'Properties',
                  value: '${widget.city.properties}+ available',
                ),
                _buildKeyFact(
                  icon: Icons.language,
                  title: 'Language',
                  value: _getCityLanguage(),
                ),
                _buildKeyFact(
                  icon: Icons.access_time,
                  title: 'Timezone',
                  value: _getCityTimezone(),
                ),
                _buildKeyFact(
                  icon: Icons.wb_sunny_outlined,
                  title: 'Climate',
                  value: _getCityClimate(),
                ),

                const SizedBox(height: 32),

                // Highlighted Rankings Section
                _buildSectionTitle('Highlighted Rankings'),
                _buildRankingCard('Sights & Landmarks', '#${_getRanking('sights')}'),
                _buildRankingCard('Restaurants', '#${_getRanking('restaurants')}'),
                _buildRankingCard('Nightlife', '#${_getRanking('nightlife')}'),
                _buildRankingCard('Culture', '#${_getRanking('culture')}'),

                const SizedBox(height: 32),

                // Description Section
                _buildSectionTitle('About ${widget.city.name}'),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    _getCityDescription(),
                    style: TextStyle(
                      fontSize: 15,
                      color: AppColors.grey,
                      height: 1.7,
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                // Why Visit Section
                _buildSectionTitle('Why Visit ${widget.city.name}?'),
                _buildWhyVisitPoint(
                  '🏛️',
                  'Rich History & Culture',
                  'Explore centuries of heritage through iconic landmarks and museums.',
                ),
                _buildWhyVisitPoint(
                  '🍽️',
                  'World-Class Cuisine',
                  'Experience diverse culinary delights from Michelin-starred restaurants to street food.',
                ),
                _buildWhyVisitPoint(
                  '🎭',
                  'Vibrant Arts Scene',
                  'Immerse yourself in theaters, galleries, and cultural performances.',
                ),
                _buildWhyVisitPoint(
                  '🛍️',
                  'Shopping Paradise',
                  'From luxury boutiques to local markets, find everything you desire.',
                ),

                const SizedBox(height: 32),

                // Best Time to Visit
                _buildSectionTitle('Best Time to Visit'),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppColors.primary.withOpacity(0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.wb_sunny,
                          color: AppColors.primary,
                          size: 32,
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _getBestTimeToVisit(),
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.black,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Pleasant weather and fewer crowds',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 32),

                // Explore Properties Button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Exploring properties in ${widget.city.name}...'),
                            backgroundColor: AppColors.primary,
                          ),
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.explore, size: 22),
                          const SizedBox(width: 12),
                          Text(
                            'Explore ${widget.city.properties}+ Properties',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 40),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageHeader() {
    return SliverAppBar(
      expandedHeight: 300,
      pinned: true,
      backgroundColor: Colors.white,
      leading: Padding(
        padding: const EdgeInsets.all(8.0),
        child: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.9),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 8,
                ),
              ],
            ),
            child: const Icon(
              Icons.arrow_back,
              color: Colors.black,
            ),
          ),
        ),
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              widget.city.imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  color: AppColors.lightGrey,
                  child: Icon(
                    Icons.location_city,
                    size: 100,
                    color: AppColors.grey,
                  ),
                );
              },
            ),
            // Gradient overlay
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withOpacity(0.7),
                  ],
                ),
              ),
            ),
            // City description overlay
            Positioned(
              bottom: 16,
              left: 16,
              right: 16,
              child: Text(
                widget.city.description,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  shadows: [
                    Shadow(
                      color: Colors.black54,
                      blurRadius: 8,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRatingStatsCard() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.lightGrey),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          // Rating
          Expanded(
            child: Column(
              children: [
                Icon(
                  Icons.star,
                  size: 48,
                  color: AppColors.rating,
                ),
                const SizedBox(height: 8),
                Text(
                  widget.city.rating.toString(),
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                Text(
                  'Rating',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.grey,
                  ),
                ),
              ],
            ),
          ),

          Container(
            height: 80,
            width: 1,
            color: AppColors.lightGrey,
          ),

          // Global Rank (simulated)
          Expanded(
            child: Column(
              children: [
                Icon(
                  Icons.public,
                  size: 48,
                  color: AppColors.primary,
                ),
                const SizedBox(height: 8),
                Text(
                  '#${_getGlobalRank()}',
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                Text(
                  'Global Rank',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.grey,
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
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Colors.black,
        ),
      ),
    );
  }

  Widget _buildKeyFact({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              size: 24,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.grey,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRankingCard(String category, String rank) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.05),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: AppColors.primary.withOpacity(0.2),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            category,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: Colors.black,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              rank,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWhyVisitPoint(String emoji, String title, String description) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            emoji,
            style: const TextStyle(fontSize: 32),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.black,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.grey,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Helper methods for city data
  String _getCityPopulation() {
    // Simulated population based on properties count
    if (widget.city.properties > 2000) return '10M+ metro';
    if (widget.city.properties > 1000) return '5M+ metro';
    return '2M+ metro';
  }

  String _getCityLanguage() {
    final Map<String, String> countryLanguages = {
      'France': 'French',
      'USA': 'English',
      'Japan': 'Japanese',
      'UAE': 'Arabic',
      'UK': 'English',
      'Maldives': 'Dhivehi',
      'Indonesia': 'Indonesian',
      'Greece': 'Greek',
      'Thailand': 'Thai',
      'Switzerland': 'German, French',
      'New Zealand': 'English',
      'Austria': 'German',
    };
    return countryLanguages[widget.city.country] ?? 'Local Language';
  }

  String _getCityTimezone() {
    final Map<String, String> countryTimezones = {
      'France': 'CET (UTC+1)',
      'USA': 'EST/PST',
      'Japan': 'JST (UTC+9)',
      'UAE': 'GST (UTC+4)',
      'UK': 'GMT (UTC+0)',
    };
    return countryTimezones[widget.city.country] ?? 'Local Time';
  }

  String _getCityClimate() {
    if (widget.city.name.contains('Dubai')) return 'Desert - Hot';
    if (widget.city.name.contains('Maldives')) return 'Tropical';
    if (widget.city.name.contains('Swiss')) return 'Alpine';
    if (widget.city.name.contains('Paris') || widget.city.name.contains('London')) {
      return 'Temperate';
    }
    return 'Varied';
  }

  int _getGlobalRank() {
    // Simulated rank based on rating
    if (widget.city.rating >= 4.9) return (widget.city.rating * 10).round();
    return (widget.city.rating * 20).round();
  }

  String _getRanking(String category) {
    // Simulated rankings
    final rankings = {
      'sights': widget.city.properties > 2000 ? '3' : '12',
      'restaurants': widget.city.rating >= 4.9 ? '5' : '18',
      'nightlife': widget.city.properties > 1500 ? '8' : '25',
      'culture': widget.city.properties > 2000 ? '7' : '15',
    };
    return rankings[category] ?? '20';
  }

  String _getCityDescription() {
    return '${widget.city.name} stands as one of the world\'s most captivating destinations, '
        'offering an unparalleled blend of rich history, vibrant culture, and modern sophistication. '
        'With its iconic landmarks, world-class museums, and diverse culinary scene, the city attracts '
        'millions of visitors annually. From historic neighborhoods to contemporary districts, '
        '${widget.city.name} seamlessly weaves together tradition and innovation, creating an urban '
        'tapestry that enchants travelers from around the globe. The city\'s commitment to sustainability, '
        'excellent public transportation, and welcoming atmosphere make it an ideal destination for both '
        'short visits and extended stays.';
  }

  String _getBestTimeToVisit() {
    if (widget.city.name.contains('Dubai')) return 'November - March';
    if (widget.city.name.contains('Maldives')) return 'November - April';
    if (widget.city.name.contains('Swiss') || widget.city.name.contains('Aspen')) {
      return 'December - March (Winter)';
    }
    return 'April - October';
  }
}