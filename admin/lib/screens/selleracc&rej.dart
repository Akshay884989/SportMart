import 'package:admin/main.dart';
import 'package:flutter/material.dart';

class Selleraccrej extends StatefulWidget {
  const Selleraccrej({super.key});

  @override
  State<Selleraccrej> createState() => _SelleraccrejState();
}

class _SelleraccrejState extends State<Selleraccrej> with SingleTickerProviderStateMixin {
  List<Map<String, dynamic>> acceptedSellers = [];
  List<Map<String, dynamic>> rejectedSellers = [];
  bool isLoading = true;
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    fetchVerifiedShop();
  }

  Future<void> fetchVerifiedShop() async {
    try {
      setState(() {
        isLoading = true;
      });
      final response = await supabase.from("tbl_seller").select();
      setState(() {
        acceptedSellers = List<Map<String, dynamic>>.from(
            response.where((seller) => seller['seller_status'] == 1));
        rejectedSellers = List<Map<String, dynamic>>.from(
            response.where((seller) => seller['seller_status'] == 2));
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to load sellers: $e"),
          backgroundColor: const Color(0xFFDC3545),
        ),
      );
    }
  }

  Future<void> rejectVerifiedShop(String uid) async {
    try {
      await supabase.from('tbl_seller').update({'seller_status': 2}).eq('id', uid);
      fetchVerifiedShop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Seller rejected successfully"),
          backgroundColor: Color(0xFFDC3545),
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to reject seller: $e"),
          backgroundColor: const Color(0xFFDC3545),
        ),
      );
    }
  }

  Future<void> acceptVerifiedShop(String uid) async {
    try {
      await supabase.from('tbl_seller').update({'seller_status': 1}).eq('id', uid);
      fetchVerifiedShop();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Seller accepted successfully"),
          backgroundColor: Color(0xFF28A745),
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to accept seller: $e"),
          backgroundColor: const Color(0xFFDC3545),
        ),
      );
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF007BFF);
    const cardColor = Colors.white;
    const textColor = Color(0xFF2D3748);
    const secondaryTextColor = Color(0xFF6B7280);

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        // Header Section
        Container(
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                spreadRadius: 2,
              ),
            ],
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Sellers",
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 16),
              TabBar(
                controller: _tabController,
                labelColor: primaryColor,
                unselectedLabelColor: secondaryTextColor,
                indicatorColor: primaryColor,
                indicatorWeight: 3,
                labelStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
                tabs: const [
                  Tab(text: "Accepted"),
                  Tab(text: "Rejected"),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        // Seller List Section
        Container(
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                spreadRadius: 2,
              ),
            ],
          ),
          child: isLoading
              ? const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: primaryColor,
                    ),
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                      child: Text(
                        _tabController.index == 0 ? "Accepted Sellers" : "Rejected Sellers",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: textColor,
                        ),
                      ),
                    ),
                    SizedBox(
                      height: 400, // Fixed height to prevent overflow
                      child: TabBarView(
                        controller: _tabController,
                        children: [
                          // Accepted Sellers Tab
                          buildSellerList(
                            sellers: acceptedSellers,
                            status: "Accepted",
                            onAction: (seller) => showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text("Reject Seller"),
                                content: Text(
                                  "Are you sure you want to reject ${seller['seller_name']}?",
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: Text(
                                      "Cancel",
                                      style: TextStyle(color: secondaryTextColor),
                                    ),
                                  ),
                                  ElevatedButton(
                                    onPressed: () {
                                      rejectVerifiedShop(seller['id'].toString());
                                      Navigator.pop(context);
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFFDC3545),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      elevation: 0,
                                    ),
                                    child: const Text(
                                      "Reject",
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          // Rejected Sellers Tab
                          buildSellerList(
                            sellers: rejectedSellers,
                            status: "Rejected",
                            onAction: (seller) => showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text("Accept Seller"),
                                content: Text(
                                  "Are you sure you want to accept ${seller['seller_name']}?",
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: Text(
                                      "Cancel",
                                      style: TextStyle(color: secondaryTextColor),
                                    ),
                                  ),
                                  ElevatedButton(
                                    onPressed: () {
                                      acceptVerifiedShop(seller['id'].toString());
                                      Navigator.pop(context);
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF28A745),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      elevation: 0,
                                    ),
                                    child: const Text(
                                      "Accept",
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  ),
                                ],
                              ),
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

  Widget buildSellerList({
    required List<Map<String, dynamic>> sellers,
    required String status,
    required Function(Map<String, dynamic>) onAction,
  }) {
    const textColor = Color(0xFF2D3748);
    const secondaryTextColor = Color(0xFF6B7280);

    return sellers.isEmpty
        ? const Padding(
            padding: EdgeInsets.all(24),
            child: Center(
              child: Text(
                "No sellers found",
                style: TextStyle(
                  fontSize: 16,
                  color: secondaryTextColor,
                ),
              ),
            ),
          )
        : ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            separatorBuilder: (context, index) => Divider(
              height: 1,
              color: Colors.grey[200],
            ),
            itemCount: sellers.length,
            itemBuilder: (context, index) {
              final seller = sellers[index];
              return ListTile(
                contentPadding: const EdgeInsets.symmetric(vertical: 8),
                leading: CircleAvatar(
                  radius: 24,
                  backgroundColor: Colors.grey[200],
                  backgroundImage: seller['seller_photo'] != null
                      ? NetworkImage(seller['seller_photo'])
                      : null,
                  child: seller['seller_photo'] == null
                      ? const Icon(
                          Icons.person,
                          color: Colors.grey,
                          size: 24,
                        )
                      : null,
                ),
                title: Text(
                  seller['seller_name'] ?? 'Unknown',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: textColor,
                  ),
                ),
                subtitle: Text(
                  seller['seller_email'] ?? 'No email',
                  style: const TextStyle(
                    fontSize: 14,
                    color: secondaryTextColor,
                  ),
                ),
                trailing: Text(
                  status,
                  style: TextStyle(
                    fontSize: 14,
                    color: status == "Accepted" ? const Color(0xFF28A745) : const Color(0xFFDC3545),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                onTap: () {
                  // Optional: Add tap to view seller details if needed
                },
                onLongPress: () => onAction(seller),
              );
            },
          );
  }
}