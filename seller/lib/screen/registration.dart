import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:seller/formvalidation/validation.dart';
import 'package:seller/main.dart';
import 'package:seller/screen/login.dart';

class Registrationpage extends StatefulWidget {
  const Registrationpage({super.key});

  @override
  State<Registrationpage> createState() => _RegistrationpageState();
}

class _RegistrationpageState extends State<Registrationpage> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController contactController = TextEditingController();
  final TextEditingController addressController = TextEditingController();
  final TextEditingController photoController = TextEditingController();
  final TextEditingController proofController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController conpasswordController = TextEditingController();

  bool _isPasswordObscure = true;
  bool _isConfirmPasswordObscure = true;

  PlatformFile? photo;
  PlatformFile? proof;

  // Handle File Upload Process
  Future<void> handleImagePick() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      allowMultiple: false, // Only single file upload
    );
    if (result != null) {
      setState(() {
        photo = result.files.first;
        photoController.text = result.files.first.name;
      });
    }
  }

  Future<void> handleProofPick() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      allowMultiple: false, // Only single file upload
    );
    if (result != null) {
      setState(() {
        proof = result.files.first;
        proofController.text = result.files.first.name;
      });
    }
  }

  Future<String?> photoUpload() async {
    try {
      final bucketName = 'photo'; // Replace with your bucket name
      String formattedDate = DateFormat(
        'dd-MM-yyyy-HH-mm',
      ).format(DateTime.now());
      final filePath = "$formattedDate-${photo!.name}";
      await supabase.storage
          .from(bucketName)
          .uploadBinary(
            filePath,
            photo!.bytes!, // Use file.bytes for Flutter Web
          );
      final publicUrl = supabase.storage
          .from(bucketName)
          .getPublicUrl(filePath);
      return publicUrl;
    } catch (e) {
      print("Error photo upload: $e");
      return null;
    }
  }

  Future<String?> proofUpload() async {
    try {
      final bucketName = 'photo'; // Replace with your bucket name
      String formattedDate = DateFormat(
        'dd-MM-yyyy-HH-mm',
      ).format(DateTime.now());
      final filePath = "$formattedDate-${proof!.name}";
      await supabase.storage
          .from(bucketName)
          .uploadBinary(
            filePath,
            proof!.bytes!, // Use file.bytes for Flutter Web
          );
      final publicUrl = supabase.storage
          .from(bucketName)
          .getPublicUrl(filePath);
      return publicUrl;
    } catch (e) {
      print("Error photo upload: $e");
      return null;
    }
  }

  List<Map<String, dynamic>> placelist = [];
  List<Map<String, dynamic>> districtlist = [];

  @override
  void initState() {
    super.initState();
    fetchdistrict();
  }

  Future<void> fetchplace(String id) async {
    try {
      final respose = await supabase
          .from('tbl_place')
          .select()
          .eq('district_id', id);
      setState(() {
        placelist = respose;
      });
    } catch (e) {
      print('error $e');
    }
  }

  Future<void> fetchdistrict() async {
    try {
      final response = await supabase.from('tbl_district').select();
      setState(() {
        districtlist = response;
      });
    } catch (e) {
      print('Error: $e');
    }
  }

  String? selectedplace;
  String? selecteddist;

  Future<void> insert(String uid, int status) async {
    try {
      String? photo = await photoUpload();
      String? proof = await proofUpload();
      await supabase.from('tbl_seller').insert([
        {
          'id': uid,
          'seller_name': nameController.text,
          'seller_email': emailController.text,
          'seller_contact': contactController.text,
          'seller_address': addressController.text,
          'seller_photo': photo,
          'seller_proof': proof,
          'seller_password': passwordController.text,
          'place_id': selectedplace,
        },
      ]);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data inserted successfully')),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => Login()),
      );
    } catch (e) {
      print('Error: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Data inserted failed')));
    }
  }

  Future<void> reg(String id, int status) async {
    try {
      final Authentication = await supabase.auth.signUp(
        email: emailController.text,
        password: passwordController.text,
      );

      if (status == 2)
        await supabase
            .from('tbl_seller')
            .update({'seller_status': 2})
            .eq('id', Authentication.user!.id);
      String uid = Authentication.user!.id;
      insert(uid, status);
    } catch (e) {
      print('Error: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Data inserted failed $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Gradient background
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF0F2027), // Deep dark blue
                  Color(0xFF203A43), // Blue-green shade
                  Color(0xFF2C5364), // Cyan-blue shade
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
          // Glassmorphic Overlay
          Center(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 32),
              child: Container(
                width: 600,
                padding: EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white.withOpacity(0.3)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 20,
                      spreadRadius: 1,
                      offset: Offset(0, 10),
                    ),
                  ],
                ),

                child: Column(
                  mainAxisSize: MainAxisSize.min,

                  children: [
                    Text(
                      'SELLER REGISTRATION',
                      style: TextStyle(color: Colors.white, fontSize: 22),
                    ),
                    SizedBox(height: 20),
                    TextFormField(
                      validator: (value) => FormValidation.validateName(value),
                      style: TextStyle(color: Colors.white),
                      controller: nameController,
                      decoration: InputDecoration(
                        fillColor: Colors.transparent,
                        filled: true,
                        border: OutlineInputBorder(),
                        hintText: 'Enter your name',
                        hintStyle: TextStyle(color: Colors.white),
                        suffixIcon: Icon(Icons.person, color: Colors.white),
                      ),
                    ),
                    SizedBox(height: 20),
                    TextFormField(
                      validator: (value) => FormValidation.validateEmail(value),
                      style: TextStyle(color: Colors.white),
                      controller: emailController,
                      decoration: InputDecoration(
                        fillColor: Colors.transparent,
                        filled: true,
                        border: OutlineInputBorder(),
                        hintText: 'Enter your email',
                        hintStyle: TextStyle(color: Colors.white),
                        suffixIcon: Icon(
                          Icons.mark_email_unread_outlined,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    SizedBox(height: 20),
                    TextFormField(
                      validator: (value) => FormValidation.validateContact(value),
                      style: TextStyle(color: Colors.white),
                      controller: contactController,
                      decoration: InputDecoration(
                        fillColor: Colors.transparent,
                        filled: true,
                        border: OutlineInputBorder(),
                        hintText: 'Enter your contact',
                        hintStyle: TextStyle(color: Colors.white),
                        suffixIcon: Icon(
                          Icons.contact_mail_outlined,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    SizedBox(height: 20),
                    TextFormField(
                      validator: (value) => FormValidation.validateAddress(value),
                      style: TextStyle(color: Colors.white),
                      controller: addressController,
                      decoration: InputDecoration(
                        fillColor: Colors.transparent,
                        filled: true,
                        border: OutlineInputBorder(),
                        hintText: 'Enter your address',
                        hintStyle: TextStyle(color: Colors.white),
                        suffixIcon: Icon(
                          Icons.location_city,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    SizedBox(height: 20),
                    DropdownButtonFormField(
                      style: TextStyle(color: Colors.white),
                      dropdownColor: Colors.black,
                      decoration: InputDecoration(
                        hintText: 'Enter the District',
                        hintStyle: TextStyle(color: Colors.white),
                        label: Text(
                          'District',
                          style: TextStyle(color: Colors.white),
                        ),
                        labelStyle: TextStyle(color: Colors.white),
                        border: UnderlineInputBorder(),
                        fillColor: Colors.transparent,
                        filled: true,
                      ),
                      value: selecteddist,
                      items:
                          districtlist.map((district) {
                            return DropdownMenuItem(
                              value: district['id'].toString(),
                              child: Text(
                                district['district_name'],
                                style: TextStyle(color: Colors.white),
                              ),
                            );
                          }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selecteddist = value!;
                        });
                        fetchplace(value!);
                      },
                    ),
                    SizedBox(height: 20),
                    DropdownButtonFormField(
                      style: TextStyle(color: Colors.white),
                      dropdownColor: Colors.black,
                      decoration: InputDecoration(
                        hintText: 'Enter the Place',
                        hintStyle: TextStyle(color: Colors.white),
                        label: Text(
                          'Place',
                          style: TextStyle(color: Colors.white),
                        ),
                        border: UnderlineInputBorder(),
                        fillColor: Colors.transparent,
                        filled: true,
                      ),
                      value: selectedplace,
                      items:
                          placelist.map((place) {
                            return DropdownMenuItem(
                              value: place['id'].toString(),
                              child: Text(
                                place['place_name'],
                                style: TextStyle(color: Colors.white),
                              ),
                            );
                          }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedplace = value!;
                        });
                      },
                    ),
                    SizedBox(height: 20),
                    TextFormField(
                      style: TextStyle(color: Colors.white),
                      readOnly: true,
                      onTap: handleImagePick,
                      controller: photoController,
                      decoration: InputDecoration(
                        fillColor: Colors.transparent,
                        filled: true,
                        border: OutlineInputBorder(),
                        focusColor: Colors.white,
                        hintText: 'Enter your photo',
                        hintStyle: TextStyle(color: Colors.white),
                        suffixIcon: Icon(Icons.photo, color: Colors.white),
                      ),
                    ),
                    SizedBox(height: 20),
                    TextFormField(
                      style: TextStyle(color: Colors.white),
                      readOnly: true,
                      onTap: handleProofPick,
                      controller: proofController,
                      decoration: InputDecoration(
                        fillColor: Colors.transparent,
                        filled: true,
                        border: OutlineInputBorder(),
                        hintText: 'Enter your proof',
                        hintStyle: TextStyle(color: Colors.white),
                        suffixIcon: Icon(
                          Icons.photo_album,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    SizedBox(height: 20),
                    TextFormField(
                      style: TextStyle(color: Colors.white),
                      controller: passwordController,
                      validator:
                          (value) => FormValidation.validatePassword(value),
                      obscureText: _isPasswordObscure,
                      decoration: InputDecoration(
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.grey),
                        ),
                        prefixIcon: const Icon(
                          Icons.lock_outline,
                          color: Colors.grey,
                        ),
                        labelText: 'Password',
                        hintText: 'Enter your password',
                        filled: true,
                        fillColor: Colors.transparent,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color.fromARGB(255, 144, 108, 245),
                            width: 2,
                          ),
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _isPasswordObscure
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: Colors.grey,
                          ),
                          onPressed: () {
                            setState(() {
                              _isPasswordObscure = !_isPasswordObscure;
                            });
                          },
                        ),
                      ),
                    ),
                    SizedBox(height: 20),
                    TextFormField(
                      style: TextStyle(color: Colors.white),
                      controller: conpasswordController,
                      validator:
                          (value) => FormValidation.validateConfirmPassword(
                            value,
                            passwordController.text,
                          ),
                      obscureText: _isConfirmPasswordObscure,
                      decoration: InputDecoration(
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(color: Colors.grey),
                        ),
                        prefixIcon: const Icon(
                          Icons.lock_outline,
                          color: Colors.grey,
                        ),
                        labelText: 'Confirm Password',
                        hintText: 'Confirm your password',
                        filled: true,
                        fillColor: Colors.transparent,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color.fromARGB(255, 144, 108, 245),
                            width: 2,
                          ),
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(
                            _isConfirmPasswordObscure
                                ? Icons.visibility_off
                                : Icons.visibility,
                            color: Colors.grey,
                          ),
                          onPressed: () {
                            setState(() {
                              _isConfirmPasswordObscure =
                                  !_isConfirmPasswordObscure;
                            });
                          },
                        ),
                      ),
                    ),
                    SizedBox(height: 40),

                    ElevatedButton(
                      onPressed: () {
                        reg('id', 0);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueAccent,
                        padding: EdgeInsets.symmetric(
                          vertical: 16,
                          horizontal: 80,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: Text(
                        'Register',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
