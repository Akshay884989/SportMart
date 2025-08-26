import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:seller/screen/addproduct.dart';
import 'package:seller/screen/complaint.dart';
import 'package:seller/screen/order.dart';
import 'package:seller/screen/profile.dart';
import 'package:seller/screen/startup.dart';

class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  int selectedIndex = 0;
  String sellerId = '';
  Map<String, dynamic> dashboardData = {
    'totalOrders': 0,
    'totalRevenue': 0.0,
    'pendingComplaints': 0,
    'activeProducts': 0,
    'recentOrders': [],
    'recentOrdersCount': 0,
    'salesTrend': <FlSpot>[],
  };

  final List<Map<String, dynamic>> menuItems = [
    {
      'name': 'Dashboard',
      'icon': Icons.dashboard,
    },
    {'name': 'Add Product', 'icon': Icons.add_box, 'page': const Addproduct()},
    {'name': 'Orders', 'icon': Icons.receipt_long, 'page': const Order()},
    {
      'name': 'Complaints',
      'icon': Icons.report_problem,
      'page': const Complaint(),
    },
  ];

  @override
  void initState() {
    super.initState();
    _fetchDashboardData();
  }

  Future<void> _fetchDashboardData() async {
    try {
      final supabase = Supabase.instance.client;
      sellerId = supabase.auth.currentUser?.id ?? '1029920d-701e-47e5-b2f8-6710b8013068';

      final productsResponse = await supabase
          .from('tbl_product')
          .select('id, product_price')
          .eq('seller_id', sellerId);
      final activeProducts = productsResponse.length;

      int totalOrders = 0;
      double totalRevenue = 0.0;
      List<dynamic> productIds = productsResponse.map((p) => p['id']).toList();

      if (productIds.isNotEmpty) {
        final cartResponse = await supabase
            .from('tbl_cart')
            .select('product_id, cart_quantity, booking_id')
            .inFilter('product_id', productIds);

        final bookingIds = cartResponse.map((c) => c['booking_id']).toSet().toList();
        if (bookingIds.isNotEmpty) {
          final bookingsResponse = await supabase
              .from('tbl_booking')
              .select('id, booking_status, user_id')
              .inFilter('id', bookingIds);
          totalOrders = bookingsResponse.length;

          for (var cart in cartResponse) {
            final product = productsResponse.firstWhere(
              (p) => p['id'] == cart['product_id'],
              orElse: () => <String, dynamic>{},
            );
            if (product.isNotEmpty && product['product_price'] != null) {
              final quantity = int.tryParse(cart['cart_quantity'].toString()) ?? 0;
              final price = double.tryParse(product['product_price'].toString()) ?? 0.0;
              totalRevenue += quantity * price;
            }
          }
        }
      }

      final recentOrdersResponse = await supabase
          .from('tbl_cart')
          .select('*, tbl_product(product_name, product_price), tbl_booking(id, user_id, booking_status, tbl_user(user_name))')
          .inFilter('product_id', productIds)
          .order('created_at', ascending: false)
          .limit(5);
      final recentOrders = recentOrdersResponse;
      final recentOrdersCount = recentOrders.length;

      final salesTrend = [
        FlSpot(0, 1000),
        FlSpot(1, 1500),
        FlSpot(2, 1200),
        FlSpot(3, 2000),
        FlSpot(4, 1800),
      ];

      setState(() {
        dashboardData = {
          'totalOrders': totalOrders,
          'totalRevenue': totalRevenue,
          'pendingComplaints': 0,
          'activeProducts': activeProducts,
          'recentOrders': recentOrders,
          'recentOrdersCount': recentOrdersCount,
          'salesTrend': salesTrend,
        };
      });
    } catch (e) {
      print('Error fetching data: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error fetching data: $e', style: GoogleFonts.poppins(color: Colors.white)),
          backgroundColor: Colors.redAccent[400],
        ),
      );
    }
  }

  Future<void> _logout() async {
    try {
      await Supabase.instance.client.auth.signOut();
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const Startup()),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error logging out: $e', style: GoogleFonts.poppins(color: Colors.white)),
          backgroundColor: Colors.redAccent[400],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isWideScreen = screenWidth > 800;

    return Scaffold(
      backgroundColor: Colors.grey[900],
      appBar: AppBar(
        backgroundColor: Colors.black87,
        elevation: 0,
        title: Text(
          'Seller Dashboard',
          style: GoogleFonts.poppins(
            color: Colors.redAccent[400],
            fontWeight: FontWeight.w600,
            fontSize: 24,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: Colors.redAccent[400]!.withOpacity(0.2), height: 1),
        ),
      ),
      drawer: !isWideScreen ? Drawer(child: _buildSidebar(isDrawer: true)) : null,
      body: Row(
        children: [
          if (isWideScreen)
            Container(
              width: 250,
              color: Colors.black87,
              child: _buildSidebar(),
            ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: selectedIndex == 0
                  ? DashboardContent(dashboardData: dashboardData)
                  : menuItems[selectedIndex]['page'] as Widget,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebar({bool isDrawer = false}) {
    return Container(
      color: Colors.black87,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 24,
                  backgroundColor: Colors.redAccent[400],
                  child: Text(
                    'S',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Seller Portal',
                  style: GoogleFonts.poppins(
                    color: Colors.redAccent[400],
                    fontWeight: FontWeight.w600,
                    fontSize: 20,
                  ),
                ),
              ],
            ),
          ),
          Divider(color: Colors.grey[800], height: 1),
          Expanded(
            child: ListView.builder(
              itemCount: menuItems.length,
              itemBuilder: (context, index) => _buildMenuItem(index, isDrawer: isDrawer),
            ),
          ),
          Divider(color: Colors.grey[800], height: 1),
          _buildProfileTile(isDrawer: isDrawer),
          _buildLogoutTile(isDrawer: isDrawer),
        ],
      ),
    );
  }

  Widget _buildMenuItem(int index, {bool isDrawer = false}) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      decoration: BoxDecoration(
        color: selectedIndex == index ? Colors.redAccent[400]!.withOpacity(0.15) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        selected: selectedIndex == index,
        selectedTileColor: Colors.redAccent[400]!.withOpacity(0.1),
        leading: Icon(
          menuItems[index]['icon'],
          color: selectedIndex == index ? Colors.redAccent[400] : Colors.white70,
          size: 28,
        ),
        title: Text(
          menuItems[index]['name'],
          style: GoogleFonts.poppins(
            color: selectedIndex == index ? Colors.redAccent[400] : Colors.white70,
            fontWeight: selectedIndex == index ? FontWeight.w600 : FontWeight.w500,
            fontSize: 16,
          ),
        ),
        onTap: () {
          setState(() => selectedIndex = index);
          if (isDrawer) Navigator.pop(context);
        },
        hoverColor: Colors.redAccent[400]!.withOpacity(0.1),
      ),
    );
  }

  Widget _buildProfileTile({bool isDrawer = false}) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: ListTile(
        leading: Icon(Icons.person, color: Colors.redAccent[400], size: 28),
        title: Text(
          'Profile',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        onTap: () {
          if (isDrawer) Navigator.pop(context);
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const Profile()),
          );
        },
        hoverColor: Colors.redAccent[400]!.withOpacity(0.1),
      ),
    );
  }

  Widget _buildLogoutTile({bool isDrawer = false}) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: ListTile(
        leading: Icon(Icons.logout, color: Colors.redAccent[400], size: 28),
        title: Text(
          'Logout',
          style: GoogleFonts.poppins(
            color: Colors.redAccent[400],
            fontWeight: FontWeight.w600,
            fontSize: 16,
          ),
        ),
        onTap: () {
          if (isDrawer) Navigator.pop(context);
          _logout();
        },
        hoverColor: Colors.redAccent[400]!.withOpacity(0.1),
      ),
    );
  }
}

class DashboardContent extends StatefulWidget {
  final Map<String, dynamic> dashboardData;

  const DashboardContent({super.key, required this.dashboardData});

  @override
  State<DashboardContent> createState() => _DashboardContentState();
}

class _DashboardContentState extends State<DashboardContent> {
  @override
  void initState() {
    super.initState();
    final homepageState = context.findAncestorStateOfType<_HomepageState>();
    homepageState?._fetchDashboardData();
  }

  @override
  Widget build(BuildContext context) {
    final dashboardData = widget.dashboardData;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Overview',
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 24),
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: MediaQuery.of(context).size.width > 1200 ? 3 : 2,
            crossAxisSpacing: 20,
            mainAxisSpacing: 20,
            childAspectRatio: 1.6,
            children: [
              _buildMetricCard(
                title: 'Total Orders',
                value: dashboardData['totalOrders']?.toString() ?? '0',
                icon: Icons.receipt_long,
                color: Colors.redAccent[400]!,
              ),
              _buildMetricCard(
                title: 'Total Revenue',
                value: '\$${dashboardData['totalRevenue']?.toStringAsFixed(2) ?? '0.00'}',
                icon: Icons.attach_money,
                color: Colors.green,
              ),
              _buildMetricCard(
                title: 'Active Products',
                value: dashboardData['activeProducts']?.toString() ?? '0',
                icon: Icons.inventory,
                color: Colors.blue,
              ),
              
            ],
          ),
          const SizedBox(height: 32),
         
          const SizedBox(height: 32),
          Text(
            'Recent Orders (${dashboardData['recentOrdersCount'] ?? 0})',
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: ConstrainedBox(
              constraints: BoxConstraints(minWidth: 1200), // Adjust minWidth as needed
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.grey[850],
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: DataTable(
                  headingRowColor: MaterialStateProperty.all(Colors.redAccent[400]!.withOpacity(0.2)),
                  dataRowColor: MaterialStateProperty.resolveWith((states) {
                    if (states.contains(MaterialState.selected)) {
                      return Colors.redAccent[400]!.withOpacity(0.1);
                    }
                    return Colors.grey[850];
                  }),
                  columns: [
                    DataColumn(
                      label: Text(
                        'Order ID',
                        style: GoogleFonts.poppins(
                          color: Colors.redAccent[400],
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'Product',
                        style: GoogleFonts.poppins(
                          color: Colors.redAccent[400],
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'Customer',
                        style: GoogleFonts.poppins(
                          color: Colors.redAccent[400],
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'Quantity',
                        style: GoogleFonts.poppins(
                          color: Colors.redAccent[400],
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'Amount',
                        style: GoogleFonts.poppins(
                          color: Colors.redAccent[400],
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    DataColumn(
                      label: Text(
                        'Date',
                        style: GoogleFonts.poppins(
                          color: Colors.redAccent[400],
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                  rows: (dashboardData['recentOrders'] as List<dynamic>?)?.map((order) {
                    final amount = ((order['cart_quantity'] as int?) ?? 0) *
                        (double.tryParse((order['tbl_product'] as Map<String, dynamic>?)?['product_price']?.toString() ?? '0') ?? 0.0);
                    return DataRow(
                      cells: [
                        DataCell(
                          Text(
                            order['booking_id']?.toString() ?? 'N/A',
                            style: GoogleFonts.poppins(color: Colors.white70, fontSize: 14),
                          ),
                        ),
                        DataCell(
                          Text(
                            order['tbl_product']?['product_name']?.toString() ?? 'N/A',
                            style: GoogleFonts.poppins(color: Colors.white70, fontSize: 14),
                          ),
                        ),
                        DataCell(
                          Text(
                            (order['tbl_booking'] as Map<String, dynamic>?)?['tbl_user']?['user_name']?.toString() ?? 'N/A',
                            style: GoogleFonts.poppins(color: Colors.white70, fontSize: 14),
                          ),
                        ),
                        DataCell(
                          Text(
                            order['cart_quantity']?.toString() ?? '0',
                            style: GoogleFonts.poppins(color: Colors.white70, fontSize: 14),
                          ),
                        ),
                        DataCell(
                          Text(
                            '\$${amount.toStringAsFixed(2)}',
                            style: GoogleFonts.poppins(color: Colors.white70, fontSize: 14),
                          ),
                        ),
                        DataCell(
                          Text(
                            order['created_at']?.toString().substring(0, 10) ?? 'N/A',
                            style: GoogleFonts.poppins(color: Colors.white70, fontSize: 14),
                          ),
                        ),
                      ],
                    );
                  }).toList() ?? [],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[850],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.2), width: 1),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.2),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 36),
          const SizedBox(height: 12),
          Text(
            value,
            style: GoogleFonts.poppins(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: GoogleFonts.poppins(
              color: Colors.white70,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}