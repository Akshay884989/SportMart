import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:timeline_tile/timeline_tile.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import 'package:user/main.dart';
import 'package:user/screen/complaint.dart';
import 'package:user/screen/productdetails.dart';
import 'package:user/screen/rating.dart';

class OrderDetailsPage extends StatefulWidget {
  final int orderId;
  final int cartId;

  const OrderDetailsPage({super.key, required this.orderId, required this.cartId});

  @override
  _OrderDetailsPageState createState() => _OrderDetailsPageState();
}

class _OrderDetailsPageState extends State<OrderDetailsPage> {
  Map<String, dynamic>? orderDetails;
  Map<String, dynamic> orderItems = {};
  bool isLoading = true;

  // Define color scheme for dark theme
  static const Color primaryColor = Color(0xFFFF9800); // OrangeAccent
  static const Color accentColor = Color(0xFFFFB74D); // Lighter orange
  static const Color backgroundColor = Color(0xFF181A20); // Dark background
  static const Color cardColor = Color(0xFF23272F); // Card dark

  @override
  void initState() {
    super.initState();
    fetchOrderDetails();
  }

  Future<void> fetchOrderDetails() async {
    try {
      final orderResponse = await supabase
          .from('tbl_booking')
          .select()
          .eq('id', widget.orderId)
          .single();

      final itemsResponse = await supabase
          .from('tbl_cart')
          .select('*, tbl_product(*)')
          .eq('id', widget.cartId)
          .single();

      // Ensure status is an integer
      final status = int.tryParse(itemsResponse['cart_status'].toString()) ?? -1;

      Map<String, dynamic> items = {
        "id": itemsResponse['id'],
        "product_id": itemsResponse['product_id'],
        "name": itemsResponse['tbl_product']['product_name'],
        "image": itemsResponse['tbl_product']['product_photo'],
        "price": itemsResponse['tbl_product']['product_price'],
        "quantity": itemsResponse['cart_quantity'],
        "status": status, // Store as integer
      };

      print("OrderDetailsPage - Fetched Status: $status"); // Debug print

      setState(() {
        orderDetails = orderResponse;
        orderItems = items;
        isLoading = false;
      });
    } catch (e) {
      print('Error fetching order details: $e');
      setState(() {
        isLoading = false;
      });
    }
  }

  String getOrderStatusText(int? status) {
    print("OrderDetailsPage - Status in getOrderStatusText: $status"); // Debug print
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
      default:
        return 'Unknown ($status)'; // Include status for debugging
    }
  }

  Color getOrderStatusColor(int? status) {
    switch (status) {
      case 0:
        return Colors.blue;
      case 1:
        return Colors.orange;
      case 2:
        return Colors.green;
      case 3:
        return Colors.red;
      case 4:
        return Colors.purpleAccent; // Match Myorder's color for Delivered
      case -1:
        return Colors.redAccent;
      default:
        return Colors.grey;
    }
  }

  Future<void> _generateAndDownloadBill() async {
    final pdf = pw.Document();
    final orderDate = DateTime.parse(orderDetails!['created_at']);
    final formattedDate = DateFormat('MMMM dd, yyyy').format(orderDate);
    final formattedTime = DateFormat('hh:mm a').format(orderDate);

    pdf.addPage(
      pw.Page(
        build: (pw.Context context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text("Order Bill", style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
            pw.SizedBox(height: 20),
            pw.Text("Order #${widget.orderId}", style: pw.TextStyle(fontSize: 18)),
            pw.Text("Order Date: $formattedDate at $formattedTime"),
            pw.Text("Status: ${getOrderStatusText(orderItems['status'])}"),
            pw.SizedBox(height: 20),
            pw.Text("Order Items", style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
            pw.Divider(),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(orderItems['name']),
                pw.Text("Qty: ${orderItems['quantity']}"),
                pw.Text("Rs.${orderItems['price']}"),
              ],
            ),
            pw.Divider(),
            pw.SizedBox(height: 20),
            pw.Text("Order Summary", style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
            pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
              pw.Text("Subtotal"),
              pw.Text("Rs.${orderItems['price']}"),
            ]),
            pw.Row(mainAxisAlignment: pw.MainAxisAlignment.spaceBetween, children: [
              pw.Text("Total", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
              pw.Text("Rs.${orderItems['price']}", style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
            ]),
          ],
        ),
      ),
    );

    final directory = await getExternalStorageDirectory();
    final file = File("${directory!.path}/Order_${widget.orderId}_Bill.pdf");
    await file.writeAsBytes(await pdf.save());
    OpenFile.open(file.path);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Bill downloaded to ${file.path}")),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        backgroundColor: backgroundColor,
        appBar: _buildAppBar(),
        body: Center(child: CircularProgressIndicator(color: primaryColor)),
      );
    }

    if (orderDetails == null) {
      return Scaffold(
        backgroundColor: backgroundColor,
        appBar: _buildAppBar(),
        body: Center(child: Text("Order not found", style: TextStyle(fontSize: 16, color: Colors.white))),
      );
    }

    final orderDate = DateTime.parse(orderDetails!['created_at']);
    final formattedDate = DateFormat('MMMM dd, yyyy').format(orderDate);
    final formattedTime = DateFormat('hh:mm a').format(orderDate);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatusCard(formattedDate, formattedTime),
            _buildSectionTitle("Order Information"),
            _buildItemCard(),
            _buildInfoCard(formattedDate, formattedTime),
            _buildSectionTitle("Order Summary"),
            _buildSummaryCard(),
            _buildActionButtons(),
            SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      title: Text(
        "Order #${widget.orderId}",
        style: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 20,
          color: Colors.white,
        ),
      ),
      backgroundColor: cardColor,
      foregroundColor: Colors.white,
      elevation: 0,
      centerTitle: false,
      iconTheme: IconThemeData(color: primaryColor),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildStatusCard(String formattedDate, String formattedTime) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Order Status",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: getOrderStatusColor(orderItems['status']).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  getOrderStatusText(orderItems['status']),
                  style: TextStyle(
                    color: getOrderStatusColor(orderItems['status']),
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 20),
          _buildOrderTimeline(orderItems['status']),
        ],
      ),
    );
  }

  Widget _buildItemCard() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => Details(product: orderItems['product_id'].toString()),
                  ),
                );
              },
              child: Image.network(
                orderItems['image'],
                width: 80,
                height: 80,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => Container(
                  width: 80,
                  height: 80,
                  color: Colors.grey[800],
                  child: Icon(Icons.image_not_supported, color: Colors.grey[600]),
                ),
              ),
            ),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  orderItems['name'],
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    color: Colors.white,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 8),
                Text(
                  "Qty: ${orderItems['quantity']}",
                  style: TextStyle(
                    color: Colors.grey[400],
                    fontSize: 14,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  "Rs.${orderItems['price']}",
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    color: primaryColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(String formattedDate, String formattedTime) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildInfoRow("Order Date", "$formattedDate at $formattedTime"),
          SizedBox(height: 16),
          _buildInfoRow("Payment Status", orderDetails!['booking_status'] == 1 ? "Paid" : "Pending"),
        ],
      ),
    );
  }

  Widget _buildSummaryCard() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Subtotal",
                style: TextStyle(color: Colors.grey[400], fontSize: 14),
              ),
              Text(
                "Rs.${orderItems['price']}",
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: Colors.white,
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Total",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
              Text(
                "Rs.${orderItems['price']}",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: primaryColor,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    bool canCancel = orderItems['status'] != null && orderItems['status'] < 3 && orderItems['status'] != -1;
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.15),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          ElevatedButton.icon(
            icon: Icon(Icons.star_border_outlined, size: 20),
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => Rating(product: orderItems['product_id'])));
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: accentColor,
              foregroundColor: Colors.black,
              minimumSize: Size(double.infinity, 50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              elevation: 0,
            ),
            label: Text(
              "Rate Us",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
          SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (context) => Complaint(id: orderItems['product_id'])));
            },
            icon: Icon(Icons.support_agent, size: 20, color: primaryColor),
            label: Text(
              "Post a Complaint",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: primaryColor),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: primaryColor,
              side: BorderSide(color: primaryColor, width: 1.5),
              minimumSize: Size(double.infinity, 50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
          SizedBox(height: 12),
          ElevatedButton.icon(
            icon: Icon(Icons.download, size: 20),
            onPressed: _generateAndDownloadBill,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green[600],
              foregroundColor: Colors.white,
              minimumSize: Size(double.infinity, 50),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              elevation: 0,
            ),
            label: Text(
              "Download Bill",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
          ),
          SizedBox(height: 12),
          if (canCancel)
            OutlinedButton.icon(
              icon: Icon(Icons.cancel, size: 20, color: Colors.redAccent),
              label: Text(
                "Cancel Order",
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.redAccent),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.redAccent,
                side: BorderSide(color: Colors.redAccent, width: 1.5),
                minimumSize: Size(double.infinity, 50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              onPressed: () => _showCancelDialog(context),
            ),
        ],
      ),
    );
  }

  void _showCancelDialog(BuildContext context) {
    final TextEditingController reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: cardColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: const [
            Icon(Icons.cancel, color: Colors.redAccent),
            SizedBox(width: 8),
            Text("Cancel Order", style: TextStyle(color: Colors.white)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "Please provide a reason for cancellation:",
              style: TextStyle(color: Colors.white70),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: reasonController,
              maxLines: 3,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: "Enter reason...",
                hintStyle: const TextStyle(color: Colors.white54),
                filled: true,
                fillColor: backgroundColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            child: const Text("Close", style: TextStyle(color: Colors.white70)),
            onPressed: () => Navigator.of(context).pop(),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text("Cancel Order"),
            onPressed: () async {
              final reason = reasonController.text.trim();
              if (reason.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Please provide a reason for cancellation")),
                );
                return;
              }
              Navigator.of(context).pop();
              await _cancelOrder(reason);
            },
          ),
        ],
      ),
    );
  }

  Future<void> _cancelOrder(String reason) async {
    try {
      // Update the order/cart status in your database (example: set status to -1 for cancelled)
      await supabase
          .from('tbl_cart')
          .update({'cart_status': -1, 'cancel_reason': reason})
          .eq('id', orderItems['id']);

      setState(() {
        orderItems['status'] = -1;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Order cancelled successfully ")),
      );
      
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(" Your Money Will Credited within 1 week ")),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Failed to cancel order: $e")),
      );
    }
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.grey[400],
            fontSize: 14,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildOrderTimeline(int? status) {
    return Column(
      children: [
        TimelineTile(
          alignment: TimelineAlign.start,
          isFirst: true,
          indicatorStyle: IndicatorStyle(
            width: 24,
            color: Colors.green,
            padding: EdgeInsets.only(right: 8),
            iconStyle: IconStyle(color: Colors.white, iconData: Icons.check, fontSize: 14),
          ),
          endChild: _buildTimelineChild("Order Placed", "Your order has been placed successfully", true),
        ),
        TimelineTile(
          alignment: TimelineAlign.start,
          indicatorStyle: IndicatorStyle(
            width: 24,
            color: status != null && status >= 2 ? Colors.green : Colors.grey[800]!,
            padding: EdgeInsets.only(right: 8),
            iconStyle: IconStyle(
              color: Colors.white,
              iconData: status != null && status >= 2 ? Icons.check : Icons.circle,
              fontSize: 14,
            ),
          ),
          endChild: _buildTimelineChild("Packed", "Your order is being processed", status != null && status >= 2),
        ),
        if (status == -1)
          TimelineTile(
            alignment: TimelineAlign.start,
            indicatorStyle: IndicatorStyle(
              width: 24,
              color: Colors.redAccent,
              padding: EdgeInsets.only(right: 8),
              iconStyle: IconStyle(
                color: Colors.white,
                iconData: Icons.cancel,
                fontSize: 14,
              ),
            ),
            endChild: _buildTimelineChild(
              "Cancelled",
              "Your order has been cancelled",
              true,
            ),
          ),
        if (status != -1)
          TimelineTile(
            alignment: TimelineAlign.start,
            indicatorStyle: IndicatorStyle(
              width: 24,
              color: status != null && status >= 3 ? Colors.green : Colors.grey[800]!,
              padding: EdgeInsets.only(right: 8),
              iconStyle: IconStyle(
                color: Colors.white,
                iconData: status != null && status >= 3 ? Icons.check : Icons.circle,
                fontSize: 14,
              ),
            ),
            endChild: _buildTimelineChild("Shipped", "Your order has been shipped", status != null && status >= 3),
          ),
        TimelineTile(
          alignment: TimelineAlign.start,
          isLast: true,
          indicatorStyle: IndicatorStyle(
            width: 24,
            color: status != null && status >= 4 ? Colors.green : Colors.grey[800]!,
            padding: EdgeInsets.only(right: 8),
            iconStyle: IconStyle(
              color: Colors.white,
              iconData: status != null && status >= 4 ? Icons.check : Icons.circle,
              fontSize: 14,
            ),
          ),
          endChild: _buildTimelineChild("Delivered", "Your order has been delivered", status != null && status >= 4),
        ),
      ],
    );
  }

  Widget _buildTimelineChild(String title, String subtitle, bool isActive) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
              color: isActive ? Colors.white : Colors.grey[500],
            ),
          ),
          SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 12,
              color: isActive ? Colors.grey[400] : Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }
}