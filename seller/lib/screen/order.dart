import 'package:flutter/material.dart';
import 'package:seller/main.dart';
import 'package:seller/screen/orderdetails.dart';

class Order extends StatefulWidget {
  const Order({super.key});

  @override
  State<Order> createState() => _OrderState();
}

class _OrderState extends State<Order> {
  List<Map<String, dynamic>> orders = [];
  String? selectedStatus = 'All';
  bool isRefreshing = false; // Track refresh state

  // Dropdown options for filtering
  final List<String> statusOptions = [
    'All',
    'New Orders',
    'Packed',
    'Shipped',
    'Delivered',
    'Cancelled'
  ];

  Future<void> fetchOrders() async {
    setState(() {
      isRefreshing = true; // Show loading state
    });

    try {
      // Fetch bookings with user details
      final bookingResponse = await supabase
          .from('tbl_booking')
          .select('*, tbl_user(user_name)')
          .eq('booking_status', 1);

      List<Map<String, dynamic>> fetchedOrders = [];

      // For each booking, fetch associated cart items to determine status
      for (var booking in bookingResponse) {
        final cartResponse = await supabase
            .from('tbl_cart')
            .select('cart_status')
            .eq('booking_id', booking['id']);

        // If any cart item is cancelled, set status to Cancelled
        bool anyCancelled = cartResponse.any((cartItem) =>
            int.tryParse(cartItem['cart_status'].toString()) == -1);

        int highestStatus = 1; // Default to New Orders
        for (var cartItem in cartResponse) {
          final status = int.tryParse(cartItem['cart_status'].toString()) ?? 1;
          if (status > highestStatus) {
            highestStatus = status;
          }
        }

        fetchedOrders.add({
          'id': booking['id'],
          'user_name': booking['tbl_user']['user_name'],
          'booking_amount': booking['booking_amount'],
          'status': anyCancelled ? -1 : highestStatus, // <- Set to Cancelled if any item is cancelled
        });
      }

      setState(() {
        orders = fetchedOrders;
        isRefreshing = false; // Hide loading state
      });

      // Show success feedback
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Orders refreshed successfully'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );

      print('Orders fetched successfully: $orders');
    } catch (e) {
      setState(() {
        isRefreshing = false; // Hide loading state on error
      });

      // Show error feedback
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to refresh orders: $e'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 3),
        ),
      );

      print('Error fetching orders: $e');
    }
  }

  // Map cart_status to display text
  String getStatusText(int status) {
    switch (status) {
      case 1:
        return 'New Orders';
      case 2:
        return 'Packed';
      case 3:
        return 'Shipped';
      case 4:
        return 'Delivered';
      case -1:
        return 'Cancelled';
      default:
        return 'Unknown';
    }
  }

  @override
  void initState() {
    super.initState();
    fetchOrders();
  }

  @override
  Widget build(BuildContext context) {
    // Filter orders based on selected status
    final filteredOrders = selectedStatus == 'All'
        ? orders
        : orders.where((order) {
            final statusText = getStatusText(order['status']);
            return statusText == selectedStatus;
          }).toList();

    return Scaffold(
      backgroundColor: Colors.grey[900],
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Text(
                //   'View Orders',
                //   style: TextStyle(
                //     color: Colors.white,
                //     fontSize: 24,
                //     fontWeight: FontWeight.bold,
                //     letterSpacing: 1.1,
                //   ),
                // ),
                IconButton(
                  icon: isRefreshing
                      ? SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.redAccent,
                          ),
                        )
                      : Icon(Icons.refresh, color: Colors.redAccent, size: 28),
                  onPressed: isRefreshing
                      ? null // Disable button during refresh
                      : () async {
                          await fetchOrders();
                        },
                ),
              ],
            ),
            SizedBox(height: 20),

            // Dropdown for status filter
            Container(
              padding: EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: Colors.grey[850],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[700]!, width: 1),
              ),
              child: DropdownButton<String>(
                value: selectedStatus,
                isExpanded: true,
                dropdownColor: Colors.grey[850],
                icon: Icon(Icons.arrow_drop_down, color: Colors.redAccent),
                underline: SizedBox(),
                style: TextStyle(color: Colors.white, fontSize: 16),
                items: statusOptions.map((String status) {
                  return DropdownMenuItem<String>(
                    value: status,
                    child: Text(status),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  setState(() {
                    selectedStatus = newValue;
                  });
                },
              ),
            ),
            SizedBox(height: 20),

            // Orders List
            Expanded(
              child: filteredOrders.isEmpty
                  ? Center(
                      child: Text(
                        'No orders found',
                        style: TextStyle(
                          color: Colors.grey[400],
                          fontSize: 16,
                        ),
                      ),
                    )
                  : ListView.builder(
                      itemCount: filteredOrders.length,
                      itemBuilder: (context, index) {
                        return GestureDetector(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => Orderdetails(
                                  bid: filteredOrders[index]['id'],
                                ),
                              ),
                            );
                          },
                          child: Container(
                            margin: EdgeInsets.symmetric(vertical: 8),
                            padding: EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.grey[850],
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black,
                                  blurRadius: 8,
                                  offset: Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        filteredOrders[index]['user_name'],
                                        textAlign: TextAlign.start,
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      SizedBox(height: 8),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              'Total: ${filteredOrders[index]['booking_amount'].toString()}',
                                              style: TextStyle(
                                                color: Colors.grey[400],
                                                fontSize: 16,
                                              ),
                                            ),
                                          ),
                                          Text(
                                            getStatusText(
                                                filteredOrders[index]['status']),
                                            style: TextStyle(
                                              color: Colors.redAccent,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                Icon(
                                  Icons.arrow_forward_ios,
                                  color: Colors.redAccent,
                                  size: 20,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}