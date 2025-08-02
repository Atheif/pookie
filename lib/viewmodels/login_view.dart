import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class LoginView extends StatelessWidget {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // ✅ Background image
          Positioned.fill(
            child: Image.asset(
              'assets/image/pokemon_login.jpg',
              fit: BoxFit.cover,
            ),
          ),


          Padding(
            padding: const EdgeInsets.only(top: 650),
            child: Center(
              child:ElevatedButton(

                onPressed: () async {
                  final auth = Provider.of<AuthProvider>(context, listen: false);
                  await auth.signInWithGoogle();
                },
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.zero,
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.black,
                  elevation: 8,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Ink(
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Colors.orange, Colors.deepPurple],
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 36, vertical: 15),
                    child: Text(
                      'Login with Google',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ),


            ),
          ),
        ],
      ),
    );
  }
}
