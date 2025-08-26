import 'package:admin/main.dart';
import 'package:flutter/material.dart';


class SellerComplaints extends StatefulWidget {
  const SellerComplaints({super.key});

  @override
  State<SellerComplaints> createState() => _SellerComplaintsState();
}

class _SellerComplaintsState extends State<SellerComplaints> {
  List<Map<String, dynamic>> complaintList = [];
 

  Future<void> fetchcomp() async {
    try {
      final response = await supabase.from('tbl_complaint').select('*,tbl_seller(*)');
      setState(() {
        complaintList = List<Map<String, dynamic>>.from(response);
      });
      print('object: $response');
    } catch (e) {
      print('Error fetching complaint: $e');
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

  void _showReplyPopup(BuildContext context, String complaintId) {
    final TextEditingController replyController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Reply'),
          content: SizedBox(
            height: 250,
            width: 500,
            child: TextField(
              controller: replyController,
              decoration: const InputDecoration(
                hintText: 'Enter your reply here',
                border: OutlineInputBorder(),
              ),
              maxLines: 5,
              cursorWidth: 3,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: (
              ) async {
                if (replyController.text.isNotEmpty) {
                  try {
                    await supabase
                        .from('tbl_complaint')
                        .update({'complaint_reply': replyController.text,'complaint_status':1})
                        .eq('id', complaintId);
                    if (mounted) {
                      Navigator.pop(context);
                      fetchcomp(); // Refresh the list after adding reply
                    }
                  } catch (e) {
                    print('Error adding reply: $e');
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Error adding reply: $e')),
                      );
                    }
                  }
                }
              },
              child: const Text('Submit'),
            ),
          ],
        );
      },
    );
  }

  @override
  void initState() {
    super.initState();
    fetchcomp();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'User Complaint',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: Colors.blue[900],
        elevation: 4,
        centerTitle: true,
      ),
      body: complaintList.isEmpty
          ? const Center(
              child: Text(
                'No complaints available',
                style: TextStyle(fontSize: 18, color: Colors.grey),
              ),
            )
          : ListView.builder(
              shrinkWrap: true,
              padding: const EdgeInsets.all(16.0),
              itemCount: complaintList.length,
              itemBuilder: (context, index) {
                final complaint = complaintList[index];
                // final imageUrl = complaint['complaint_photo'] ?? 'https://via.placeholder.com/120';
                return Card(
                  elevation: 3,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  margin: const EdgeInsets.only(bottom: 8.0),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Image Section with click handler
                        // GestureDetector(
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
                        const SizedBox(width: 16),
                        // Details Section
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Complaint ID
                              Text(
                                'Complaint ID',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[600],
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                complaint['id']?.toString() ?? 'N/A',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 16),
                              // User Name
                              Text(
                                'User Name',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[600],
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                complaint['tbl_seller']?['seller_name']?.toString() ?? 'Unknown',
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                              ),
                              const SizedBox(height: 16),
                              // Complaint Title
                              // Text(
                              //   'Complaint Title',
                              //   style: TextStyle(
                              //     fontSize: 14,
                              //     color: Colors.grey[600],
                              //     fontWeight: FontWeight.w500,
                              //   ),
                              // ),
                              // const SizedBox(height: 4),
                              // Text(
                              //   complaint['complaint_title']?.toString() ?? 'No Title',
                              //   style: TextStyle(
                              //     fontSize: 16,
                              //     color: Colors.black87,
                              //     height: 1.3,
                              //   ),
                              // ),
                              const SizedBox(height: 16),
                              // Complaint Description
                              Text(
                                'Description',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey[600],
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                complaint['complaint_description']?.toString() ?? 'No Description',
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.black87,
                                  height: 1.3,
                                ),
                              ),
                              const SizedBox(height: 16),
                              // Reply Button
                             complaint['complaint_status'] == 0 ? ElevatedButton(
                                
                                onPressed: () => _showReplyPopup(context, complaint['id'].toString()),
                                style: ElevatedButton.styleFrom(

                                  backgroundColor: Colors.blue[900],
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                child: const Text(
                                  'Add Reply',
                                  style: TextStyle(color: Colors.white),
                                ),
                              ) : Text("Reply: ${complaint['complaint_reply']?.toString() ?? 'No Reply'}",
                                style: const TextStyle(
                                  fontSize: 16,
                                  color: Colors.black87,
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}