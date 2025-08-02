import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:flutter/cupertino.dart';

class SplashPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    Future.delayed(Duration(seconds: 2), () {
      Get.offNamed('/login'); // Navigate to login page
    });

    return Scaffold(
      backgroundColor: Colors.black,
      body: Center(
        child: Text(
          'Coffee Shop App',
          style: TextStyle(color: Colors.white, fontSize: 30),
        ),
      ),
    );
  }
}
