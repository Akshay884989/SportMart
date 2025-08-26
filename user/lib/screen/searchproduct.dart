import 'package:flutter/material.dart';
import 'package:user/main.dart';

class Searchproduct extends StatefulWidget {
  const Searchproduct({super.key});

  @override
  State<Searchproduct> createState() => _SearchproductState();
}

class _SearchproductState extends State<Searchproduct> {
  final TextEditingController _searchController = TextEditingController();
  late PageController _pageController;
  List<Map<String, dynamic>> product = [];
  List<Map<String, dynamic>> filteredproduct = [];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
    fetchData();
    _searchController.addListener(() {
      filterSearchResults(_searchController.text);
    });
  }

  Future<void> fetchData() async {
    try {
      final response = await supabase.from('tbl_product').select();
      print("Product Data: $response");
      setState(() {
        product = List<Map<String, dynamic>>.from(response);
        filteredproduct = product; // Initially show all items
      });
    } catch (e) {
      print("Error: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error loading data: $e')),
      );
    }
  }

  void filterSearchResults(String query) {
    List<Map<String, dynamic>> searchResults = [];
    if (query.isEmpty) {
      searchResults = product;
    } else {
      searchResults = product.where((products) {
        final name = products['product_name']?.toString().toLowerCase() ?? '';
        final description = products['product_description']?.toString().toLowerCase() ?? '';
        final searchLower = query.toLowerCase();
        return name.contains(searchLower) || description.contains(searchLower);
      }).toList();
    }
    
    setState(() {
      filteredproduct = searchResults;
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        // decoration: BoxDecoration(
        //   gradient: LinearGradient(
        //     colors: [
        //       Colors.green.shade200,
        //       Colors.white,
        //     ],
        //     begin: AlignmentDirectional.topCenter,
        //     end: AlignmentDirectional.bottomCenter,
        //   ),
        // ),
        child: Column(
          children: [
            SizedBox(height: 60),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: TextFormField(
                controller: _searchController,
                decoration: InputDecoration(
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide(width: 2, color: Colors.black45),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(30),
                    borderSide: BorderSide(color: Colors.grey),
                  ),
                  hintText: 'Search sport items',
                  label: Text("Search"),
                  prefixIcon: Icon(Icons.search),
                  suffixIcon: IconButton(
                    icon: Icon(Icons.clear),
                    onPressed: () {
                      _searchController.clear();
                    },
                  ),
                ),
              ),
            ),
            Expanded(
              child: filteredproduct.isEmpty
                  ? Center(
                      child: Text(
                        'No items found',
                        style: TextStyle(fontSize: 16, color: Colors.grey),
                      ),
                    )
                  : ListView.builder(
                      padding: EdgeInsets.all(15),
                      itemCount: filteredproduct.length.clamp(0, 5),
                      itemBuilder: (context, index) {
                        final prdtc = filteredproduct[index];
                        return Padding(
                          padding: EdgeInsets.all(5),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      prdtc['product_name'] ?? 'Unnamed Item',
                                      style: TextStyle(
                                        fontSize: 16,
                                        // fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    ],
                                ),
                              ),
                              IconButton(
                                icon: Icon(Icons.arrow_outward),
                                onPressed: () {},
                              ),
                            ],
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