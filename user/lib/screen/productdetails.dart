import 'package:flutter/material.dart';
import 'package:user/main.dart';
import 'package:user/services/cart_services.dart';

class Details extends StatefulWidget {
  final String product;
  const Details({super.key, required this.product});

  @override
  State<Details> createState() => _DetailsState();
}

class _DetailsState extends State<Details> {
  String name = "";
  String image = "";
  String description = "";
  String price = "";
  List<Map<String, dynamic>> reviews = [];
  bool isSaved = false;
   int remainingStock = 0;

  Future<void> fetchProduct() async {
    try {
      final response = await supabase
          .from('tbl_product')
          .select()
          .eq('id', widget.product)
          .single();
      print("Product Data: $response");

      // Fetch stock (adjust field name as needed)
      final stockResponse = await supabase
          .from('tbl_stock')
          .select('stock_quantity')
          .eq('product_id', widget.product);

      int totalStock = stockResponse.fold(0, (sum, item) => sum + (item['stock_quantity'] as int? ?? 0));

      setState(() {
        name = response['product_name'] ?? 'Unnamed Product';
        image = response['product_photo'] ?? '';
        description = response['product_details'] ?? 'No description available';
        price = response['product_price']?.toString() ?? '0';
        remainingStock = totalStock;
      });
    } catch (e) {
      print('Error fetching product: $e');
    }
  }

  Future<void> fetchReviews() async {
    try {
      final response = await supabase
          .from('tbl_rating')
          .select('rating_review, review_content, created_at')
          .eq('product_id', widget.product);
      print("Reviews Data: $response");

      setState(() {
        reviews = List<Map<String, dynamic>>.from(response);
      });
    } catch (e) {
      print('Error fetching reviews: $e');
    }
  }

  

  

  @override
  void initState() {
    super.initState();
    fetchProduct();
    fetchReviews();
  }

  final cartService = CartService(supabase);

  void addItemToCart(BuildContext context, int itemId) {
    cartService.addToCart(context, itemId);
  }

  Widget buildStarRating(int rating) {
    return Row(
      children: List.generate(5, (index) {
        return Icon(
          index < rating ? Icons.star : Icons.star_border,
          color: Colors.amber,
          size: 20,
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF181A20),
      appBar: AppBar(
        title: const Text(
          'Product Details',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.orangeAccent,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF23272F),
        elevation: 4,
        iconTheme: const IconThemeData(color: Colors.orangeAccent),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Product Image
              Card(
                elevation: 6,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                color: const Color(0xFF23272F),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    image.isNotEmpty
                        ? image
                        : 'https://via.placeholder.com/400x300',
                    width: double.infinity,
                    height: 300,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        width: double.infinity,
                        height: 300,
                        color: Colors.grey[900],
                        child: const Icon(Icons.image_not_supported, size: 50, color: Colors.white24),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Product Details Card
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                color: const Color(0xFF23272F),
                shadowColor: Colors.blueGrey.withOpacity(0.3),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Product Name
                      Text(
                        name.toUpperCase(),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.orangeAccent,
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Price
                      Row(
                        children: [
                          const Icon(
                            Icons.currency_rupee,
                            color: Colors.orangeAccent,
                            size: 24,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            price,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.orangeAccent,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Description
                      const Text(
                        'Product Description',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        description,
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.white70,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Reviews Section
                      const Text(
                        'Customer Reviews',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 10),
                      reviews.isEmpty
                          ? const Text(
                              'No reviews yet.',
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.white54,
                              ),
                            )
                          : Column(
                              children: reviews.map((review) {
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12.0),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      // Star Rating
                                      buildStarRating(
                                          review['rating_review'] ?? 0),
                                      const SizedBox(width: 10),
                                      // Review Content
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              review['review_content'] ??
                                                  'No comment',
                                              style: const TextStyle(
                                                fontSize: 16,
                                                color: Colors.white,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              'Posted on ${review['created_at'].toString().substring(0, 10)}',
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: Colors.grey,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Out of Stock label
              if (remainingStock <= 0)
                const Text(
                  "Out of Stock",
                  style: TextStyle(
                    color: Colors.redAccent,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
              const SizedBox(height: 20),

              // Add to Cart Button with Animation
              GestureDetector(
                onTap: remainingStock <= 0
                    ? null
                    : () {
                        addItemToCart(context, int.parse(widget.product));
                      },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeInOut,
                  width: 220,
                  height: 55,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(30),
                    gradient: LinearGradient(
                      colors: remainingStock <= 0
                          ? [Colors.grey, Colors.grey]
                          : [Color(0xFFFFA726), Color(0xFFFF7043)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.orangeAccent.withOpacity(0.3),
                        blurRadius: 10,
                        spreadRadius: 2,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      remainingStock <= 0 ? 'OUT OF STOCK' : 'ADD TO CART',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                        color: remainingStock <= 0 ? Colors.white70 : Colors.black,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}