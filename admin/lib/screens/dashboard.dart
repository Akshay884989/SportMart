import 'package:admin/screens/brand.dart';
import 'package:admin/screens/category.dart';
import 'package:admin/screens/district.dart';
import 'package:admin/screens/place.dart';
import 'package:admin/screens/selleracc&rej.dart';
import 'package:admin/screens/sellercomplaint.dart';
import 'package:admin/screens/sellerverification.dart';
import 'package:admin/screens/subcategory.dart';
import 'package:admin/screens/login.dart'; // Added for login page navigation
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart'; // Added for Supabase auth

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  int selectedIndex = 0;

  // Menu items for sidebar
  final List<Map<String, dynamic>> menuItems = [
    {
      'name': 'Accepted & Rejected Sellers',
      'icon': Icons.check_circle_outline,
      'page': const Selleraccrej(),
    },
    {
      'name': 'Seller Verification',
      'icon': Icons.verified_user,
      'page': const Sellerverification(),
    },
    {
      'name': 'District',
      'icon': Icons.location_city,
      'page': const District(),
    },
    {
      'name': 'Category',
      'icon': Icons.catching_pokemon,
      'page': const Category(),
    },
    {
      'name': 'Subcategory',
      'icon': Icons.subdirectory_arrow_right_outlined,
      'page': const Subcategory(),
    },
    {
      'name': 'Brand',
      'icon': Icons.branding_watermark_rounded,
      'page': const Brand(),
    },
    {
      'name': 'Place',
      'icon': Icons.place,
      'page': const Place(),
    },
    {
      'name': 'Seller Complaints',
      'icon': Icons.report_problem,
      'page': const SellerComplaints(),
    },
  ];

  // Logout function
  void _logout() async {
    try {
      await Supabase.instance.client.auth.signOut();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const Login()),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Logout failed: ${e.toString()}"),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Define theme-based colors for consistency
    const primaryColor = Color(0xFF007BFF); // Professional blue
    const backgroundColor = Color(0xFFF5F7FA); // Light neutral background
    const sidebarColor = Color(0xFF1A1F37); // Dark sidebar
    const cardColor = Colors.white; // White for content cards

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        backgroundColor: primaryColor,
        elevation: 0,
        title: const Text(
          "Admin Dashboard",
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: CircleAvatar(
              radius: 20,
              backgroundColor: Colors.white.withOpacity(0.2),
              child: const Icon(Icons.person, color: Colors.white, size: 24),
            ),
          ),
        ],
      ),
      body: Row(
        children: [
          // Sidebar
          Container(
            width: 260,
            decoration: BoxDecoration(
              color: sidebarColor,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(2, 0),
                ),
              ],
            ),
            child: Column(
              children: [
                // Logo Section
                const Padding(
                  padding: EdgeInsets.all(24.0),
                  child: Text(
                    'Admin Panel',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                const Divider(color: Colors.white10, height: 1),
                // Menu Items
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    itemCount: menuItems.length,
                    itemBuilder: (context, index) {
                      final isSelected = selectedIndex == index;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeInOut,
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? primaryColor.withOpacity(0.1)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                          border: isSelected
                              ? Border(
                                  left: BorderSide(
                                    color: primaryColor,
                                    width: 4,
                                  ),
                                )
                              : null,
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 4,
                          ),
                          leading: Icon(
                            menuItems[index]['icon'],
                            color: isSelected ? primaryColor : Colors.white70,
                            size: 26,
                          ),
                          title: Text(
                            menuItems[index]['name'],
                            style: TextStyle(
                              color: isSelected ? Colors.white : Colors.white70,
                              fontSize: 16,
                              fontWeight: isSelected
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                            ),
                          ),
                          onTap: () {
                            setState(() {
                              selectedIndex = index;
                            });
                          },
                          hoverColor: primaryColor.withOpacity(0.05),
                        ),
                      );
                    },
                  ),
                ),
                // Logout Button
                Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 4,
                    ),
                    leading: const Icon(
                      Icons.logout,
                      color: Colors.white70,
                      size: 26,
                    ),
                    title: const Text(
                      'Logout',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    onTap: _logout,
                    hoverColor: primaryColor.withOpacity(0.05),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Main Content
          Expanded(
            child: Container(
              margin: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 20,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 400),
                  transitionBuilder: (child, animation) {
                    return FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0.1, 0),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    );
                  },
                  child: Container(
                    key: ValueKey<int>(selectedIndex),
                    padding: const EdgeInsets.all(24),
                    child: menuItems[selectedIndex]['page'],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}