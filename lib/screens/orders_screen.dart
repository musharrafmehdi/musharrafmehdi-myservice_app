import 'package:flutter/material.dart';
import '../utils/colors.dart';

/// Orders Screen - Shows current and past bookings/orders
/// NOW WITH SCROLL CONTROLLER SUPPORT FOR AUTO-HIDE NAVIGATION
class OrdersScreen extends StatefulWidget {
  final ScrollController? scrollController; // ← ADDED

  const OrdersScreen({
    Key? key,
    this.scrollController, // ← ADDED
  }) : super(key: key);

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late ScrollController _scrollController; // ← ADDED

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _scrollController = widget.scrollController ?? ScrollController(); // ← ADDED
  }

  @override
  void dispose() {
    _tabController.dispose();
    if (widget.scrollController == null) { // ← ADDED
      _scrollController.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Orders',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.dark,
          unselectedLabelColor: AppColors.grey,
          labelStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
          tabs: const [
            Tab(text: 'Current'),
            Tab(text: 'Past'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Current Orders Tab
          _buildCurrentOrders(),

          // Past Orders Tab
          _buildPastOrders(),
        ],
      ),
    );
  }

  /// Current Orders Tab
  Widget _buildCurrentOrders() {
    // Sample current orders - Replace with real data
    final currentOrders = _getSampleCurrentOrders();

    if (currentOrders.isEmpty) {
      return _buildEmptyState(
        icon: Icons.shopping_bag_outlined,
        title: 'No current orders',
        subtitle: 'When you book a service, it will appear here',
        buttonText: 'Explore Services',
        onPressed: () {
          // Navigate to home/explore
        },
      );
    }

    return ListView.builder(
      controller: _scrollController, // ← ADDED THIS LINE
      padding: const EdgeInsets.all(16),
      itemCount: currentOrders.length,
      itemBuilder: (context, index) {
        return _OrderCard(order: currentOrders[index]);
      },
    );
  }

  /// Past Orders Tab
  Widget _buildPastOrders() {
    // Sample past orders - Replace with real data
    final pastOrders = _getSamplePastOrders();

    if (pastOrders.isEmpty) {
      return _buildEmptyState(
        icon: Icons.history,
        title: 'No past orders',
        subtitle: 'Your completed bookings will show up here',
        buttonText: 'Start Booking',
        onPressed: () {
          // Navigate to home/explore
        },
      );
    }

    return ListView.builder(
      controller: _scrollController, // ← ADDED THIS LINE
      padding: const EdgeInsets.all(16),
      itemCount: pastOrders.length,
      itemBuilder: (context, index) {
        return _OrderCard(order: pastOrders[index], isPast: true);
      },
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
    required String buttonText,
    required VoidCallback onPressed,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 80,
              color: AppColors.grey,
            ),
            const SizedBox(height: 24),
            Text(
              title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 16,
                color: AppColors.grey,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: onPressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  buttonText,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Sample Data - Replace with real API data
  List<OrderModel> _getSampleCurrentOrders() {
    return [
      OrderModel(
        id: '1',
        title: 'Luxury Beach Villa with Ocean View',
        location: 'Malibu, California',
        imageUrl: 'https://images.unsplash.com/photo-1613490493576-7fde63acd811?w=800',
        checkIn: 'Jan 15, 2025',
        checkOut: 'Jan 20, 2025',
        guests: 4,
        totalPrice: 2250,
        status: 'Confirmed',
        bookingDate: 'Booked on Jan 1, 2025',
      ),
      OrderModel(
        id: '2',
        title: 'Modern Downtown Loft',
        location: 'New York, NY',
        imageUrl: 'https://images.unsplash.com/photo-1502672260266-1c1ef2d93688?w=800',
        checkIn: 'Feb 5, 2025',
        checkOut: 'Feb 10, 2025',
        guests: 2,
        totalPrice: 1400,
        status: 'Pending',
        bookingDate: 'Booked on Jan 5, 2025',
      ),
    ];
  }

  List<OrderModel> _getSamplePastOrders() {
    return [
      OrderModel(
        id: '3',
        title: 'Cozy Mountain Cabin',
        location: 'Aspen, Colorado',
        imageUrl: 'https://images.unsplash.com/photo-1542718610-a1d656d1884c?w=800',
        checkIn: 'Dec 10, 2024',
        checkOut: 'Dec 15, 2024',
        guests: 3,
        totalPrice: 1600,
        status: 'Completed',
        bookingDate: 'Booked on Nov 20, 2024',
      ),
    ];
  }
}

/// Order Card Widget
class _OrderCard extends StatelessWidget {
  final OrderModel order;
  final bool isPast;

  const _OrderCard({
    required this.order,
    this.isPast = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Image and Status Badge
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  topRight: Radius.circular(12),
                ),
                child: Image.network(
                  order.imageUrl,
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) {
                    return Container(
                      height: 180,
                      color: AppColors.lightGrey,
                      child: Icon(
                        Icons.image_not_supported,
                        size: 50,
                        color: AppColors.grey,
                      ),
                    );
                  },
                ),
              ),
              // Status Badge
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getStatusColor(order.status),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    order.status,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),

          // Order Details
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                Text(
                  order.title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 8),

                // Location
                Row(
                  children: [
                    Icon(Icons.location_on_outlined, size: 16, color: AppColors.grey),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        order.location,
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.grey,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Dates
                Row(
                  children: [
                    Icon(Icons.calendar_today_outlined, size: 16, color: AppColors.grey),
                    const SizedBox(width: 4),
                    Text(
                      '${order.checkIn} - ${order.checkOut}',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.grey,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Guests
                Row(
                  children: [
                    Icon(Icons.people_outline, size: 16, color: AppColors.grey),
                    const SizedBox(width: 4),
                    Text(
                      '${order.guests} ${order.guests > 1 ? 'guests' : 'guest'}',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.grey,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Total Price and Booking Date
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.grey,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '\$${order.totalPrice}',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.black,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      order.bookingDate,
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.grey,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Action Buttons
                if (!isPast)
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () {
                            // Cancel booking
                          },
                          style: OutlinedButton.styleFrom(
                            side: BorderSide(color: AppColors.lightGrey),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: const Text(
                            'Cancel',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.black,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            // View details
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: const Text(
                            'View Details',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                if (isPast)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        // Book again
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Book Again',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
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

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
        return AppColors.primary;
      case 'pending':
        return Colors. green;
      case 'completed':
        return Colors.blue;
      case 'cancelled':
        return Colors.red;
      default:
        return AppColors.grey;
    }
  }
}

/// Order Model - Data structure for orders
class OrderModel {
  final String id;
  final String title;
  final String location;
  final String imageUrl;
  final String checkIn;
  final String checkOut;
  final int guests;
  final double totalPrice;
  final String status; // Confirmed, Pending, Completed, Cancelled
  final String bookingDate;

  OrderModel({
    required this.id,
    required this.title,
    required this.location,
    required this.imageUrl,
    required this.checkIn,
    required this.checkOut,
    required this.guests,
    required this.totalPrice,
    required this.status,
    required this.bookingDate,
  });
}