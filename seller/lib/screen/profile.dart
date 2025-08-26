import 'package:flutter/material.dart';
import 'package:seller/main.dart';
import 'package:seller/screen/editprofile.dart';


class Profile extends StatefulWidget {
  const Profile({super.key});

  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  String name = "";
  String email = "";
  String address = "";
  String contact = "";
  String image = '';

  Future<void> fetchseller() async {
    try {
      String uid = supabase.auth.currentUser!.id;
      final response =
          await supabase.from("tbl_seller").select().eq('id', uid).single();
          print("response$response");
      setState(() {
        name = response['seller_name'];
        email = response['seller_email'];
        address = response['seller_address'];
        contact = response['seller_contact'];
        image = response['seller_photo'];
        
      });
    } catch (e) {
      print("seller not found $e");
    }
  }

  

  @override
  void initState() {
    super.initState();
    fetchseller();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            title: const Text(
              'Profile',
              style: TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            expandedHeight: 260,
            floating: true,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF8E24AA), // Purple 600
                      Color(0xFF1976D2), // Blue 700
                    ],
                  ),
                ),
                 padding: const EdgeInsets.only(top: 80, left: 20, right: 20,bottom: 20),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundImage: NetworkImage(image),
                      radius: 120,
                      backgroundColor: Colors.white,
                      
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        name,
                        style: const TextStyle(
                          fontSize: 24,
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildInfoTile(
                            icon: Icons.email,
                            title: 'Email',
                            value: email,
                          ),
                          const Divider(height: 24),
                          _buildInfoTile(
                            icon: Icons.location_on,
                            title: 'Address',
                            value: address,
                            maxLines: 2,
                          ),
                          const Divider(height: 24),
                          _buildInfoTile(
                            icon: Icons.phone,
                            title: 'Contact',
                            value: contact,
                          ),
                        ],
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => Editprofile()),
                      ),
                      icon: const Icon(Icons.edit, size: 20),
                      label: const Text(
                        'Edit Profile',
                        style: TextStyle(fontSize: 16),
                      ),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 4,
                        foregroundColor: Colors.white,
                        backgroundBuilder: (context, states, child) {
                          return Container(
                            decoration: const BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Color(0xFF8E24AA), // Purple 600
                                  Color(0xFF1976D2), // Blue 700
                                ],
                              ),
                              borderRadius: BorderRadius.all(Radius.circular(12)),
                            ),
                            child: child,
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // SizedBox(
                  //   width: double.infinity,
                  //   child: OutlinedButton.icon(
                  //     onPressed: () => Navigator.push(
                  //       context,
                  //       MaterialPageRoute(builder: (context) => Changepass()),
                  //     ),
                  //     icon: const Icon(Icons.lock, size: 20),
                  //     label: const Text(
                  //       'Change Password',
                  //       style: TextStyle(fontSize: 16),
                  //     ),
                  //     style: OutlinedButton.styleFrom(
                  //       foregroundColor: const Color(0xFF1976D2),
                  //       side: const BorderSide(
                  //         color: Color(0xFF8E24AA),
                  //         width: 2,
                  //       ),
                  //       padding: const EdgeInsets.symmetric(vertical: 16),
                  //       shape: RoundedRectangleBorder(
                  //         borderRadius: BorderRadius.circular(12),
                  //       ),
                  //       backgroundColor: Colors.white.withOpacity(0.1),
                  //     ),
                  //   ),
                  // ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoTile({
    required IconData icon,
    required String title,
    required String value,
    int maxLines = 1,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          color: const Color(0xFF1976D2),
          size: 24,
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: Color(0xFF1976D2),
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            SizedBox(
              width: 250,
              child: Text(
                value.isEmpty ? 'Not set' : value,
                style: const TextStyle(
                  color: Colors.black87,
                  fontSize: 16,
                ),
                maxLines: maxLines,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ],
    );
  }
}