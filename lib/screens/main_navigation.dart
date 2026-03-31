import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../utils/colors.dart';
import 'home_screen.dart';
import 'settings_screen.dart';
import 'orders_screen.dart';
import 'profile_screen.dart';

class MainNavigation extends StatefulWidget {
  final int initialIndex;

  const MainNavigation({
    Key? key,
    this.initialIndex = 0,
  }) : super(key: key);

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation>
    with SingleTickerProviderStateMixin {
  late int _currentIndex;
  late AnimationController _animationController;
  late Animation<Offset> _offsetAnimation;

  final ScrollController _homeScrollController = ScrollController();
  final ScrollController _settingsScrollController = ScrollController();
  final ScrollController _ordersScrollController = ScrollController();
  final ScrollController _profileScrollController = ScrollController();

  bool _isNavVisible = true;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _offsetAnimation = Tween<Offset>(
      begin: Offset.zero,
      end: const Offset(0, 2),
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    ));

    _setupScrollListeners();
  }

  void _setupScrollListeners() {
    _homeScrollController.addListener(() => _handleScroll(_homeScrollController));
    _settingsScrollController.addListener(() => _handleScroll(_settingsScrollController));
    _ordersScrollController.addListener(() => _handleScroll(_ordersScrollController));
    _profileScrollController.addListener(() => _handleScroll(_profileScrollController));
  }

  void _handleScroll(ScrollController controller) {
    if (controller.position.userScrollDirection == ScrollDirection.reverse) {
      if (_isNavVisible) {
        setState(() {
          _isNavVisible = false;
        });
        _animationController.forward();
      }
    } else if (controller.position.userScrollDirection == ScrollDirection.forward) {
      if (!_isNavVisible) {
        setState(() {
          _isNavVisible = true;
        });
        _animationController.reverse();
      }
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    _homeScrollController.dispose();
    _settingsScrollController.dispose();
    _ordersScrollController.dispose();
    _profileScrollController.dispose();
    super.dispose();
  }

  List<Widget> get _screens => [
    HomeScreen(scrollController: _homeScrollController),
    SettingsScreen(scrollController: _settingsScrollController),
    OrdersScreen(scrollController: _ordersScrollController),
    ProfileScreen(scrollController: _profileScrollController),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          _screens[_currentIndex],
          Align(
            alignment: Alignment.bottomCenter,
            child: SlideTransition(
              position: _offsetAnimation,
              child: _glassBottomNav(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _glassBottomNav() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.transparent,
            Colors.white.withOpacity(0.3),
            Colors.white.withOpacity(0.5),
            Colors.white.withOpacity(0.8),
            Colors.white,
          ],
          stops: const [0.0, 0.095, 0.172, 0.236, 1.0],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.only(left: 12, right: 12, bottom: 8, top: 32),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(14),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _navItem('assets/icons/home.svg', 'Home', 0),
              _navItem('assets/icons/settings.svg', 'Settings', 1),
              _navItem('assets/icons/orders.svg', 'Orders', 2),
              _navItem('assets/icons/person.svg', 'Profile', 3),
            ],
          ),
        ),
      ),
    );
  }

  Widget _navItem(String iconPath, String label, int index) {
    final bool isSelected = _currentIndex == index;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _currentIndex = index;
            if (!_isNavVisible && index != 1) {
              _isNavVisible = true;
              _animationController.reverse();
            }
          });
        },
        child: AnimatedScale(
          scale: isSelected ? 1.0 : 0.95,
          duration: const Duration(milliseconds: 200),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                transform: Matrix4.translationValues(0, isSelected ? -2 : 0, 0),
                child: SvgPicture.asset(
                  iconPath,
                  width: 28,
                  height: 28,
                  colorFilter: ColorFilter.mode(
                    isSelected ? const Color(0xFF13AD5C) : const Color(0xFF4A4E53),
                    BlendMode.srcIn,
                  ),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                  color: isSelected ? const Color(0xFF13AD5C) : const Color(0xFF4A4E53),
                  letterSpacing: 0.2,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
