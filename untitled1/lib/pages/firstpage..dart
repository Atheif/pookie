import 'package:flutter/material.dart';
import 'package:untitled1/pages/secondpage.dart';

import 'package:untitled1/pages/thirdpage.dart';

import '../pages/auth_service..dart';


class CoffeeWelcomePage extends StatefulWidget {
  final Map<String, dynamic> userData;
  CoffeeWelcomePage({required this.userData,});

  @override
  State<CoffeeWelcomePage> createState() => _CoffeeWelcomePageState();
}

class _CoffeeWelcomePageState extends State<CoffeeWelcomePage> {
  final AuthService _authService = AuthService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Background Image
          Padding(
            padding: const EdgeInsets.only(top: 30.0,left: 20),
            child: Positioned(
              child: Image.asset(
                'assets/image/coffee.png', // Replace with your actual image path
                fit: BoxFit.cover,
              ),
            ),
          ),

          // Dark Overlay
          Positioned.fill(
            child: Container(
              color: Colors.black.withOpacity(0.5),
            ),
          ),

          // Content (Aligning at bottom)
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Title Text
                  const Text(
                    'Fall in Love with\nCoffee in Blissful\nDelight!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  // Subtitle Text
                  const Text(
                    'Welcome to our cozy coffee corner, where every cup is delightful for you.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                    ),
                  ),

                  const SizedBox(height: 30),

                  // Get Started Button
                  SizedBox(
                    width: double.infinity, // Full-width button
                    height: 60, // Adjusted height
                    child: ElevatedButton(
                      onPressed: () async {
                        final user = await _authService.signInWithGoogle();
                        if (user != null) {
                          print("Signed in: ${user.displayName}");
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF9C6B47), // Coffee brown
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(30),
                        ),
                      ),
                      child: const Text(
                        'Countinue With Google',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),

                  // Login Button
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => LoginPage()), // Navigate to LoginPage
                      );
                    },
                    child: const Text(
                      'Login',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                  ),

                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
