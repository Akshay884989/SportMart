import 'package:admin/components/formvalidator.dart';
import 'package:admin/main.dart';
import 'package:flutter/material.dart';

class Subcategory extends StatefulWidget {
  const Subcategory({super.key});

  @override
  State<Subcategory> createState() => _SubcategoryState();
}

class _SubcategoryState extends State<Subcategory> {
  final formKey = GlobalKey<FormState>();
  final TextEditingController subcat = TextEditingController();
  List<Map<String, dynamic>> listcat = [];
  List<Map<String, dynamic>> sublist = [];
  bool isLoading = false;
  String? selectedcat;
  int edit = 0;

  @override
  void initState() {
    super.initState();
    fetchdata();
    fetchcat();
  }

  Future<void> insert() async {
    if (!formKey.currentState!.validate() || selectedcat == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please provide a subcategory name and select a category"),
          backgroundColor: Color(0xFFDC3545),
        ),
      );
      return;
    }
    try {
      await supabase.from('tbl_subcategory').insert({
        'subcategory_name': subcat.text,
        'category_id': int.parse(selectedcat!),
      });
      subcat.clear();
      setState(() {
        selectedcat = null;
      });
      fetchdata();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Subcategory added successfully"),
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

  Future<void> fetchcat() async {
    try {
      final response = await supabase.from('tbl_category').select();
      setState(() {
        listcat = response;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to load categories: $e"),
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
      final response = await supabase
          .from('tbl_subcategory')
          .select('*, tbl_category(category_name)')
          .order('id', ascending: true);
      setState(() {
        sublist = response;
        isLoading = false;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Failed to load subcategories: $e"),
          backgroundColor: const Color(0xFFDC3545),
        ),
      );
    }
  }

  Future<void> delete(int id) async {
    try {
      await supabase.from("tbl_subcategory").delete().eq('id', id);
      fetchdata();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Subcategory deleted successfully"),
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
    if (!formKey.currentState!.validate() || selectedcat == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please provide a subcategory name and select a category"),
          backgroundColor: Color(0xFFDC3545),
        ),
      );
      return;
    }
    try {
      await supabase.from('tbl_subcategory').update({
        'subcategory_name': subcat.text,
        'category_id': int.parse(selectedcat!),
      }).eq('id', edit);
      subcat.clear();
      setState(() {
        selectedcat = null;
        edit = 0;
      });
      fetchdata();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Subcategory updated successfully"),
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
                  edit == 0 ? "Add Subcategory" : "Edit Subcategory",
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
                        controller: subcat,
                        validator: (value) => FormValidation.validateDataCustom(
                          value,
                          'Please enter a subcategory name',
                        ),
                        style: const TextStyle(color: textColor),
                        decoration: InputDecoration(
                          labelText: "Subcategory Name",
                          labelStyle: const TextStyle(color: secondaryTextColor),
                          hintText: "Enter subcategory name",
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
                      child: DropdownButtonFormField<String>(
                        value: selectedcat,
                        validator: (value) =>
                            value == null ? 'Please select a category' : null,
                        decoration: InputDecoration(
                          labelText: "Category",
                          labelStyle: const TextStyle(color: secondaryTextColor),
                          hintText: "Select a category",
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
                        dropdownColor: cardColor,
                        items: listcat.map((category) {
                          return DropdownMenuItem<String>(
                            value: category['id'].toString(),
                            child: Text(
                              category['category_name'],
                              style: const TextStyle(color: textColor),
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            selectedcat = value;
                          });
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        if (formKey.currentState!.validate()) {
                          if (edit == 0) {
                            insert();
                          } else {
                            update();
                          }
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
                            subcat.clear();
                            selectedcat = null;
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
        // Subcategory List Section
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
                        "Subcategory List",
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
                      itemCount: sublist.length,
                      itemBuilder: (context, index) {
                        final sub = sublist[index];
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 24,
                            vertical: 8,
                          ),
                          title: Text(
                            sub['subcategory_name'],
                            style: const TextStyle(
                              fontSize: 16,
                              color: textColor,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          subtitle: Text(
                            sub['tbl_category']?['category_name'] ?? 'Unknown',
                            style: const TextStyle(
                              fontSize: 14,
                              color: secondaryTextColor,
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
                                    subcat.text = sub['subcategory_name'];
                                    selectedcat = sub['category_id'].toString();
                                    edit = sub['id'];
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
                                        "Are you sure you want to delete ${sub['subcategory_name']}?",
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Navigator.pop(context),
                                          child: const Text("Cancel"),
                                        ),
                                        TextButton(
                                          onPressed: () {
                                            delete(sub['id']);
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
                    if (sublist.isEmpty && !isLoading)
                      const Padding(
                        padding: EdgeInsets.all(24),
                        child: Center(
                          child: Text(
                            "No subcategories found",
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