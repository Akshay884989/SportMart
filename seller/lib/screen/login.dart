import 'package:flutter/material.dart';
import 'package:seller/formvalidation/validation.dart';
import 'package:seller/main.dart';
import 'package:seller/screen/homepage.dart';
import 'package:seller/screen/registration.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final TextEditingController _email = TextEditingController();
  final TextEditingController _pass = TextEditingController();
  bool _isObscure = true;

  void signin() async {
    try {
      String email = _email.text;
      String pass = _pass.text;
      final AuthResponse res = await supabase.auth.signInWithPassword(
        email: email,
        password: pass,
      );
      final User? user = res.user;
      if (user != null) {
        final seller =
            await supabase
                .from('tbl_seller')
                .select()
                .eq('id', user.id)
                .single();
        if (seller.isNotEmpty) {
          if (seller['seller_status'] == 0) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Account Verification Pending")),
            );
          } else if (seller['seller_status'] == 1) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const Homepage()),
            );
          } else if (seller['seller_status'] == 2) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Account Verification Failed")),
            );
          }
        } else {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text("Account not found")));
        }
      }

      print("Sign-in Success");
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Error")));
      print("Error: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black, // Dark background
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            width: 600, // Set a fixed width for better web layout
            padding: EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Color(0xFF0D1B2A), // Dark navy blue
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.5),
                  blurRadius: 15,
                  offset: Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Logo (if you have one, or you can add here)
                SizedBox(height: 16),

                // Title
                Text(
                  'SELLER LOGIN',
                  style: TextStyle(
                    color: Colors.yellow,
                    fontSize: 32, // Larger font for web
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 24),

                // Email Field
                TextFormField(
                  controller: _email,
                  validator: (value) => FormValidation.validateEmail(value),
                  keyboardType: TextInputType.emailAddress,
                  style: TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.black12,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    hintText: 'Enter your email',
                    hintStyle: TextStyle(color: Colors.white54),
                    prefixIcon: Icon(
                      Icons.email_outlined,
                      color: Colors.white54,
                    ),
                  ),
                ),
                SizedBox(height: 16),

                // Password Field
                TextFormField(
                  validator: (value) => FormValidation.validatePassword(value),
                  controller: _pass,
                  obscureText: _isObscure,
                  style: TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: Colors.black12,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                    hintText: 'Enter your password',
                    hintStyle: TextStyle(color: Colors.white54),
                    prefixIcon: Icon(Icons.lock_outline, color: Colors.white54),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _isObscure ? Icons.visibility_off : Icons.visibility,
                        color: Colors.white54,
                      ),
                      onPressed: () {
                        setState(() {
                          _isObscure = !_isObscure;
                        });
                      },
                    ),
                  ),
                ),
                SizedBox(height: 24),

                // Login Button
                ElevatedButton(
                  onPressed: () {
                    signin();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF1B6CA8), // Button color
                    padding: EdgeInsets.symmetric(vertical: 16, horizontal: 64),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    'Login',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                SizedBox(height: 16),

                // Forgot Password Link
                // GestureDetector(
                //   onTap: () {
                //     // Navigate to the forgot password screen
                //   },
                //   child: Text(
                //     'Forgot Password?',
                //     style: TextStyle(
                //       color: Colors.white70,
                //       decoration: TextDecoration.underline,
                //     ),
                //   ),
                // ),
                SizedBox(height: 16),

                // Sign Up / Contact Support
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Don't have an account? ",
                      style: TextStyle(color: Colors.white),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => Registrationpage(),
                          ),
                        );
                      },
                      child: Text(
                        "Sign up",
                        style: TextStyle(color: Colors.yellow),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 24),

                // Support Info (if needed)
              ],
            ),
          ),
        ),
      ),
    );
  }
}
