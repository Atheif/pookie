import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'Homepage.dart';

class RegisterPage extends StatefulWidget {

  final Map<String, dynamic> userData;

  RegisterPage({required this.userData, });
  @override
  _RegisterPageState createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController ageController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  String selectedGender = 'Male';
  bool isLoading = false;
  bool isPasswordVisible = false;

  Future<void> registerUser() async {
    if (nameController.text.isEmpty ||
        ageController.text.isEmpty ||
        emailController.text.isEmpty ||
        passwordController.text.isEmpty) {
      showMessage("All fields are required");
      return;
    }
    if (!RegExp(r'^[a-zA-Z0-9.+_-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]+').hasMatch(emailController.text)) {
      showMessage("Enter a valid email address");
      return;
    }
    if (passwordController.text.length < 6) {
      showMessage("Password must be at least 6 characters long");
      return;
    }

    try {
      setState(() => isLoading = true);
      UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      DatabaseReference userRef = FirebaseDatabase.instance.ref("users").child(userCredential.user!.uid);
      await userRef.set({
        "name": nameController.text.trim(),
        "age": ageController.text.trim(),
        "email": emailController.text.trim(),
        "gender": selectedGender,
        "uid": userCredential.user!.uid,
      });

      showMessage("Registration Successful");
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => CoffeeShopHome(userData: {}, )));
    } catch (e) {
      showMessage("Error: ${e.toString()}");
    } finally {
      setState(() => isLoading = false);
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));

  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Text(
                'Register',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            SizedBox(height: 30),
            buildTextField(nameController, 'Full Name', TextInputType.text),
            SizedBox(height: 20),
            buildTextField(ageController, 'Age', TextInputType.number),
            SizedBox(height: 20),
            buildGenderDropdown(),
            SizedBox(height: 20),
            buildTextField(emailController, 'Email', TextInputType.emailAddress),
            SizedBox(height: 20),
            buildPasswordField(),
            SizedBox(height: 40),
            buildRegisterButton(),
            SizedBox(height: 20),
            buildLoginText(),
          ],
        ),
      ),
    );
  }

  Widget buildTextField(TextEditingController controller, String hint, TextInputType type) {
    return TextField(
      controller: controller,
      keyboardType: type,
      style: TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: Colors.white70),
        filled: true,
        fillColor: Colors.white10,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget buildGenderDropdown() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white10,
        borderRadius: BorderRadius.circular(10),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedGender,
          dropdownColor: Colors.black,
          isExpanded: true,
          icon: Icon(Icons.arrow_drop_down, color: Colors.white),
          style: TextStyle(color: Colors.white, fontSize: 16),
          items: ['Male', 'Female', 'Other'].map((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Text(value),
            );
          }).toList(),
          onChanged: (String? newValue) {
            setState(() => selectedGender = newValue!);
          },
        ),
      ),
    );
  }

  Widget buildPasswordField() {
    return TextField(
      controller: passwordController,
      obscureText: !isPasswordVisible,
      style: TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: 'Password',
        hintStyle: TextStyle(color: Colors.white70),
        filled: true,
        fillColor: Colors.white10,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
        suffixIcon: IconButton(
          icon: Icon(isPasswordVisible ? Icons.visibility : Icons.visibility_off, color: Colors.white70),
          onPressed: () => setState(() => isPasswordVisible = !isPasswordVisible),
        ),
      ),
    );
  }

  Widget buildRegisterButton() {
    return Center(
      child: ElevatedButton(
        onPressed: isLoading ? null : registerUser,
        style: ElevatedButton.styleFrom(
          backgroundColor: Color(0xFF9C6B47),
          padding: EdgeInsets.symmetric(horizontal: 60, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        ),
        child: isLoading ? CircularProgressIndicator(color: Colors.white) : Text('Register', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
      ),
    );
  }

  Widget buildLoginText() {
    return Center(
      child: TextButton(
        onPressed: () => Navigator.pop(context),
        child: Text("Already have an account? Login", style: TextStyle(color: Colors.white, fontSize: 16, decoration: TextDecoration.underline)),
      ),
    );
  }
}
