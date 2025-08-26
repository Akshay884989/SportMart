import 'package:flutter/material.dart';
import 'package:user/main.dart';
import 'package:user/screen/orderdetails.dart';

class Myorder extends StatefulWidget {
  const Myorder({super.key});

  @override
  State<Myorder> createState() => _MyorderState();
}

class _MyorderState extends State<Myorder> {
  List<Map<String, dynamic>> cartProducts = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchCartProducts();
  }

  // Fetch Cart Products from Supabase
  Future<void> fetchCartProducts() async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return;

      // Fetch all active bookings for the user
      final bookings = await supabase
          .from('tbl_booking')
          .select('id')
          .eq('user_id', user.id)
          .eq('booking_status', 1);

      if (bookings.isEmpty) {
        setState(() {
          cartProducts = [];
          isLoading = false;
        });
        return;
      }

      // List to store all products across bookings
      List<Map<String, dynamic>> products = [];

      // Loop through each booking
      for (var booking in bookings) {
        final cartResponse = await supabase
            .from('tbl_cart')
            .select('*')
            .eq('booking_id', booking['id']);

        // Fetch product details for each cart item
        for (var cartItem in cartResponse) {
          final productResponse = await supabase
              .from('tbl_product')
              .select('product_name, product_photo, product_price')
              .eq('id', cartItem['product_id'])
              .maybeSingle();

          if (productResponse != null) {
            // Ensure cart_status is treated as an integer
            final status = int.tryParse(cartItem['cart_status'].toString()) ?? -1;
            print("Cart Item Status: $status"); // Debug print to check status value

            products.add({
              "id": cartItem['id'],
              "order_id": cartItem['booking_id'],
              "product_id": cartItem['product_id'],
              "name": productResponse['product_name'],
              "image": productResponse['product_photo'],
              "price": productResponse['product_price'],
              "quantity": cartItem['cart_quantity'],
              "status": status, // Store as integer
            });
          }
        }
      }

      setState(() {
        cartProducts = products;
        isLoading = false;
      });
    } catch (e) {
      print("Error fetching cart products: $e");
      setState(() => isLoading = false);
    }
  }

  String _getOrderStatusText(int? status) {
    print("Status in _getOrderStatusText: $status"); // Debug print
    switch (status) {
      case 0:
        return 'Processing';
      case 1:
        return 'Order Placed';
      case 2:
        return 'Packed';
      case 3:
        return 'Shipped';
      case 4:
        return 'Delivered'; 
        case -1:
        return 'Cancelled';
        // Corrected typo
      default:
        return 'Unknown ($status)'; // Include status for debugging
    }
  }

  Color _getOrderStatusColor(int? status) {
    switch (status) {
      case 0:
        return Colors.blue;
      case 1:
        return Colors.orange;
      case 2:
        return const Color.fromARGB(255, 221, 224, 28);
      case 3:
        return Colors.red;
      case 4:
        return Colors.purpleAccent;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF181A20), // Dark background
      appBar: AppBar(
        title: const Text(
          'Order ',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF23272F),
        elevation: 4,
        iconTheme: const IconThemeData(color: Colors.orangeAccent),
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(
                color: Colors.orangeAccent,
                strokeWidth: 3,
              ),
            )
          : cartProducts.isEmpty
              ? const Center(
                  child: Text(
                    'No orders found',
                    style: TextStyle(color: Colors.white70, fontSize: 18),
                  ),
                )
              : ListView.builder(
                  itemCount: cartProducts.length,
                  itemBuilder: (context, index) {
                    final product = cartProducts[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
                      child: Card(
                        elevation: 4,
                        color: const Color(0xFF23272F),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        child: Container(
                          height: 130,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          child: Row(
                            children: [
                              GestureDetector(
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => OrderDetailsPage(
                                      orderId: product['order_id'],
                                      cartId: product['id'],
                                    ),
                                  ),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.network(
                                    product['image'],
                                    width: 120,
                                    height: 100,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) =>
                                        const Icon(Icons.error, color: Colors.white24),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 18),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      product['name'],
                                      style: const TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Price: \$${product['price']}',
                                      style: const TextStyle(
                                        color: Colors.greenAccent,
                                        fontSize: 15,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Qty: ${product['quantity']}',
                                      style: const TextStyle(
                                        color: Colors.white70,
                                        fontSize: 15,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Status: ${_getOrderStatusText(product['status'])}',
                                      style: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: _getOrderStatusColor(product['status']),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}