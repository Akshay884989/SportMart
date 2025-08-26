import 'package:flutter/material.dart';
import 'package:user/main.dart';
import 'package:user/screen/productdetails.dart';
import 'package:user/services/cart_services.dart';

class SearchCatgory extends StatefulWidget {
  final int category;
  const SearchCatgory({super.key, required this.category});

  @override
  State<SearchCatgory> createState() => _SearchCatgoryState();
}

class _SearchCatgoryState extends State<SearchCatgory> {
  List<Map<String, dynamic>> products = [];
  List<Map<String, dynamic>> filteredProducts = [];
  final TextEditingController _searchController = TextEditingController();

  Future<void> fetchProduct() async {
    try {
      print('Fetching products for category: ${widget.category}');
      final response = await supabase
          .from('tbl_product')
          .select('*, tbl_subcategory!inner(*)')
          .eq('tbl_subcategory.category_id', widget.category);

      List<Map<String, dynamic>> productList = [];

      for (var product in response) {
        // Fetch stock quantity
        final stockResponse = await supabase
            .from('tbl_stock')
            .select('stock_quantity')
            .eq('product_id', product['id']);

        int totalStock = stockResponse.fold(
            0, (sum, item) => sum + (item['stock_quantity'] as int));

        // Fetch cart quantity
        final cartResponse = await supabase
            .from('tbl_cart')
            .select('cart_quantity')
            .eq('product_id', product['id']);

        int totalCartQty = cartResponse.fold(
            0, (sum, item) => sum + (item['cart_quantity'] as int));

        // Calculate remaining stock
        int remainingStock = totalStock - totalCartQty;

        // Fetch reviews for average rating
        final reviewResponse = await supabase
            .from('tbl_rating')
            .select('rating_review')
            .eq('product_id', product['id']);
        final reviews = List<Map<String, dynamic>>.from(reviewResponse);

        // Calculate average rating
        double avgRating = 0.0;
        if (reviews.isNotEmpty) {
          final totalRating = reviews.fold<double>(
              0, (sum, review) => sum + (review['rating_review'] as num).toDouble());
          avgRating = totalRating / reviews.length;
        }
        print("Average rating for product ${product['product_name']}: $avgRating");

        // Add stock and rating to product map
        product['remaining_stock'] = remainingStock;
        product['rating_review'] = avgRating;
        productList.add(product);
      }

      setState(() {
        products = productList;
        filteredProducts = products; // Initialize filtered list
      });
    } catch (e) {
      print('Error fetching products: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    fetchProduct();
    _searchController.addListener(_onSearchChanged);
  }

  void _onSearchChanged() {
    String keyword = _searchController.text.toLowerCase();
    setState(() {
      filteredProducts = products.where((product) {
        final name = (product['product_name'] ?? '').toString().toLowerCase();
        return name.contains(keyword);
      }).toList();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  final cartService = CartService(supabase);

  void addItemToCart(BuildContext context, int itemId) {
    cartService.addToCart(context, itemId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF181A20),
      appBar: AppBar(
        backgroundColor: const Color(0xFF23272F),
        title: Container(
          height: 45,
          decoration: BoxDecoration(
            color: const Color(0xFF23272F),
            borderRadius: BorderRadius.circular(10),
          ),
          child: TextFormField(
            controller: _searchController,
            style: const TextStyle(color: Colors.white),
            decoration: const InputDecoration(
              hintText: 'Search Product...',
              hintStyle: TextStyle(color: Colors.white54),
              prefixIcon: Icon(Icons.search, color: Colors.white54),
              border: InputBorder.none,
              contentPadding: EdgeInsets.only(top: 12),
            ),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: filteredProducts.isEmpty
            ? const Center(
                child: Text(
                  "No products found",
                  style: TextStyle(color: Colors.white70),
                ),
              )
            : GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.65, // Adjusted for no button in out-of-stock
                ),
                itemCount: filteredProducts.length,
                itemBuilder: (context, index) {
                  final data = filteredProducts[index];
                  final remainingStock = data['remaining_stock'] ?? 0;

                  return GestureDetector(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              Details(product: data['id'].toString()),
                        ),
                      );
                    },
                    child: Card(
                      elevation: 6,
                      color: const Color(0xFF23272F),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      shadowColor: Colors.blueGrey.withOpacity(0.3),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          // Product Image with Stock Status
                          Stack(
                            children: [
                              ClipRRect(
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(12),
                                ),
                                child: Image.network(
                                  data['product_photo'],
                                  height: 140,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Container(
                                      height: 140,
                                      color: Colors.grey[900],
                                      child: const Icon(
                                        Icons.image_not_supported,
                                        size: 50,
                                        color: Colors.white24,
                                      ),
                                    );
                                  },
                                ),
                              ),
                              if (remainingStock <= 0)
                                Positioned(
                                  top: 8,
                                  right: 8,
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.red,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      'Out of Stock',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          // Product Details
                          Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 6,
                            ),
                            child: Column(
                              children: [
                                Text(
                                  data['product_name'],
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                // Star rating row
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    for (int i = 1; i <= 5; i++)
                                      Icon(
                                        i <= (data['rating_review'] ?? 0).round()
                                            ? Icons.star
                                            : Icons.star_border,
                                        color: Colors.amber,
                                        size: 18,
                                      ),
                                    const SizedBox(width: 6),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  "₹ ${data['product_price']}",
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.greenAccent,
                                  ),
                                ),
                                const SizedBox(height: 8),
                              ],
                            ),
                          ),
                          // Add to Cart Button (only if in stock)
                          if (remainingStock > 0)
                            Container(
                              margin: const EdgeInsets.all(8),
                              width: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  addItemToCart(context, data['id']);
                                },
                                icon: const Icon(
                                  Icons.add_shopping_cart,
                                  size: 20,
                                  color: Colors.white,
                                ),
                                label: const Text(
                                  'Add to Cart',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF005BB5),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 10,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }
}