import 'package:admin/components/formvalidator.dart';
import 'package:admin/main.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class Category extends StatefulWidget {
  const Category({super.key});

  @override
  State<Category> createState() => _CategoryState();
}

class _CategoryState extends State<Category> {
  final formKey = GlobalKey<FormState>();
  final TextEditingController cat = TextEditingController();
  final TextEditingController photoController = TextEditingController();
  PlatformFile? photo;
  List<Map<String, dynamic>> fetchcat = [];
  bool isLoading = false;
  int edit = 0;

  @override
  void initState() {
    super.initState();
    fetchdata();
  }

  Future<void> handleImagePick() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      allowMultiple: false,
      type: FileType.image, // Restrict to images
    );
    if (result != null) {
      setState(() {
        photo = result.files.first;
        photoController.text = result.files.first.name;
      });
    }
  }

  Future<String?> photoUpload() async {
    if (photo == null) return null;
    try {
      final bucketName = 'photo';
      String formattedDate = DateFormat('dd-MM-yyyy-HH-mm').format(DateTime.now());
      final filePath = "$formattedDate-${photo!.name}";
      await supabase.storage.from(bucketName).uploadBinary(
            filePath,
            photo!.bytes!,
          );
      final publicUrl = supabase.storage.from(bucketName).getPublicUrl(filePath);
      return publicUrl;
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to upload image: $e"),
          backgroundColor: const Color(0xFFDC3545),
        ),
      );
      return null;
    }
  }

  Future<void> insert() async {
    if (!formKey.currentState!.validate() || photo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please provide a category name and image"),
          backgroundColor: Color(0xFFDC3545),
        ),
      );
      return;
    }
    try {
      String? photoUrl = await photoUpload();
      if (photoUrl == null) return;
      await supabase.from('tbl_category').insert({
        'category_name': cat.text,
        'category_image': photoUrl,
      });
      cat.clear();
      photoController.clear();
      setState(() {
        photo = null;
      });
      fetchdata();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Category added successfully"),
          backgroundColor: Color(0xFF28A745),
          duration: Duration(seconds: 2),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error: $e"),
          backgroundColor: const Color(0xFFDC3545),
        ),
      );
    }
  }

  Future<void> fetchdata() async {
    try {
      setState(() {
        isLoading = true;
      });
      final response = await supabase.from('tbl_category').select();
      setState(() {
        fetchcat = response;
        isLoading = false;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Failed to load categories"),
          backgroundColor: Color(0xFFDC3545),
        ),
      );
    }
  }

  Future<void> delete(int id) async {
    try {
      await supabase.from("tbl_category").delete().eq('id', id);
      fetchdata();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Category deleted successfully"),
          backgroundColor: Color(0xFF28A745),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error: $e"),
          backgroundColor: const Color(0xFFDC3545),
        ),
      );
    }
  }

  Future<void> update() async {
    if (!formKey.currentState!.validate()) return;
    try {
      final updates = {"category_name": cat.text};
      if (photo != null) {
        String? photoUrl = await photoUpload();
        if (photoUrl != null) updates['category_image'] = photoUrl;
      }
      await supabase.from('tbl_category').update(updates).eq("id", edit);
      cat.clear();
      photoController.clear();
      setState(() {
        edit = 0;
        photo = null;
      });
      fetchdata();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Category updated successfully"),
          backgroundColor: Color(0xFF28A745),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Error: $e"),
          backgroundColor: const Color(0xFFDC3545),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF007BFF);
    const cardColor = Colors.white;
    const textColor = Color(0xFF2D3748);
    const secondaryTextColor = Color(0xFF6B7280);

    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        // Form Section
        Container(
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                spreadRadius: 2,
              ),
            ],
          ),
          padding: const EdgeInsets.all(24),
          child: Form(
            key: formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  edit == 0 ? "Add Category" : "Edit Category",
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    color: textColor,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: cat,
                        validator: (value) => FormValidation.validateDataCustom(
                          value,
                          'Please enter a category name',
                        ),
                        style: const TextStyle(color: textColor),
                        decoration: InputDecoration(
                          labelText: "Category Name",
                          labelStyle: const TextStyle(color: secondaryTextColor),
                          hintText: "Enter category name",
                          hintStyle: const TextStyle(color: Colors.grey),
                          filled: true,
                          fillColor: Colors.grey[50],
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: Colors.grey[300]!),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: Colors.grey[300]!),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: primaryColor, width: 2),
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextFormField(
                        controller: photoController,
                        readOnly: true,
                        onTap: handleImagePick,
                        style: const TextStyle(color: textColor),
                        decoration: InputDecoration(
                          labelText: "Category Image",
                          labelStyle: const TextStyle(color: secondaryTextColor),
                          hintText: "Select an image",
                          hintStyle: const TextStyle(color: Colors.grey),
                          filled: true,
                          fillColor: Colors.grey[50],
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: Colors.grey[300]!),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(color: Colors.grey[300]!),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(color: primaryColor, width: 2),
                          ),
                          suffixIcon: Icon(
                            Icons.upload_file,
                            color: secondaryTextColor,
                          ),
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 14,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        if (edit == 0) {
                          insert();
                        } else {
                          update();
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        elevation: 0,
                      ),
                      child: Text(
                        edit == 0 ? "Add" : "Update",
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (edit != 0) ...[
                      const SizedBox(width: 8),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            cat.clear();
                            photoController.clear();
                            photo = null;
                            edit = 0;
                          });
                        },
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.grey[600],
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                        ),
                        child: const Text(
                          "Cancel",
                          style: TextStyle(fontSize: 16),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        // Category List Section
        Container(
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 10,
                spreadRadius: 2,
              ),
            ],
          ),
          child: isLoading
              ? const Padding(
                  padding: EdgeInsets.all(32),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: primaryColor,
                    ),
                  ),
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                      child: Text(
                        "Category List",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: textColor,
                        ),
                      ),
                    ),
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      separatorBuilder: (context, index) => Divider(
                        height: 1,
                        color: Colors.grey[200],
                      ),
                      itemCount: fetchcat.length,
                      itemBuilder: (context, index) {
                        final category = fetchcat[index];
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 8,
                          ),
                          leading: CircleAvatar(
                            radius: 24,
                            backgroundColor: Colors.grey[200],
                            backgroundImage: category['category_image'] != null
                                ? NetworkImage(category['category_image'])
                                : null,
                            child: category['category_image'] == null
                                ? const Icon(
                                    Icons.image_not_supported,
                                    color: Colors.grey,
                                  )
                                : null,
                          ),
                          title: Text(
                            category['category_name'],
                            style: const TextStyle(
                              fontSize: 16,
                              color: textColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(
                                  Icons.edit_outlined,
                                  color: Color(0xFFFFC107),
                                  size: 22,
                                ),
                                tooltip: "Edit",
                                onPressed: () {
                                  setState(() {
                                    cat.text = category['category_name'];
                                    photoController.text = '';
                                    photo = null;
                                    edit = category['id'];
                                  });
                                },
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: Color(0xFFDC3545),
                                  size: 22,
                                ),
                                tooltip: "Delete",
                                onPressed: () {
                                  showDialog(
                                    context: context,
                                    builder: (context) => AlertDialog(
                                      title: const Text("Confirm Delete"),
                                      content: Text(
                                        "Are you sure you want to delete ${category['category_name']}?",
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Navigator.pop(context),
                                          child: const Text("Cancel"),
                                        ),
                                        TextButton(
                                          onPressed: () {
                                            delete(category['id']);
                                            Navigator.pop(context);
                                          },
                                          child: const Text(
                                            "Delete",
                                            style: TextStyle(color: Color(0xFFDC3545)),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                    if (fetchcat.isEmpty && !isLoading)
                      const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(
                          child: Text(
                            "No categories found",
                            style: TextStyle(
                              fontSize: 16,
                              color: secondaryTextColor,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
        ),
      ],
    );
  }
}