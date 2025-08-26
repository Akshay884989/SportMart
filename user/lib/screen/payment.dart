import 'package:flutter/material.dart';
import 'package:flutter_credit_card/flutter_credit_card.dart';
import 'package:user/main.dart';
import 'package:user/screen/paymentsuccess.dart';

class PaymentGatewayScreen extends StatefulWidget {
  final int id;
  final int amt;
  const PaymentGatewayScreen({super.key, required this.id, required this.amt});

  @override
  _PaymentGatewayScreenState createState() => _PaymentGatewayScreenState();
}

class _PaymentGatewayScreenState extends State<PaymentGatewayScreen> {
  
  Future<void> checkout() async {
    try {
      await supabase
          .from('tbl_cart')
          .update({'cart_status': 1}).eq('booking_id', widget.id);
      await supabase
          .from('tbl_booking')
          .update({'booking_status': 1, 'booking_amount': widget.amt}).eq('id', widget.id);
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => PaymentSuccessPage(),));
    } catch (e) {
      print(e);
    }
  }

  String cardNumber = '';
  String expiryDate = '';
  String cardHolderName = '';
  String cvvCode = '';
  bool isCvvFocused = false;
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  // New color scheme - Blue theme
  final Color primaryColor = Color(0xFF1565C0); // Deep Blue
  final Color secondaryColor = Color(0xFF64B5F6); // Light Blue
  final Color accentColor = Color(0xFFFFFFFF); // White
  final Color backgroundColor = Color(0xFFE3F2FD); // Very Light Blue

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        
        title: Text(
          'Payment Gateway',
          style: TextStyle(
            color: accentColor,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.black,
        elevation: 0,
        centerTitle: true,
        iconTheme: IconThemeData(color: accentColor),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [backgroundColor, Colors.white],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  'Enter Your Card Details',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                  ),
                ),
              ),
              CreditCardWidget(
                cardNumber: cardNumber,
                expiryDate: expiryDate,
                cardHolderName: cardHolderName,
                cvvCode: cvvCode,
                showBackView: isCvvFocused,
                onCreditCardWidgetChange: (creditCardBrand) {},
                isHolderNameVisible: true,
                enableFloatingCard: true,
                cardBgColor: const Color.fromARGB(255, 87, 86, 86),
                textStyle: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
                animationDuration: Duration(milliseconds: 500),
              ),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.2),
                        spreadRadius: 1,
                        blurRadius: 10,
                        offset: Offset(0, -5),
                      ),
                    ],
                  ),
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        children: [
                          CreditCardForm(
                            cardNumber: cardNumber,
                            expiryDate: expiryDate,
                            cardHolderName: cardHolderName,
                            cvvCode: cvvCode,
                            isHolderNameVisible: true,
                            onCreditCardModelChange: (creditCardModel) {
                              setState(() {
                                cardNumber = creditCardModel.cardNumber;
                                expiryDate = creditCardModel.expiryDate;
                                cardHolderName = creditCardModel.cardHolderName;
                                cvvCode = creditCardModel.cvvCode;
                                isCvvFocused = creditCardModel.isCvvFocused;
                              });
                            },
                            formKey: formKey,
                            cardNumberValidator: (String? value) {
                              if (value == null || value.isEmpty) {
                                return 'This field is required';
                              }
                              if (value.length != 19) {
                                return 'Invalid card number';
                              }
                              return null;
                            },
                            expiryDateValidator: (String? value) {
                              if (value == null || value.isEmpty) {
                                return 'This field is required';
                              }

                              // Check if the input matches the MM/YY format
                              if (!RegExp(r'^\d{2}/\d{2}$').hasMatch(value)) {
                                return 'Invalid expiry date format';
                              }

                              // Split the input into month and year
                              final List<String> parts = value.split('/');
                              final int month = int.tryParse(parts[0]) ?? 0;
                              final int year = int.tryParse(parts[1]) ?? 0;

                              // Get the current date
                              final DateTime now = DateTime.now();
                              final int currentYear =
                                  now.year % 100; // Get last two digits of the year
                              final int currentMonth = now.month;

                              // Validate the month and year
                              if (month < 1 || month > 12) {
                                return 'Invalid month';
                              }

                              // Check if the year is in the past
                              if (year < currentYear ||
                                  (year == currentYear && month < currentMonth)) {
                                return 'Card has expired';
                              }

                              return null; // Valid expiry date
                            },
                            cvvValidator: (String? value) {
                              if (value == null || value.isEmpty) {
                                return 'This field is required';
                              }
                              if (value.length < 3) {
                                return 'Invalid CVV';
                              }
                              return null;
                            },
                            cardHolderValidator: (String? value) {
                              if (value == null || value.isEmpty) {
                                return 'This field is required';
                              }
                              if (!RegExp(r'^[a-zA-Z ]+$').hasMatch(value)) {
                                return 'Invalid cardholder name';
                              }
                              return null;
                            },
                           
                          ),
                          SizedBox(height: 30),
                          Container(
                            width: double.infinity,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryColor,
                                foregroundColor: Colors.white,
                                padding: EdgeInsets.symmetric(vertical: 16),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                elevation: 2,
                              ),
                              onPressed: () {
                                if (formKey.currentState!.validate()) {
                                  checkout();
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Please fill in all fields correctly!'),
                                      backgroundColor: Colors.red[400],
                                      behavior: SnackBarBehavior.floating,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                  );
                                }
                              },
                              child: Text(
                                'Pay Now',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 20),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.lock, color: primaryColor, size: 16),
                              SizedBox(width: 8),
                              Text(
                                'Secure Payment',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ],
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