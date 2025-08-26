import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:seller/main.dart';
import 'package:seller/screen/productdetails.dart';

class Addproduct extends StatefulWidget {
  const Addproduct({super.key});

  @override
  State<Addproduct> createState() => _AddproductState();
}

class _AddproductState extends State<Addproduct> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController photoController = TextEditingController();
  final TextEditingController detailsController = TextEditingController();
  final TextEditingController priceController = TextEditingController();

  PlatformFile? photo;
  String? selectedcat;
  String? selectedbrand;
  String? selectedsub;
  bool isLoading = true;

  List<Map<String, dynamic>> brandlist = [];
  List<Map<String, dynamic>> catlist = [];
  List<Map<String, dynamic>> sublist = [];
  List<Map<String, dynamic>> _products = [];

  Future<void> handleImagePick() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      allowMultiple: false,
      type: FileType.image,
    );
    if (result != null) {
      setState(() {
        photo = result.files.first;
        photoController.text = result.files.first.name;
      });
    }
  }

  Future<String?> photoUpload() async {
    try {
      final bucketName = 'photo';
      String formattedDate = DateFormat(
        'dd-MM-yyyy-HH-mm',
      ).format(DateTime.now());
      final filePath = "$formattedDate-${photo!.name}";
      await supabase.storage
          .from(bucketName)
          .uploadBinary(filePath, photo!.bytes!);
      return supabase.storage.from(bucketName).getPublicUrl(filePath);
    } catch (e) {
      print("Error photo upload: $e");
      return null;
    }
  }

  @override
  void initState() {
    super.initState();
    fetchbrand();
    fetchcat();
    fetchProduct();
  }

  Future<void> fetchbrand() async {
    try {
      final response = await supabase.from('tbl_brand').select();
      setState(() => brandlist = response);
    } catch (e) {
      print('Error: $e');
    }
  }

  Future<void> fetchsub(String selectedcat) async {
    try {
      final response = await supabase
          .from('tbl_subcategory')
          .select()
          .eq('category_id', selectedcat);
      setState(() => sublist = response);
    } catch (e) {
      print('Error: $e');
    }
  }

  Future<void> fetchcat() async {
    try {
      final response = await supabase.from('tbl_category').select();
      setState(() => catlist = response);
    } catch (e) {
      print('Error: $e');
    }
  }

  Future<void> insert() async {
    try {
      String? photoUrl = await photoUpload();
       String uid = supabase.auth.currentUser!.id;
      await supabase.from('tbl_product').insert({
        'seller_id': uid,
        'product_name': nameController.text,
        'product_details': detailsController.text,
        'product_price': priceController.text,
        'brand_id': selectedbrand,
        'product_photo': photoUrl,
        'subcategory_id': selectedsub,
      });
      fetchProduct();
      nameController.clear();
      photoController.clear();
      detailsController.clear();
      catlist.clear();
      sublist.clear();
      brandlist.clear();
      priceController.clear();
      photoController.clear();
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Equipment Added Successfully')));
      
    } catch (e) {
      print('Data inserted error $e');
    }
  }

  Future<void> fetchProduct() async {
    try {
      setState(() => isLoading = true);
      final response = await supabase.from('tbl_product').select().eq(
        'seller_id',
        supabase.auth.currentUser!.id,
      );
      setState(() {
        _products = response;
        isLoading = false;
      });
    } catch (e) {
      print('Error fetching product: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.grey[900]!, Colors.black],
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.grey[850],
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 10,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Text(
                  //   'Add Sports Equipment',
                  //   style: TextStyle(
                  //     color: Colors.white,
                  //     fontSize: 24,
                  //     fontWeight: FontWeight.bold,
                  //   ),
                  // ),
                  Icon(Icons.sports_soccer, color: Colors.redAccent, size: 30),
                ],
              ),
            ),
            SizedBox(height: 20),

            // Form Section
            Flexible(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    // Input Card
                    Container(
                      padding: EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.grey[850],
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 10,
                            offset: Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          _buildTextField(
                            nameController,
                            'Equipment Name',
                            Icons.sports_soccer_rounded,
                          ),
                          SizedBox(height: 15),
                          _buildTextField(
                            photoController,
                            'Upload Photo',
                            Icons.image,
                            onTap: handleImagePick,
                            readOnly: true,
                          ),
                          SizedBox(height: 15),
                          Row(
                            children: [
                              Expanded(
                                child: _buildDropdown(
                                  'Brand',
                                  brandlist,
                                  selectedbrand,
                                  (val) => selectedbrand = val,
                                ),
                              ),
                              SizedBox(width: 15),
                              Expanded(
                                child: _buildDropdown(
                                  'Category',
                                  catlist,
                                  selectedcat,
                                  (val) {
                                    setState(() {
                                      selectedcat = val;
                                      selectedsub =
                                          null; // Reset selected subcategory
                                      sublist = [];
                                    });
                                    fetchsub(val.toString());
                                  },
                                ),
                              ),

                              SizedBox(width: 15),

                              Expanded(
                                child: _buildDropdown(
                                  'Subcategory',
                                  sublist,
                                  selectedsub,
                                  (val) {
                                    setState(() {
                                      selectedsub = val;
                                    });
                                  },
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 15),
                          _buildTextField(
                            detailsController,
                            'Details',
                            Icons.description,
                            maxLines: 3,
                          ),
                          SizedBox(height: 15),
                          _buildTextField(
                            priceController,
                            'Price (₹)',
                            Icons.currency_rupee,
                            keyboardType: TextInputType.number,
                          ),
                          SizedBox(height: 20),
                          ElevatedButton(
                            onPressed: insert,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.redAccent,
                              padding: EdgeInsets.symmetric(
                                horizontal: 40,
                                vertical: 15,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            child: Text(
                              'Add Equipment',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: 20),

                    // Products Grid
                    if (isLoading)
                      CircularProgressIndicator(color: Colors.redAccent)
                    else if (_products.isEmpty)
                      Text(
                        'No equipment added yet',
                        style: TextStyle(color: Colors.grey[400]),
                      )
                    else
                      GridView.builder(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount:
                              MediaQuery.of(context).size.width > 1400 ? 5 : 9,
                          childAspectRatio: 1.2 ,
                          crossAxisSpacing: 15,
                          mainAxisSpacing: 15,
                        ),
                        itemCount: _products.length,
                        itemBuilder:
                            (context, index) =>
                                _buildProductCard(_products[index]),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String hint,
    IconData icon, {
    bool readOnly = false,
    int maxLines = 1,
    VoidCallback? onTap,
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      readOnly: readOnly,
      maxLines: maxLines,
      keyboardType: keyboardType,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.grey[400], fontWeight: FontWeight.w500),
        prefixIcon: Icon(icon, color: Colors.redAccent),
        filled: true,
        fillColor: Colors.grey[900],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.redAccent, width: 2),
        ),
        contentPadding: EdgeInsets.symmetric(vertical: 18, horizontal: 16),
      ),
      onTap: onTap,
    );
  }

  Widget _buildDropdown(
    String label,
    List<Map<String, dynamic>> items,
    String? selectedValue,
    Function(String?) onChanged,
  ) {
    return DropdownButtonFormField<String>(
      value: selectedValue,
      dropdownColor: Colors.grey[900],
      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        filled: true,
        fillColor: Colors.grey[900],
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.redAccent, width: 2),
        ),
        contentPadding: EdgeInsets.symmetric(vertical: 18, horizontal: 16),
      ),
      items: items
          .map(
            (item) => DropdownMenuItem(
              value: item['id'].toString(),
              child: Text(
                item[label.toLowerCase() + '_name'],
                style: const TextStyle(color: Colors.white),
              ),
            ),
          )
          .toList(),
      onChanged: (value) => setState(() => onChanged(value)),
    );
  }

  Widget _buildProductCard(Map<String, dynamic> product) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => Details(product: product['id'].toString()),
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey[850],
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.18),
              blurRadius: 8,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
              child: Image.network(
                product['product_photo'],
                height: 140,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    Container(height: 140, color: Colors.grey[700]),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product['product_name'],
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '\₹${product['product_price']}',
                    style: const TextStyle(
                      color: Colors.redAccent,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
