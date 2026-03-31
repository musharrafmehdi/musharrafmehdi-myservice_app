import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text(
          'About',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w500,
            color: Colors.black,
          ),
        ),
      ),
      body: ListView(
        children: [
          const SizedBox(height: 8),

          // Terms of Service
          _buildMenuItem(
            context,
            title: 'Terms of Service',
            onTap: () {
              // Handle navigation to Terms of Service
            },
          ),
          Divider(height: 1, thickness: 1, color: Colors.grey[300]),

          // Anti-Discrimination Policy
          _buildMenuItem(
            context,
            title: 'Anti-Discrimination Policy',
            onTap: () {
              // Handle navigation to Anti-Discrimination Policy
            },
          ),
          Divider(height: 1, thickness: 1, color: Colors.grey[300]),

          // Payments Terms of Service
          _buildMenuItem(
            context,
            title: 'Payments Terms of Service',
            onTap: () {
              // Handle navigation to Payments Terms of Service
            },
          ),
          Divider(height: 1, thickness: 1, color: Colors.grey[300]),

          // Privacy Policy
          _buildMenuItem(
            context,
            title: 'Privacy Policy',
            onTap: () {
              // Handle navigation to Privacy Policy
            },
          ),
          Divider(height: 1, thickness: 1, color: Colors.grey[300]),

          // Version
          _buildVersionItem(),
          Divider(height: 1, thickness: 1, color: Colors.grey[300]),
        ],
      ),
    );
  }

  Widget _buildMenuItem(BuildContext context, {
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      highlightColor: const Color(0x2222c55e), // Green with 13% opacity
      splashColor: const Color(0x3322c55e), // Green with 20% opacity
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                color: Colors.black87,
              ),
            ),
            const Icon(
              Icons.chevron_right,
              color: Colors.grey,
              size: 24,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVersionItem() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'Version',
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[700],
            ),
          ),
          const Text(
            '25.51.2 / 28017627',
            style: TextStyle(
              fontSize: 16,
              color: Color(0xFF00BCD4), // Cyan color
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}