import 'package:flutter/material.dart';
import '../utils/colors.dart';
import 'account_settings_screen.dart';
import 'about_screen.dart';
import 'send_feedback_screen.dart';

/// Settings Screen - Main settings page accessible from bottom navigation
/// NOW WITH SCROLL CONTROLLER SUPPORT FOR AUTO-HIDE NAVIGATION
class SettingsScreen extends StatefulWidget {
  final ScrollController? scrollController; // ← ADDED

  const SettingsScreen({
    Key? key,
    this.scrollController, // ← ADDED
  }) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late ScrollController _scrollController; // ← ADDED

  @override
  void initState() {
    super.initState();
    _scrollController = widget.scrollController ?? ScrollController(); // ← ADDED
  }

  @override
  void dispose() {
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
          'Settings',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
      ),
      body: ListView(
        controller: _scrollController, // ← ADDED THIS LINE
        children: [
          const SizedBox(height: 8),

          // Account Settings Section
          _buildSectionHeader('Account'),
          _buildMenuItem(
            context,
            icon: Icons.person_outline,
            title: 'Personal Information',
            subtitle: 'Update your details',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AccountSettingsScreen(),
                ),
              );
            },
          ),
          _buildMenuItem(
            context,
            icon: Icons.lock_outline,
            title: 'Login & Security',
            subtitle: 'Password, authentication',
            onTap: () {
              // Navigate to login & security
            },
          ),
          _buildMenuItem(
            context,
            icon: Icons.payment_outlined,
            title: 'Payments & Payouts',
            subtitle: 'Manage payment methods',
            onTap: () {
              // Navigate to payments
            },
          ),

          const SizedBox(height: 24),
          Divider(height: 1, thickness: 8, color: Colors.grey[100]),
          const SizedBox(height: 8),

          // Preferences Section
          _buildSectionHeader('Preferences'),
          _buildMenuItem(
            context,
            icon: Icons.notifications_outlined,
            title: 'Notifications',
            subtitle: 'Manage notification settings',
            onTap: () {
              // Navigate to notifications
            },
          ),
          _buildMenuItem(
            context,
            icon: Icons.language_outlined,
            title: 'Language & Region',
            subtitle: 'English (UK)',
            onTap: () {
              // Navigate to language settings
            },
          ),
          _buildMenuItem(
            context,
            icon: Icons.dark_mode_outlined,
            title: 'Appearance',
            subtitle: 'Light mode',
            onTap: () {
              // Navigate to appearance settings
            },
          ),

          const SizedBox(height: 24),
          Divider(height: 1, thickness: 8, color: Colors.grey[100]),
          const SizedBox(height: 8),

          // Support Section
          _buildSectionHeader('Support'),
          _buildMenuItem(
            context,
            icon: Icons.help_outline,
            title: 'Help Center',
            subtitle: 'Get help with using MyService',
            onTap: () {
              // Navigate to help center
            },
          ),
          _buildMenuItem(
            context,
            icon: Icons.feedback_outlined,
            title: 'Send Feedback',
            subtitle: 'Share your thoughts',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const SendFeedbackScreen(),
                ),
              );
            },
          ),
          _buildMenuItem(
            context,
            icon: Icons.bug_report_outlined,
            title: 'Report a Problem',
            subtitle: 'Let us know about issues',
            onTap: () {
              // Navigate to report problem
            },
          ),

          const SizedBox(height: 24),
          Divider(height: 1, thickness: 8, color: Colors.grey[100]),
          const SizedBox(height: 8),

          // Legal Section
          _buildSectionHeader('Legal'),
          _buildMenuItem(
            context,
            icon: Icons.description_outlined,
            title: 'Terms of Service',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AboutScreen(),
                ),
              );
            },
          ),
          _buildMenuItem(
            context,
            icon: Icons.privacy_tip_outlined,
            title: 'Privacy Policy',
            onTap: () {
              // Navigate to privacy policy
            },
          ),
          _buildMenuItem(
            context,
            icon: Icons.shield_outlined,
            title: 'Data & Security',
            onTap: () {
              // Navigate to data security
            },
          ),

          const SizedBox(height: 24),
          Divider(height: 1, thickness: 8, color: Colors.grey[100]),
          const SizedBox(height: 8),

          // About Section
          _buildSectionHeader('About'),
          _buildMenuItem(
            context,
            icon: Icons.info_outline,
            title: 'About MyService',
            subtitle: 'Version 25.51.2',
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AboutScreen(),
                ),
              );
            },
          ),

          const SizedBox(height: 32),

          // Logout Button
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: OutlinedButton(
              onPressed: () {
                _showLogoutDialog(context);
              },
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: Colors.red.shade400),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: Text(
                'Log Out',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.red.shade400,
                ),
              ),
            ),
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 12),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: AppColors.grey,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildMenuItem(
      BuildContext context, {
        required IconData icon,
        required String title,
        String? subtitle,
        required VoidCallback onTap,
      }) {
    return InkWell(
      onTap: onTap,
      highlightColor: AppColors.primary.withOpacity(0.05),
      splashColor: AppColors.primary.withOpacity(0.1),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: AppColors.primary,
                size: 24,
              ),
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
                      fontWeight: FontWeight.w500,
                      color: Colors.black,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.grey,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: AppColors.grey,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Log Out'),
        content: const Text('Are you sure you want to log out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Cancel',
              style: TextStyle(color: AppColors.grey),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context); // Close dialog
              // Add logout logic here
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Logged out successfully'),
                  duration: Duration(seconds: 2),
                ),
              );
            },
            child: Text(
              'Log Out',
              style: TextStyle(
                color: Colors.red.shade400,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}