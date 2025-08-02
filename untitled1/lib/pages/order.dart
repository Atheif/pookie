import 'package:cached_network_image/cached_network_image.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shimmer/shimmer.dart';
import '../pages/Homepage.dart';

class OrderPage extends StatefulWidget {
  final Product product;
  final Map<String, dynamic> userData;
  final String selectedSize;

  const OrderPage({
    super.key,
    required this.product,
    required this.userData,
    required this.selectedSize,
  });

  @override
  State<OrderPage> createState() => _OrderPageState();
}

class _OrderPageState extends State<OrderPage> {
  late Razorpay _razorpay;
  late int selectedQty;
  late int availableStock;
  String get selectedSize => widget.selectedSize;


  String? selectedAddressId;


  String? _userAddress;
  String? _userCity;
  String? _userState;
  String? _userZip;
  final _database = FirebaseDatabase.instance.ref();
  final String userId = FirebaseAuth.instance.currentUser!.uid;
  List<Map<String, dynamic>> userAddresses = [];

  @override
  void initState() {
    super.initState();
    selectedQty = 1;
    availableStock = widget.product.available_qty;
    _loadAddressesFromFirebase();
    _loadSelectedAddress();

    selectedAddressId;
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  @override
  void dispose() {
    super.dispose();
    _razorpay.clear();
  }
  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    print("Payment Successful: ${response.paymentId}");
    // Handle successful payment, e.g., update order status in Firebase
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    print("Payment Failed: ${response.message}");
    // Handle payment failure
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    print("External Wallet: ${response.walletName}");
  }

  void _openCheckout() {
    var options = {
      'key': 'rzp_test_xMw7fbS5jks9Ye',  // Replace with your Razorpay key
      'amount': (double.parse(widget.product.sizes_price[widget.product.sizes.indexOf(selectedSize)]) * selectedQty * 100).toString(),  // Convert to paise (smallest unit)
      'name': widget.product.title,
      'description': 'Order from Your Shop',
      'prefill': {
        'contact': widget.userData['phone'] ?? '',
        'email': widget.userData['email'] ?? '',
      },
      'external': {
        'wallets': ['paytm', 'amazon']
      }
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      print("Error: $e");
    }
  }



  Future<void> _loadAddressesFromFirebase() async {
    final snapshot = await _database.child("users/$userId/addresses").get();

    if (snapshot.exists) {
      final data = Map<String, dynamic>.from(snapshot.value as Map);

      final prefs = await SharedPreferences.getInstance();
      final savedSelectedId = prefs.getString('selectedAddressId');

      final loadedAddresses = data.entries.map((e) {
        final value = Map<String, dynamic>.from(e.value);
        return {
          'id': e.key,
          'address': value['address'] ?? 'No address available',
          'city': value['city'] ?? '',
          'state': value['state'] ?? '',
          'zip': value['zip'] ?? '',
          'isSelected': e.key == savedSelectedId,
        };
      }).toList();

      Map<String, dynamic> selected = loadedAddresses.firstWhere(
            (addr) => addr['isSelected'] == true,
        orElse: () => loadedAddresses.first,
      );

      if (savedSelectedId == null) {
        await prefs.setString('selectedAddressId', selected['id']);
      }

      setState(() {
        userAddresses = loadedAddresses;
        _userAddress = selected['address'];
        _userCity = selected['city'];
        _userState = selected['state'];
        _userZip = selected['zip'];
        selectedAddressId = selected['id'];
      });
    }
  }
  void _loadSelectedAddress() async {
    final prefs = await SharedPreferences.getInstance();
    final selectedId = prefs.getString('selectedAddressId');


    if (selectedId != null && userId != null) {
      final snapshot = await FirebaseDatabase.instance
          .ref()
          .child("users/$userId/addresses/$selectedId")
          .get();

      if (snapshot.exists) {
        print('Snapshot value: ${snapshot.value}');

        final data = snapshot.value;
        if (data is Map<dynamic, dynamic>) {
          final address = Map<String, dynamic>.from(
            data.map((key, value) => MapEntry(key.toString(), value)),
          );

          setState(() {
            _userAddress = address['address'] ?? '';
            _userCity = address['city'] ?? '';
            _userState = address['state'] ?? '';
            _userZip = address['zip'] ?? '';
          });
        } else {
          print('Data is not a map!');
        }
      } else {
        print('Snapshot does not exist!');
      }
    } else {
      print('SelectedId or UserId is null!');
    }
  }







  Future<void> _saveAddressToFirebase(String address, String city, String state, String zip, String addressId) async {
    await _database.child("users/$userId/addresses/$addressId").update({
      'address': address,
      'city': city,
      'state': state,
      'zip': zip,
    });
  }


  void _incrementQuantity() {
    if (selectedQty < availableStock) {
      setState(() {
        selectedQty++;
        availableStock--;
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No more stock available')),
      );
    }
  }

  void _decrementQuantity() {
    if (selectedQty > 1) {
      setState(() {
        selectedQty--;
        availableStock++;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text("Order", style: TextStyle(color: Colors.black)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            // Delivery & Pickup Toggle
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _buildToggleButton("Deliver", true),
                _buildToggleButton("Pick Up", false),
              ],
            ),
            const SizedBox(height: 50),

            const Text("Delivery Address",
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 25, color: Colors.black)),
            const SizedBox(height: 8),
            (_userAddress == null)
                ? Shimmer.fromColors(
              baseColor: Colors.grey[300]!,
              highlightColor: Colors.grey[100]!,
              child: Container(
                height: 20, // or adjust the height you want
                width: double.infinity,
                color: Colors.white,
              ),
            )
                : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_userAddress ?? ''}, ${_userCity ?? ''}, ${_userState ?? ''} ${_userZip ?? ''}',
                  style: const TextStyle(color: Colors.black, fontSize: 20),
                ),
              ],
            ),
             SizedBox(height: 20),

            Row(
              children: [
                _buildActionButton(Icons.edit, "Edit Address"),
                const SizedBox(width: 8),
              ],
            ),

            const SizedBox(height: 20),

            _buildOrderItem(product),

            const SizedBox(height: 25),

            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.shade100,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                children: [
                  Icon(Icons.discount, color: Colors.orange),
                  SizedBox(width: 8),
                  Text("1 Discount is applied"),
                  Spacer(),
                  Icon(Icons.arrow_forward_ios, size: 16),
                ],
              ),
            ),

            const SizedBox(height: 60),

            const Text(
              "Payment Summary",
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black),
            ),

            _buildPaymentRow(
              "Price",
              "\$${(double.parse(product.sizes_price[product.sizes.indexOf(selectedSize)]) * selectedQty).toStringAsFixed(2)}",
            ),
            _buildPaymentRow(
              "Total Payment",
              "\$${((double.parse(product.sizes_price[product.sizes.indexOf(selectedSize)]) * selectedQty) + 1.0).toStringAsFixed(2)}",
              isBold: true,
            ),

            const SizedBox(height: 40),

            Row(
              children: [
                const Icon(Icons.wallet, color: Colors.orange),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade200,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text("Cash",
                      style: TextStyle(color: Colors.white, fontSize: 14)),
                ),
                const Spacer(),
              ],
            ),

            const SizedBox(height: 50),

            SizedBox(
              width: double.infinity,
              height: 60,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.brown,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
                onPressed: _openCheckout,  // Trigger Razorpay checkout
                child: const Text("Order",
                    style: TextStyle(color: Colors.white, fontSize: 16)),
              ),
            )

          ],
        ),
      ),
    );
  }

  Widget _buildToggleButton(String text, bool isSelected) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.brown : Colors.grey.shade300,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Center(
          child: Text(
            text,
            style: TextStyle(color: isSelected ? Colors.white : Colors.black),
          ),
        ),
      ),
    );
  }

  Widget _buildActionButton(IconData icon, String text) {
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.grey.shade200,
        foregroundColor: Colors.black,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      onPressed: () async {
        final addressDetails = await _showAddressDialog(context);

        if (addressDetails != null && addressDetails['address']!.isNotEmpty) {
          String? addressId = addressDetails['id'];  // Assuming 'id' is part of the addressDetails map.

          // If addressId is not present, it could be a new address.
          if (addressId == null) {
            // Handle adding a new address if needed.
            addressId = DateTime.now().millisecondsSinceEpoch.toString();  // Generate a new ID if necessary.
          }

          await _saveAddressToFirebase(
            addressDetails['address']!,
            addressDetails['city']!,
            addressDetails['state']!,
            addressDetails['zip']!,
            addressId, // Pass the existing address ID for modification
          );

          setState(() {
            _userAddress = addressDetails['address'];
            _userCity = addressDetails['city'];
            _userState = addressDetails['state'];
            _userZip = addressDetails['zip'];
          });
        }
      },
      icon: Icon(icon, size: 18, color: Colors.black),
      label: Text(_userAddress == null ? 'Save Address' : 'Edit Address'),
    );
  }

  Future<Map<String, String>?> _showAddressDialog(BuildContext context) async {
    final TextEditingController addressController = TextEditingController(text: _userAddress);
    final TextEditingController cityController = TextEditingController(text: _userCity);
    final TextEditingController stateController = TextEditingController(text: _userState);
    final TextEditingController zipController = TextEditingController(text: _userZip);

    return showDialog<Map<String, String>>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(_userAddress == null ? 'Save Address' : 'Edit Address'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: addressController,
              decoration: const InputDecoration(
                hintText: 'Enter your address',
              ),
            ),
            TextField(
              controller: cityController,
              decoration: const InputDecoration(
                hintText: 'Enter your city',
              ),
            ),
            TextField(
              controller: stateController,
              decoration: const InputDecoration(
                hintText: 'Enter your state',
              ),
            ),
            TextField(
              controller: zipController,
              decoration: const InputDecoration(
                hintText: 'Enter your zip code',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context, {
                'address': addressController.text,
                'city': cityController.text,
                'state': stateController.text,
                'zip': zipController.text,
              });
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderItem(Product product) {
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(200),

          child: CachedNetworkImage(
            imageUrl: product.imageUrl, // ✅ Named parameter
            height: 120,
            width: 120,
            fit: BoxFit.cover,
            placeholder: (context, url) => Shimmer.fromColors(
              baseColor: Colors.grey[300]!,
              highlightColor: Colors.grey[100]!,
              child: Container(
                height: 120,
                width: 120,
                color: Colors.white,
              ),
            ),
            errorWidget: (context, url, error) => const Icon(Icons.broken_image),
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(product.title,
                style: const TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 25, color: Colors.black)),
          ],
        ),
        const Spacer(),
        Row(
          children: [
            Container(child: _buildQuantityButton(Icons.remove, _decrementQuantity)),
            const SizedBox(width: 8),
            Text("$selectedQty", style: const TextStyle(fontSize: 16, color: Colors.black)),
            const SizedBox(width: 8),
            _buildQuantityButton2(Icons.add, _incrementQuantity),
          ],
        ),
      ],
    );
  }

  Widget _buildQuantityButton(IconData icon, VoidCallback onPressed) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
            color: Colors.brown,
            borderRadius: BorderRadius.circular(50),
            border: Border.all(color: Colors.black)),
        child: Icon(icon, color: Colors.white),
      ),
    );
  }

  Widget _buildQuantityButton2(IconData icon, VoidCallback onPressed) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
            color: Colors.brown,
            borderRadius: BorderRadius.circular(50),
            border: Border.all(color: Colors.black)),
        child: Icon(icon, color: Colors.white),
      ),
    );
  }

  Widget _buildPaymentRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label,
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: isBold ? FontWeight.bold : FontWeight.normal,color: Colors.black)),
          Text(value,
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: isBold ? FontWeight.bold : FontWeight.normal,color:Colors.black)),
        ],
      ),
    );
  }

}


