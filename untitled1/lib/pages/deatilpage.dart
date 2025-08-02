import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:getwidget/colors/gf_color.dart';
import 'package:getwidget/components/rating/gf_rating.dart';
import 'package:getwidget/size/gf_size.dart';
import 'package:shimmer/shimmer.dart';
import '../pages/order.dart';
import '../pages/Homepage.dart';

class CoffeeDetailPage extends StatefulWidget {
  final Map<String, dynamic> userData;
  final Product product;

  CoffeeDetailPage({
    super.key,
    required this.userData,
    required this.product,
  });

  @override
  _CoffeeDetailPageState createState() => _CoffeeDetailPageState();
}

class _CoffeeDetailPageState extends State<CoffeeDetailPage> {
  String selectedSize = "L";
  double _iconRating = 0.0;

  @override
  void initState() {
    super.initState();
    // Set default selected size to first available size
    if (widget.product.sizes.isNotEmpty) {
      selectedSize = widget.product.sizes[0];
    }
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;

    // Safely get the price
    int index = 0;
    if (product.sizes.isNotEmpty && product.sizes.contains(selectedSize)) {
      index = product.sizes.indexOf(selectedSize);
    }
    final price = (product.sizes_price.length > index)
        ? product.sizes_price[index]
        : 0;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F8F8),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title:
        const Text("Detail", style: TextStyle(color: Colors.black, fontSize: 20)),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite_border, color: Colors.black),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: CachedNetworkImage(
                  imageUrl: product.imageUrl,
                  height: 250,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Shimmer.fromColors(
                    baseColor: Colors.grey[300]!,
                    highlightColor: Colors.grey[100]!,
                    child: Container(
                      height: 250,
                      width: double.infinity,
                      color: Colors.white,
                    ),
                  ),
                  errorWidget: (context, url, error) => const Icon(Icons.error),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(product.title,
                    style: const TextStyle(
                        color: Colors.black,
                        fontSize: 16,
                        fontWeight: FontWeight.bold)),
                const Text("with Chocolate",
                    style: TextStyle(fontSize: 16, color: Colors.black)),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    Row(
                      children: [
                        Text(
                          _iconRating.toStringAsFixed(1),
                          style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.black),
                        ),
                        const SizedBox(width: 8),
                        GFRating(
                          value: _iconRating,
                          onChanged: (value) {
                            setState(() {
                              _iconRating = value;
                            });
                          },
                          size: GFSize.SMALL,
                          color: GFColors.WARNING,
                          borderColor: GFColors.WARNING,
                          filledIcon:
                          const Icon(Icons.star, color: GFColors.WARNING),
                          halfFilledIcon:
                          const Icon(Icons.star_half, color: GFColors.WARNING),
                          defaultIcon:
                          const Icon(Icons.star_border, color: GFColors.WARNING),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Image.asset(
                      'assets/image/dairy_12120594.png',
                      width: 50,
                      height: 50,
                      fit: BoxFit.cover,
                    ),
                    Image.asset(
                      'assets/image/coffee-beans.png',
                      width: 50,
                      height: 50,
                      fit: BoxFit.cover,
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 25),
            const Text("Description",
                style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black)),
            const SizedBox(height: 5),
            Text(
              product.description,
              style: const TextStyle(color: Colors.black, fontSize: 20),
            ),
            const SizedBox(height: 10),
            const Text("Read More",
                style:
                TextStyle(color: Colors.brown, fontWeight: FontWeight.bold)),
            if (product.sizes.isNotEmpty) ...[
              const SizedBox(height: 25),
              const Text("Size",
                  style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black)),
              const SizedBox(height: 30),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: List.generate(product.sizes.length, (index) {
                  final size = product.sizes[index];
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedSize = size;
                      });
                    },
                    child: Container(
                      width: 90,
                      height: 50,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: selectedSize == size
                            ? Colors.brown
                            : Colors.white,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: Colors.grey),
                      ),
                      child: Text(
                        size,
                        style: TextStyle(
                          color:
                          selectedSize == size ? Colors.white : Colors.black,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                }),
              ),
            ],
            const SizedBox(height: 140),
          ],
        ),
      ),
      bottomSheet: Container(
        height: 140,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 5)],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 10, top: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Total Price",
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                          color: Colors.black)),
                  Text(
                    "\$$price",
                    style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        color: Colors.black),
                  )
                ],
              ),
            ),
            const SizedBox(width: 50),
            Expanded(
              child: SizedBox(
                height: 70,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                          builder: (context) => OrderPage(
                            product: widget.product,
                            userData: widget.userData,
                            selectedSize: selectedSize,
                          )),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.brown,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  child: const Text(
                    "Buy Now",
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
