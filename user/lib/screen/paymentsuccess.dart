import 'dart:async';
import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'package:lottie/lottie.dart';
import 'package:user/screen/homepage.dart';

class PaymentSuccessPage extends StatefulWidget {
  @override
  _PaymentSuccessPageState createState() => _PaymentSuccessPageState();
}

class _PaymentSuccessPageState extends State<PaymentSuccessPage> with SingleTickerProviderStateMixin {
  late ConfettiController _confettiController;
  late AnimationController _animationController;
  late Animation<double> _fadeInAnimation;
  late Timer _timer;
  bool _showContinueButton = false;

  // Color scheme
  final Color primaryColor = Color(0xFF4CAF50);
  final Color accentColor = Color(0xFF2196F3);
  final Color backgroundColor = Color(0xFFF5F9FF);
  final Color textColor = Color(0xFF333333);

  @override
  void initState() {
    super.initState();
    
    // Confetti controller setup
    _confettiController = ConfettiController(duration: const Duration(seconds: 5));
    _confettiController.play();
    
    // Animation controller for fade-in effects
    _animationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 1500),
    );
    
    _fadeInAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Interval(0.3, 1.0, curve: Curves.easeOut),
      ),
    );
    
    _animationController.forward();
    
    // Show continue button after 2 seconds
    Timer(Duration(seconds: 2), () {
      setState(() {
        _showContinueButton = true;
      });
    });
    
    // Auto-navigate after 10 seconds if user doesn't press continue
    _timer = Timer(const Duration(seconds: 10), _navigateToHomepage);
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _animationController.dispose();
    _timer.cancel();
    super.dispose();
  }

  void _navigateToHomepage() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => Homepage()),
      (Route<dynamic> route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [backgroundColor, Colors.white],
          ),
        ),
        child: Stack(
          children: [
            // Confetti Animation
            Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: _confettiController,
                blastDirectionality: BlastDirectionality.explosive,
                particleDrag: 0.05,
                emissionFrequency: 0.05,
                numberOfParticles: 20,
                gravity: 0.1,
                shouldLoop: false,
                colors: [
                  primaryColor,
                  accentColor,
                  Colors.yellow,
                  Colors.purple,
                  Colors.orange,
                ],
              ),
            ),

            // Main Content
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        // Success Animation
                        Container(
                          height: 200,
                          width: 200,
                          child: Lottie.asset(
                            'assets/success.json',
                            repeat: false,
                          ),
                        ),
                        
                        SizedBox(height: 30),
                        
                        // Success Message with Animation
                        FadeTransition(
                          opacity: _fadeInAnimation,
                          child: Column(
                            children: [
                              Text(
                                'Payment Successful!',
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: primaryColor,
                                ),
                              ),
                              
                              SizedBox(height: 16),
                              
                              Container(
                                padding: EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.05),
                                      blurRadius: 15,
                                      offset: Offset(0, 5),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  children: [
                                    _buildInfoRow(
                                      Icons.check_circle_outline,
                                      'Your payment has been processed',
                                    ),
                                    Divider(height: 24),
                                    _buildInfoRow(
                                      Icons.email_outlined,
                                      'Receipt sent to your email',
                                    ),
                                    Divider(height: 24),
                                    _buildInfoRow(
                                      Icons.access_time,
                                      'Transaction ID: #${DateTime.now().millisecondsSinceEpoch.toString().substring(5, 13)}',
                                    ),
                                  ],
                                ),
                              ),
                              
                              SizedBox(height: 40),
                              
                              // Continue Button with Animation
                              AnimatedOpacity(
                                opacity: _showContinueButton ? 1.0 : 0.0,
                                duration: Duration(milliseconds: 500),
                                child: ElevatedButton(
                                  onPressed: _navigateToHomepage,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: primaryColor,
                                    foregroundColor: Colors.white,
                                    padding: EdgeInsets.symmetric(horizontal: 40, vertical: 16),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(30),
                                    ),
                                    elevation: 5,
                                    shadowColor: primaryColor.withOpacity(0.5),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'Continue Shopping',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      SizedBox(width: 8),
                                      Icon(Icons.arrow_forward),
                                    ],
                                  ),
                                ),
                              ),
                              
                              SizedBox(height: 16),
                              
                              // Auto-redirect message
                              AnimatedOpacity(
                                opacity: _showContinueButton ? 1.0 : 0.0,
                                duration: Duration(milliseconds: 500),
                                child: Text(
                                  'You will be redirected to the home page in a few seconds',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ],
                          ),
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
    );
  }
  
  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(
          icon,
          color: primaryColor,
          size: 24,
        ),
        SizedBox(width: 16),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 16,
              color: textColor,
            ),
          ),
        ),
      ],
    );
  }
}