import 'package:flutter/material.dart';
import 'package:seller/main.dart';

class Orderdetails extends StatefulWidget {
  final int bid;
  const Orderdetails({super.key, required this.bid});

  @override
  State<Orderdetails> createState() => _OrderdetailsState();
}

class _OrderdetailsState extends State<Orderdetails> {
  // Sample order data (replace with actual data passed via constructor if needed)
  List<Map<String, dynamic>> order = [];

  void fetchOrderDetails() async {
    try {
      final response = await supabase
          .from('tbl_cart')
          .select(
            '*, tbl_product(product_name, product_photo,product_price), cancel_reason',
          )
          .eq('booking_id', widget.bid);
      setState(() {
        order =
            response; // Wrap the response in a list to match the expected format
      });
      print("response ${response[0]}");
      // Fetch a single order based on the ID
      // setState(() {
      //   order = [response]; // Wrap the response in a list to match the expected format
      // });
      print('Order details fetched successfully: $order');
    } catch (e) {
      print('Error fetching order details: $e');
    }
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    fetchOrderDetails(); // Fetch order details when the widget is initialized
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[900],
      appBar: AppBar(
        backgroundColor: Colors.grey[850],
        elevation: 0,
        title: Text(
          'Order Details',
          style: TextStyle(
            color: Colors.white,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: Colors.redAccent),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child:
            order.isEmpty
                ? Center(child: CircularProgressIndicator())
                : ListView.builder(
                  itemCount: order.length,
                  itemBuilder: (context, index) {
                    final item = order[index];
                    final product = item['tbl_product'] ?? {};
                    // Status mapping
                    String statusText;
                    Color statusColor;
                    switch (item['cart_status']) {
                      case 0:
                        statusText = 'New Order';
                        statusColor = Colors.blueAccent;
                        break;
                      case 1:
                        statusText = 'Order Placed';
                        statusColor = Colors.orangeAccent;
                        break;
                      case 2:
                        statusText = 'Packed';
                        statusColor = Colors.purpleAccent;
                        break;
                      case 3:
                        statusText = 'Shippened';
                        statusColor = Colors.green;
                        break;
                      case 4:
                        statusText = 'Delivered';
                        statusColor = Colors.grey;
                        break;
                      case -1:
                        statusText = 'Cancelled';
                        statusColor = Colors.redAccent;
                        break;
                      default:
                        statusText = 'Unknown';
                        statusColor = Colors.grey;
                    }
                    // Calculate total price
                    final int quantity = item['cart_quantity'] ?? 1;
                    final int price = int.parse(product['product_price']);
                    final int totalPrice = quantity * price;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Order Image and Basic Info
                        Container(
                          margin: EdgeInsets.only(bottom: 20),
                          padding: EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.grey[850],
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 8,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Order Image
                              ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.network(
                                  product['product_photo'] ??
                                      'https://via.placeholder.com/150',
                                  width: 100,
                                  height: 100,
                                  fit: BoxFit.cover,
                                  errorBuilder:
                                      (context, error, stackTrace) => Container(
                                        width: 100,
                                        height: 100,
                                        color: Colors.grey[700],
                                        child: Icon(
                                          Icons.image_not_supported,
                                          color: Colors.grey[400],
                                        ),
                                      ),
                                ),
                              ),
                              SizedBox(width: 16),
                              // Basic Info
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      product['product_name'] ?? 'Product Name',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 20,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      '₹${product['product_price'] ?? 'Price'}',
                                      style: TextStyle(
                                        color: Colors.grey[400],
                                        fontSize: 16,
                                      ),
                                    ),
                                    SizedBox(height: 8),
                                    Row(
                                      children: [
                                        Container(
                                          padding: EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: statusColor.withOpacity(0.2),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          child: Text(
                                            statusText,
                                            style: TextStyle(
                                              color: statusColor,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 8),
                                    Text(
                                      'Total: ₹${totalPrice.toString()}',
                                      style: TextStyle(
                                        color: Colors.greenAccent,
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Additional Details
                        Container(
                          margin: EdgeInsets.only(bottom: 20),
                          padding: EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.grey[850],
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.2),
                                blurRadius: 8,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Order Information',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              SizedBox(height: 12),
                              _buildDetailRow('Quantity', quantity.toString()),
                              _buildDetailRow(
                                'Order Date',
                                _formatOrderDate(item['created_at'] ?? ''),
                              ),
                            ],
                          ),
                        ),

                        if ((item['cancel_reason'] ?? '').toString().isNotEmpty)
                          Container(
                            margin: const EdgeInsets.only(bottom: 20),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.redAccent.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.12),
                                  blurRadius: 8,
                                  offset: Offset(0, 4),
                                ),
                              ],
                              border: Border.all(
                                color: Colors.redAccent,
                                width: 1,
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Cancellation Reason',
                                  style: TextStyle(
                                    color: Colors.redAccent,
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                SizedBox(height: 12),
                                Text(
                                  item['cancel_reason'],
                                  style: TextStyle(
                                    color: Colors.redAccent[100],
                                    fontSize: 15,
                                    fontStyle: FontStyle.italic,
                                    height: 1.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        // Update Status and Cancel Button for each item
                        Align(
                          alignment: Alignment.centerRight,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Show Update Status button only if not Delivered or Cancelled
                              if (item['cart_status'] != 4 &&
                                  item['cart_status'] != -1)
                                ElevatedButton(
                                  onPressed: () async {
                                    int newStatus =
                                        (item['cart_status'] as int) + 1;
                                    if (newStatus > 4) newStatus = 4;
                                    await supabase
                                        .from('tbl_cart')
                                        .update({'cart_status': newStatus})
                                        .eq('id', item['id']);
                                    setState(() {
                                      order[index]['cart_status'] = newStatus;
                                    });
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.redAccent,
                                    padding: EdgeInsets.symmetric(
                                      vertical: 10,
                                      horizontal: 18,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    elevation: 3,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.local_shipping,
                                        color: Colors.white,
                                        size: 18,
                                      ),
                                      SizedBox(width: 6),
                                      Text(
                                        () {
                                          switch (item['cart_status']) {
                                            case 1:
                                              return 'Packed';
                                            case 2:
                                              return 'Shipped';
                                            case 3:
                                              return 'Delivered';
                                            default:
                                              return 'Update Status';
                                          }
                                        }(),
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 15,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                           
                            ],
                          ),
                        ),
                        SizedBox(height: 20),
                      ],
                    );
                  },
                ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '$label:',
            style: TextStyle(color: Colors.grey[400], fontSize: 16),
          ),
          Text(
            value,
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  String _formatOrderDate(String dateStr) {
    if (dateStr.isEmpty) return '';
    try {
      final date = DateTime.parse(dateStr);
      // Example: 17 Apr 2025, 11:38 AM
      return '${date.day.toString().padLeft(2, '0')} '
          '${_monthName(date.month)} '
          '${date.year}, '
          '${_formatTime(date)}';
    } catch (e) {
      return dateStr;
    }
  }

  String _monthName(int month) {
    const months = [
      '',
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[month];
  }

  String _formatTime(DateTime date) {
    final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
    final ampm = date.hour >= 12 ? 'PM' : 'AM';
    final minute = date.minute.toString().padLeft(2, '0');
    return '$hour:$minute $ampm';
  }
}
