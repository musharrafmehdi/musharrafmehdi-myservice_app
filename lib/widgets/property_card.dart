import 'package:flutter/material.dart';
import '../models/property_model.dart';
import '../utils/colors.dart';
import '../screens/property_detail_screen.dart';

class PropertyCard extends StatefulWidget {
  final PropertyModel property;

  const PropertyCard({super.key, required this.property});

  @override
  State<PropertyCard> createState() => _PropertyCardState();
}

class _PropertyCardState extends State<PropertyCard> with AutomaticKeepAliveClientMixin {
  late bool _isFavorite;
  int _currentImageIndex = 0;
  final PageController _pageController = PageController();

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _isFavorite = widget.property.isFavorite;
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin

    return RepaintBoundary(
      child: GestureDetector(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => PropertyDetailsScreen(property: widget.property),
            ),
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min, // FIXED: Added this line
          children: [
            // Image Carousel - Optimized
            _buildImageCarousel(),

            const SizedBox(height: 8), // FIXED: Changed from 2 to 8

            // Property Details - Optimized
            _buildPropertyDetails(),
          ],
        ),
      ),
    );
  }

  Widget _buildImageCarousel() {
    return RepaintBoundary(
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: AspectRatio(
              aspectRatio: 1.15,
              child: PageView.builder(
                controller: _pageController,
                itemCount: widget.property.images.length,
                onPageChanged: (index) {
                  if (mounted) {
                    setState(() => _currentImageIndex = index);
                  }
                },
                itemBuilder: (context, index) {
                  return _OptimizedNetworkImage(
                    imageUrl: widget.property.images[index],
                    cacheKey: '${widget.property.id}_$index',
                  );
                },
              ),
            ),
          ),

          // Favorite Button - Isolated repaint
          Positioned(
            top: 12,
            right: 12,
            child: _FavoriteButton(
              isFavorite: _isFavorite,
              onTap: () {
                if (mounted) {
                  setState(() => _isFavorite = !_isFavorite);
                }
              },
            ),
          ),

          // Image Indicators - Only rebuild when index changes
          if (widget.property.images.length > 1)
            Positioned(
              bottom: 12,
              left: 0,
              right: 0,
              child: _ImageIndicators(
                count: widget.property.images.length,
                currentIndex: _currentImageIndex,
              ),
            ),

          // Superhost Badge - Static, doesn't need rebuild
          if (widget.property.isSuperhost)
            const Positioned(
              top: 12,
              left: 12,
              child: _SuperhostBadge(),
            ),
        ],
      ),
    );
  }

  Widget _buildPropertyDetails() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // Location and Rating
              Row(
                children: [
                  Expanded(
                    child: Text(
                      widget.property.location,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(Icons.star, size: 11, color: AppColors.rating),
                  const SizedBox(width: 2),
                  Text(
                    widget.property.rating.toString(),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 2), // FIXED: Added spacing

              // Distance
              Text(
                widget.property.distance,
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.grey,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),

              const SizedBox(height: 2), // FIXED: Added spacing

              // Dates
              Text(
                widget.property.dates,
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.grey,
                ),
                maxLines: 1, // FIXED: Added maxLines
                overflow: TextOverflow.ellipsis, // FIXED: Added overflow
              ),

              const SizedBox(height: 2), // FIXED: Added spacing

              // Price
              RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: '\$${widget.property.price}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                      ),
                    ),
                    TextSpan(
                      text: ' night',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// Separate widget for favorite button to isolate repaints
class _FavoriteButton extends StatelessWidget {
  final bool isFavorite;
  final VoidCallback onTap;

  const _FavoriteButton({
    required this.isFavorite,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.9),
            shape: BoxShape.circle,
          ),
          child: Icon(
            isFavorite ? Icons.favorite : Icons.favorite_border,
            color: isFavorite ? AppColors.primary : Colors.black,
            size: 20,
          ),
        ),
      ),
    );
  }
}

// Separate widget for image indicators
class _ImageIndicators extends StatelessWidget {
  final int count;
  final int currentIndex;

  const _ImageIndicators({
    required this.count,
    required this.currentIndex,
  });

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(
          count,
              (index) => Container(
            margin: const EdgeInsets.symmetric(horizontal: 3),
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: currentIndex == index
                  ? Colors.white
                  : Colors.white.withOpacity(0.5),
            ),
          ),
        ),
      ),
    );
  }
}

// Static superhost badge
class _SuperhostBadge extends StatelessWidget {
  const _SuperhostBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6),
      ),
      child: const Text(
        'Superhost',
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

// Optimized network image with caching and error handling
class _OptimizedNetworkImage extends StatelessWidget {
  final String imageUrl;
  final String cacheKey;

  const _OptimizedNetworkImage({
    required this.imageUrl,
    required this.cacheKey,
  });

  @override
  Widget build(BuildContext context) {
    return Image.network(
      imageUrl,
      fit: BoxFit.cover,
      cacheWidth: 600, // Limit image resolution for better performance
      cacheHeight: 520,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          color: AppColors.lightGrey,
          child: Icon(
            Icons.image_not_supported,
            size: 50,
            color: AppColors.grey,
          ),
        );
      },
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Container(
          color: AppColors.lightGrey,
          child: Center(
            child: CircularProgressIndicator(
              value: loadingProgress.expectedTotalBytes != null
                  ? loadingProgress.cumulativeBytesLoaded /
                  loadingProgress.expectedTotalBytes!
                  : null,
              color: AppColors.primary,
              strokeWidth: 2,
            ),
          ),
        );
      },
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        if (wasSynchronouslyLoaded) return child;
        return AnimatedOpacity(
          opacity: frame == null ? 0 : 1,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
          child: child,
        );
      },
    );
  }
}