import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:user/main.dart';
import 'package:user/screen/home_content.dart';
import 'package:user/screen/myaccount.dart';
import 'package:user/screen/mycart.dart';
import 'package:user/screen/myorder.dart';
import 'package:user/screen/startup.dart';
import 'package:user/screen/viewcomplaint.dart';

class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  String name = "";
  List<Widget> pages = [ HomeContent(), MyAccount(), Mycart()];
  int selectedIndex = 0;
  bool isLoading = true;

  String getInitials(String name) {
    List<String> nameParts = name.split(' ');
    String initials = '';
    if (nameParts.isNotEmpty) {
      initials += nameParts[0][0];
      if (nameParts.length > 1) {
        initials += nameParts[1][0];
      }
    }
    return initials.toUpperCase();
  }

  @override
  void initState() {
    super.initState();
    fetchUser();
  }

  Future<void> fetchUser() async {
    try {
      String uid = supabase.auth.currentUser!.id;
      final response = await supabase.from('tbl_user').select().eq('id', uid).single();
      setState(() {
        name = response['user_name'];
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      print('Error: $e');
    }
  }

  Future<void> _logout() async {
    try {
      await Supabase.instance.client.auth.signOut();
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => Startup()),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error logging out: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        backgroundColor: Colors.grey[900],
        body: Center(
          child: CircularProgressIndicator(
            color: Colors.orangeAccent,
            strokeWidth: 3,
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.grey[900],
      drawer: _buildDrawer(context),
      appBar: selectedIndex == 2
          ? null
          : AppBar(
              backgroundColor: Colors.grey[850],
              elevation: 0,
              title: Row(
                children: [
                  Icon(Icons.sports, color: Colors.orangeAccent, size: 28),
                  SizedBox(width: 8),
                  Text(
                    "SportMart",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
              iconTheme: IconThemeData(color: Colors.orangeAccent),
            
            ),
      body: AnimatedSwitcher(
        duration: Duration(milliseconds: 300),
        child: pages[selectedIndex],
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  Widget _buildDrawer(BuildContext context) {
    return Drawer(
      width: 280,
      backgroundColor: Colors.grey[850],
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.horizontal(right: Radius.circular(20)),
      ),
      child: Column(
        children: [
          // Drawer Header
          Container(
            height: 200,
            width: double.infinity,
            padding: EdgeInsets.all(24),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [Colors.orange[700]!, Colors.orange[400]!],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(20)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 8,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => MyAccount()),
                    );
                  },
                  child: CircleAvatar(
                    radius: 40,
                    backgroundColor: Colors.white.withOpacity(0.9),
                    child: Text(
                      getInitials(name),
                      style: TextStyle(
                        fontSize: 28,
                        color: Colors.orange[900],
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: 16),
                Text(
                  name,
                  style: TextStyle(
                    fontSize: 20,
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.5,
                  ),
                  textAlign: TextAlign.center,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          // Drawer Items
          Expanded(
            child: ListView(
              padding: EdgeInsets.symmetric(vertical: 20, horizontal: 12),
              children: [
                _buildDrawerItem(
                  Icons.feedback,
                  'Complaint',
                  () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => Viewcomplaint()),
                    );
                  },
                ),
                _buildDrawerItem(
                  Icons.shopping_bag,
                  'Orders',
                  () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => Myorder()),
                    );
                  },
                ),
                _buildDrawerItem(
                  Icons.logout,
                  'Log Out',
                  () {
                   _logout();
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(IconData icon, String title, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          hoverColor: Colors.orange[800]!.withOpacity(0.2),
          splashColor: Colors.orange[600]!.withOpacity(0.3),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            child: Row(
              children: [
                Icon(icon, color: Colors.orangeAccent, size: 26),
                SizedBox(width: 16),
                Text(
                  title,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavigationBar() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.grey[850],
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: BottomNavigationBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        currentIndex: selectedIndex,
        selectedItemColor: Colors.orangeAccent,
        unselectedItemColor: Colors.grey[500],
        selectedLabelStyle: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 12,
          letterSpacing: 0.3,
        ),
        unselectedLabelStyle: TextStyle(
          fontWeight: FontWeight.w500,
          fontSize: 12,
          letterSpacing: 0.3,
        ),
        showUnselectedLabels: true,
        items: [
        
          BottomNavigationBarItem(
            icon: Icon(Icons.home, size: 28),
            activeIcon: Icon(Icons.home, size: 28, color: Colors.orangeAccent),
            label: "Home",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_circle, size: 28),
            activeIcon: Icon(Icons.account_circle, size: 28, color: Colors.orangeAccent),
            label: "Account",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_bag_sharp, size: 28),
            activeIcon: Icon(Icons.shopping_bag_sharp, size: 28, color: Colors.orangeAccent),
            label: "Cart",
          ),
        ],
        onTap: (value) {
          setState(() {
            selectedIndex = value;
          });
        },
      ),
    );
  }
}