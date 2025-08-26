import 'package:flutter/material.dart';
import 'package:seller/main.dart';

class Viewcomplaint extends StatefulWidget {
  const Viewcomplaint({super.key});

  @override
  State<Viewcomplaint> createState() => _ViewcomplaintState();
}

class _ViewcomplaintState extends State<Viewcomplaint> {
  List<Map<String, dynamic>> complaint = [];

  void fetchcomplaint() async {
    try {
      String uid = supabase.auth.currentUser!.id;
      final response = await supabase
          .from('tbl_complaint')
          .select()
          .eq('seller_id', uid);

      setState(() {
        complaint = List<Map<String, dynamic>>.from(response);
      });
      print('object: $response');
    } catch (e) {
      print('Error: $e');
    }
  }
  // void _showImagePopup(BuildContext context, String imageUrl) {
  //   showDialog(
  //     context: context,
  //     builder: (BuildContext context) {
  //       return Dialog(
  //         backgroundColor: Colors.transparent,
  //         child: GestureDetector(
  //           onTap: () => Navigator.pop(context),
  //           child: InteractiveViewer(
  //             panEnabled: true,
  //             minScale: 0.5,
  //             maxScale: 4.0,
  //             child: Image.network(
  //               imageUrl,
  //               fit: BoxFit.contain,
  //               errorBuilder: (context, error, stackTrace) => Container(
  //                 color: Colors.grey[300],
  //                 child: const Center(
  //                   child: Icon(Icons.error, color: Colors.grey, size: 50),
  //                 ),
  //               ),
  //             ),
  //           ),
  //         ),
  //       );
  //     },
  //   );
  // }

  @override
  void initState() {
    super.initState();
    fetchcomplaint();
  }

  Color _getStatusColor(int status) {
    switch (status) {
      case 0:
        return Colors.orange;
      case 1:
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  String _getStatus(int status) {
    switch (status) {
      case 0:
        return "Pending";
      case 1:
        return "Replyed";
      default:
        return "Status Unknown";
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'View Complaint',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontSize: 22,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF003366),
        elevation: 4,
      ),
      body: complaint.isEmpty
          ? const Center(
              child: Text(
                'No complaints available',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16.0),
              itemCount: complaint.length,
              itemBuilder: (context, index) {
                final currentComplaint = complaint[index];
                // final imageUrl = currentComplaint['complaint_photo'] ?? 'https://via.placeholder.com/150'; // Default image URL
                return Card(
                  elevation: 2,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  margin: const EdgeInsets.only(bottom: 8.0),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                        //   child: ClipRRect(
                        //     borderRadius: BorderRadius.circular(8),
                        //     child: GestureDetector(
                        //   onTap: () => _showImagePopup(context, imageUrl),
                        //   child: ClipRRect(
                        //     borderRadius: BorderRadius.circular(8),
                        //     child: Image.network(
                        //       imageUrl,
                        //       width: 120,
                        //       height: 120,
                        //       fit: BoxFit.cover,
                        //       errorBuilder: (context, error, stackTrace) => Container(
                        //         width: 120,
                        //         height: 120,
                        //         color: Colors.grey[300],
                        //         child: const Icon(Icons.image_not_supported, color: Colors.grey),
                        //       ),
                        //     ),
                        //   ),
                        // ),
                        //   ),
                        ),
                        const SizedBox(height: 24),
                        // Text(
                        //   'Product Name',
                        //   style: TextStyle(
                        //     fontSize: 18,
                        //     fontWeight: FontWeight.bold,
                        //     color: Colors.blue[900],
                        //   ),
                        // ),
                        // const SizedBox(height: 8),
                        // Text(
                        //   currentComplaint['tbl_product']?['product_name'] ?? 'No product name available',
                        //   style: const TextStyle(
                        //     fontSize: 16,
                        //     color: Colors.black87,
                        //   ),
                        // ),
                        // const SizedBox(height: 20),
                        // Text(
                        //   'Title',
                        //   style: TextStyle(
                        //     fontSize: 18,
                        //     fontWeight: FontWeight.bold,
                        //     color: Colors.blue[900],
                        //   ),
                        // ),
                        // const SizedBox(height: 8),
                        // Text(
                        //   currentComplaint['complaint_title'] ?? 'No title available',
                        //   style: const TextStyle(
                        //     fontSize: 16,
                        //     color: Colors.black87,
                        //   ),
                        // ),
                        const SizedBox(height: 20),
                        Text(
                          'Description',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue[900],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          currentComplaint['complaint_description'] ?? 'No description available',
                          style: const TextStyle(
                            fontSize: 16,
                            color: Colors.black87,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'Reply',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue[900],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            currentComplaint['complaint_reply'] ?? 'No reply available',
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.black87,
                              height: 1.5,
                            ),
                          ),
                          
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Text(_getStatus(
                           currentComplaint ["complaint_status"]),
                         style: TextStyle(
                      color: _getStatusColor(
                            currentComplaint["complaint_status"]),
                      fontWeight: FontWeight.bold,
                    ),
                            ),
                          ],
                        )
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}