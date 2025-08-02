import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:shared_preferences/shared_preferences.dart';


class DashboardPage extends StatefulWidget {
  final Map<String, dynamic> userData;
  DashboardPage({required this.userData});

  @override
  _DashboardPageState createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  File? _image;
  late String userName;
  late String userEmail;
  late String userAge;
  late String userGender;
  String currentPage = "";

  @override
  void initState() {
    super.initState();
    userName = widget.userData['name'] ?? "Unknown User";
    userEmail = widget.userData['email'] ?? "No Email";
    userAge = widget.userData['age'] ?? "Not Specified";
    userGender = widget.userData['gender'] ?? "Not Specified";
  }

  Future<void> _pickImage() async {
    final pickedFile =
    await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
    }
  }

  void _logout() async {
    try {
      await FirebaseAuth.instance.signOut();
      Navigator.pushReplacementNamed(context, "/login");
    } catch (e) {
      print("Error during logout: $e");
    }
  }

  Future<void> _deleteAccount() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      _showMessage("No user logged in.");
      return;
    }

    bool confirmDelete = await _showConfirmationDialog();
    if (!confirmDelete) return;

    try {
      DatabaseReference userRef =
      FirebaseDatabase.instance.ref("users").child(user.uid);
      await userRef.remove();

      await user.delete();
      FirebaseAuth.instance.signOut();
      Navigator.pushNamedAndRemoveUntil(context, "/login", (route) => false);
      _showMessage("Account deleted successfully.");
    } catch (e) {
      _showMessage("Error: ${e.toString()}");
    }
  }

  Future<bool> _showConfirmationDialog() async {
    return await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Confirm Deletion"),
        content: Text(
            "Are you sure you want to delete your account? This action cannot be undone."),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text("Cancel")),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    ) ??
        false;
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Profile Screen"),
      ),

      body: SingleChildScrollView(
        child: Column(
        children: [
          Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.white,
                  backgroundImage: _image != null ? FileImage(_image!) : null,
                  child: _image == null
                      ? Icon(Icons.person, size: 50, color: Colors.brown)
                      : null,
                ),
              ),
              SizedBox(height: 5),
              Text("Name: $userName",
                  style: TextStyle(color: Colors.white, fontSize: 20)),
              Text("Email: $userEmail",
                  style: TextStyle(color: Colors.white70, fontSize: 14)),
            ],
          ),
          SizedBox(height: 20,),
          Padding(
            padding: const EdgeInsets.all(15.0),
            child: Container(
              height: 50,
              width: MediaQuery.of(context).size.width,
             decoration:  BoxDecoration(
                borderRadius: BorderRadius.circular(10.0),
                color: Colors.white,
              ),

              child: ListTile(
                leading: Icon(Icons.person, color: Colors.brown),

                title: Text("Profile", style: TextStyle(color: Colors.black)

                ),
                trailing: Icon(Icons.arrow_forward, color: Colors.grey),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => Scaffold(
                        appBar: AppBar(
                          title: Text("Profile"),
                          backgroundColor: Colors.brown,
                        ),
                        body: _profileScreen(),
                      ),
                    ),
                  );

                },

              ),

            ),
          ),
          SizedBox(height: 20,),

          Padding(
            padding: const EdgeInsets.all(15.0),
            child: Container(
              height: 50,
              width: MediaQuery.of(context).size.width,
              decoration:  BoxDecoration(
                borderRadius: BorderRadius.circular(10.0),
                color: Colors.white,
              ),
              child: ListTile(
                leading: Icon(Icons.settings, color: Colors.brown),
                title: Text("Settings",style: TextStyle(color: Colors.black),),
                trailing: Icon(Icons.arrow_forward, color: Colors.grey),

                onTap: () {
                  setState(() {
                    currentPage = "Settings";
                  });
                  Navigator.pop(context);
                },
              ),
            ),
          ),
          SizedBox(height: 20,),

          Padding(
            padding: const EdgeInsets.all(15.0),
            child: Container(
              height: 50,
              width: MediaQuery.of(context).size.width,
              decoration:  BoxDecoration(
                borderRadius: BorderRadius.circular(10.0),
                color: Colors.white,
              ),
              child: ListTile(
                leading: Icon(Icons.help, color: Colors.brown),
                title: Text("Help & Support",style: TextStyle(color: Colors.black),),
                trailing: Icon(Icons.arrow_forward, color: Colors.grey),

                onTap: () {
                  setState(() {
                    currentPage = "Help";
                  });
                  Navigator.pop(context);
                },
              ),
            ),
          ),
          SizedBox(height: 20,),

          Padding(
            padding: const EdgeInsets.all(15.0),
            child: Container(
              height: 50,
              width: MediaQuery.of(context).size.width,
              decoration:  BoxDecoration(
                borderRadius: BorderRadius.circular(10.0),
                color: Colors.white,
              ),
              child: ListTile(
                leading: Icon(Icons.logout, color: Colors.red),
                title: Text("Logout",style: TextStyle(color: Colors.black),),
                trailing: Icon(Icons.arrow_forward, color: Colors.grey),

                onTap: _logout,
              ),
            ),
          ),
          SizedBox(height: 20,),

          Padding(
            padding: const EdgeInsets.all(15.0),
            child: Container(
              height: 50,
              width: MediaQuery.of(context).size.width,
              decoration:  BoxDecoration(
                borderRadius: BorderRadius.circular(10.0),
                color: Colors.white,
              ),
              child: ListTile(
                leading: Icon(Icons.delete, color: Colors.red),
                title: Text("Delete Account",style: TextStyle(color: Colors.black),),
                trailing: Icon(Icons.arrow_forward, color: Colors.grey),

                onTap: _deleteAccount,
              ),
            ),
          ),
          SizedBox(height: 20,),

          Padding(
            padding: const EdgeInsets.all(15.0),
            child: Container(
              height: 50,
              width: MediaQuery.of(context).size.width,
              decoration:  BoxDecoration(
                borderRadius: BorderRadius.circular(10.0),
                color: Colors.white,
              ),
              child: ListTile(
                leading: Icon(Icons.edit_location_alt, color: Colors.brown),
                title: Text("Edit Address",style: TextStyle(color: Colors.black),),
                trailing: Icon(Icons.arrow_forward, color: Colors.grey),

                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => EditAddressPage()),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    ));
  }



  Widget _profileScreen() {
    TextEditingController _nameController =
    TextEditingController(text: userName);
    TextEditingController _ageController =
    TextEditingController(text: userAge);
    TextEditingController _genderController =
    TextEditingController(text: userGender);
    TextEditingController _emailController =
    TextEditingController(text: userEmail);

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          Stack(
            children: [
              CircleAvatar(
                radius: 60,
                backgroundColor: Colors.grey[300],
                backgroundImage: _image != null ? FileImage(_image!) : null,
                child: _image == null
                    ? Icon(Icons.person, size: 60, color: Colors.white)
                    : null,
              ),
              Positioned(
                bottom: 0,
                right: 0,
                child: GestureDetector(
                  onTap: _pickImage,
                  child: CircleAvatar(
                    backgroundColor: Colors.brown,
                    radius: 18,
                    child:
                    Icon(Icons.camera_alt, color: Colors.white, size: 18),
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 20),
          _buildTextField("Name", _nameController),
          _buildTextField("Age", _ageController,
              keyboardType: TextInputType.number),
          _buildTextField("Gender", _genderController),
          _buildTextField("Email", _emailController, readOnly: true),

          SizedBox(height: 10),
          ElevatedButton.icon(
            onPressed: () async {
              setState(() {
                userName = _nameController.text;
                userAge = _ageController.text;
                userGender = _genderController.text;
              });

              User? user = FirebaseAuth.instance.currentUser;
              if (user != null) {
                DatabaseReference userRef =
                FirebaseDatabase.instance.ref("users").child(user.uid);
                await userRef.update({
                  "name": userName,
                  "age": userAge,
                  "gender": userGender,
                });
                _showMessage("Profile updated successfully!");
              }
            },
            icon: Icon(Icons.save),
            label: Text("Save Changes"),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.brown),
          )
        ],
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller,
      {bool readOnly = false,
        TextInputType keyboardType = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: TextField(
        controller: controller,
        readOnly: readOnly,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(),
        ),
      ),
    );
  }


}



class EditAddressPage extends StatefulWidget {
  @override
  _EditAddressPageState createState() => _EditAddressPageState();
}

class _EditAddressPageState extends State<EditAddressPage> {
  List<Map<String, dynamic>> addressList = [];
  String? selectedAddressKey;


  @override
  void initState() {
    super.initState();
    _loadSelectedAddressKey();
    _fetchAddresses();
  }

  Future<void> _loadSelectedAddressKey() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      selectedAddressKey = prefs.getString('selectedAddressKey');
    });
  }


  // Fetching addresses from Firebase under users/{user.uid}/addresses
  Future<void> _fetchAddresses() async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final ref = FirebaseDatabase.instance.ref("users/${user.uid}/addresses");
    final snapshot = await ref.get();

    if (snapshot.exists) {
      final data = snapshot.value as Map<dynamic, dynamic>;

      final loaded = data.entries.map((entry) {
        final key = entry.key;
        final value = entry.value;

        // Make sure it's a Map before casting
        if (value is Map) {
          final addressMap = Map<String, dynamic>.from(value);
          addressMap['key'] = key;
          return addressMap;
        } else {
          print('⚠️ Skipping non-map entry: $key = $value');
          return null;
        }
      }).whereType<Map<String, dynamic>>().toList();

      setState(() {
        addressList = loaded;
      });
    }
  }

  // Saving address to Firebase under users/{user.uid}/addresses
  Future<void> _saveAddress({
    required String address,
    required String city,
    required String state,
    required String zip,
  }) async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final ref = FirebaseDatabase.instance.ref("users/${user.uid}/addresses");

    final newAddress = {
      "address": address,
      "city": city,
      "state": state,
      "zip": zip,
    };

    final newRef = ref.push();
    await newRef.set(newAddress);

    newAddress['key'] = newRef.key!;

    setState(() {
      addressList.add(newAddress);
    });

    Navigator.pop(context); // Close the bottom sheet

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Address saved successfully")),
    );
  }

  // Deleting an address from Firebase under users/{user.uid}/addresses
  Future<void> _deleteAddress(String key) async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final ref = FirebaseDatabase.instance.ref("users/${user.uid}/addresses/$key");
    await ref.remove();

    setState(() {
      addressList.removeWhere((addr) => addr['key'] == key);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Address deleted")),
    );
  }

  // Show a bottom sheet form to add a new address
  void _showAddAddressForm() {
    final _formKey = GlobalKey<FormState>();
    final _addressController = TextEditingController();
    final _cityController = TextEditingController();
    final _stateController = TextEditingController();
    final _zipController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
            left: 16,
            right: 16,
            top: 24,
          ),
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text("Add New Address",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold,)),
                  SizedBox(height: 12),
                  _buildTextField("Address", _addressController),
                  _buildTextField("City", _cityController),
                  _buildTextField("State", _stateController),
                  _buildTextField("ZIP Code", _zipController, keyboardType: TextInputType.number),
                  SizedBox(height: 16),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.brown),
                    child: Text("Save Address"),
                    onPressed: () {
                      if (_formKey.currentState!.validate()) {
                        _saveAddress(
                          address: _addressController.text,
                          city: _cityController.text,
                          state: _stateController.text,
                          zip: _zipController.text,
                        );
                      }
                    },
                  ),
                  SizedBox(height: 16),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  // Build a text field for the address form
  Widget _buildTextField(String label, TextEditingController controller, {TextInputType keyboardType = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        validator: (value) => value == null || value.isEmpty ? 'Required' : null,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(),
        ),
      ),
    );
  }

  // Build an address card to display saved addresses
  Widget _buildAddressCard(Map<String, dynamic> address) {
    final isSelected = selectedAddressKey == address['key'];

    return GestureDetector(
      onTap: () async {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('selectedAddressId', address['key']);

        setState(() {
          selectedAddressKey = address['key'];
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Selected address: ${address['address']}")),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
        decoration: BoxDecoration(
          color: isSelected ? Colors.green.withOpacity(0.2) : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? Colors.green : Colors.grey.shade300,
            width: 2,
          ),
        ),
        child: Stack(
          children: [
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: ListTile(
                subtitle: Text('${address["address"]},${address['city']}, ${address['state']} - ${address['zip']}',style: TextStyle(fontSize: 20,fontStyle: FontStyle.italic,color: Colors.black),),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () {
                    _deleteAddress(address['key']);
                  },
                ),
              ),
            ),
            if (isSelected)
              const Positioned(
                top: 8,
                right: 8,
                child: Icon(Icons.check_circle, color: Colors.green),
              ),
          ],
        ),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: Text("Edit Addresses"),
        backgroundColor: Colors.brown,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: addressList.isEmpty
            ? Center(child: Text("No addresses found. Add one!"))
            : ListView.builder(
          itemCount: addressList.length,
          itemBuilder: (ctx, index) =>
              _buildAddressCard(addressList[index]),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.brown,
        onPressed: _showAddAddressForm,
        child: Icon(Icons.add),
      ),
    );
  }
}



