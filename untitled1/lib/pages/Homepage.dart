import 'dart:convert';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';
import '../pages/deatilpage.dart';
import 'favoritepage.dart';
import 'profilepage.dart';

// Coffee Model Class
class Product {
  final String title;
  final double price;
  final int categoryId;
  final String description;
  final List<String> sizes;
  final int available_qty;
  final String imageUrl;
  final double rating;
  final List<String> sizes_price;

  Product({
    required this.title,
    required this.price,
    required this.categoryId,
    required this.description,
    required this.sizes,
    required this.available_qty,
    required this.imageUrl,
    required this.rating,
    required this.sizes_price
  });

  factory Product.fromMap(map) {
    return Product(
      title: map['title'] ?? '',
      price: (map['price'] != null ? (map['price'] as num).toDouble() : 0.0),  // Provide a default value if price is null
      categoryId: map['category_id'] ?? 0,
      description: map['description'] ?? '',
      sizes: (map['sizes'] as List<dynamic>?)
          ?.where((e) => e != null)         // remove nulls
          .map((e) => e.toString())         // ensure all are Strings
          .toList() ?? [],
      available_qty: map['available_qty'] ?? 0,
      imageUrl: map['image'] ?? '',
      rating: (map['rating'] != null ? (map['rating'] as num).toDouble() : 0.0),
      sizes_price: (map['sizes_price'] as List<dynamic>?)
          ?.where((e) => e != null)
          .map((e) => e.toString())
          .toList() ?? [],
    );
  }
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'price': price,
      'category_id': categoryId,
      'description': description,
      'sizes': sizes,
      'available_qty': available_qty,
      'image': imageUrl,
      'rating': rating,
      'sizes_price': sizes_price,
    };
  }

}

class CoffeeShopHome extends StatefulWidget {final Map<String, dynamic> userData;CoffeeShopHome({required this.userData, });
  @override
  _CoffeeShopHomeState createState() => _CoffeeShopHomeState();
}
class _CoffeeShopHomeState extends State<CoffeeShopHome> {
  final TextEditingController _searchController = TextEditingController();
  String searchQuery = "";
  Map<String, String> selectedCategory = {"title" : "All coffee"};
  int _selectedIndex = 0;
  List<Product> loadedProducts = [];
  @override
  void initState() {
    super.initState();
    fetchCategories();
    fetchProducts();
  }
  // Function to get filtered coffee list
  List<Product> get filteredProducts {
    final baseList = selectedCategory['title'] == "All coffee"
        ? allProducts
        : allProducts.where((product) =>
    product.categoryId.toString() == selectedCategory['id']).toList();

    if (searchQuery.isEmpty) return baseList;

    return baseList.where((product) =>
        product.title.toLowerCase().contains(searchQuery.toLowerCase())
    ).toList();
  }

  void _onItemTapped(int index) {
    if (index == 1) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const FavoritePage(userData: {},),  ),


      );} else if (index == 3) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => DashboardPage(userData: widget.userData),
        ),
      );
    } else {
      setState(() {
        _selectedIndex = index;
      });
    }
  }

  final database = FirebaseDatabase.instance.ref();
  List<Product> coffeeList = [];

  Future<List<Product>> fetchCoffeesByCategory(String selectedCategoryTitle) async {
    final snapshot = await database.child('products').once();
    final data = snapshot.snapshot.value as Map<dynamic, dynamic>;

    data.forEach((key, value) {
      if (value['category_id'] == selectedCategoryTitle) {
        coffeeList.add(Product.fromMap(value));
      }
    });
    return coffeeList;
  }

  List<Map<String, String>> categories = [];
  bool isLoadingCategories = true;
  void fetchCategories() async {
    try {
      final dbRef = FirebaseDatabase.instance.ref('categories');
      final snapshot = await dbRef.get();

      if (snapshot.exists) {
        final List<Map<String, String>> loadedCategories = [];

        for (var v in snapshot.children) {
          if (v.value != null) {
            var data = v.value as Map;
            var title = data["title"].toString();
            var desc = data["description"].toString();

            loadedCategories.add({
              "title": title,
              "id": v.key ?? "",
              "description": desc,
            });
          }
        }

        setState(() {
          categories = [
            {"title": "All coffee", "id": "all", "description": "All items"},
            ...loadedCategories
          ];

          if (selectedCategory.isEmpty && categories.isNotEmpty) {
            selectedCategory = categories.first;
          }

          isLoadingCategories = false;
        });

      } else {
        setState(() {
          isLoadingCategories = false;
        });
      }
    } catch (e) {
      print(' Error fetching categories: $e');
      setState(() {
        isLoadingCategories = false;
      });
    }
  }


  List<Product> allProducts = [];
  bool isLoadingProducts = true;
  void fetchProducts() async {
    try {
      final snapshot = await FirebaseDatabase.instance.ref('products').get();

      if (snapshot.exists) {
        final data = snapshot.value;
        if (data is Map) {
          data.forEach((key, value) {
            if (value != null && value is Map) {
              final product = Product.fromMap(value);
              loadedProducts.add(product);
            }
          });
        } else if (data is List) {
          for (var product in data) {
            if (product != null && product is Map) {
              loadedProducts.add(Product.fromMap(product));
            }
          }
        }
        setState(() {
          allProducts = loadedProducts;
          isLoadingProducts = false;
        });
      } else {
        print('⚠️ No products found in database.');
        setState(() {
          isLoadingProducts = false;
        });
      }
    } catch (e) {
      print('❌ Error fetching products: $e');
      setState(() {
        isLoadingProducts = false;
      });
    }
  }

  @override
  @override
  Widget build(BuildContext context) {
    return Scaffold(

      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.black,
              Colors.white,
            ],
            stops: [0.4, 0.380],
          ),
        ),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 15),
                child: Row(
                  children: [
                    Icon(Icons.notifications, color: Colors.white),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 30,),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  const SizedBox(height: 10),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white10,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child:TextField(
                      controller: _searchController,
                      onChanged: (value) {
                        setState(() {
                          searchQuery = value;
                        });
                      },
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.search, color: Colors.white),
                        hintText: "Search coffee",
                        hintStyle: const TextStyle(color: Colors.white70),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(vertical: 12),
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.clear, color: Colors.white),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {
                              searchQuery = "";
                            });
                          },
                        ),
                      ),
                    )

                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
            Center(
              child: Container(
                height: 180,
                width: MediaQuery.of(context).size.width * 0.9,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  image: const DecorationImage(
                    image: AssetImage("assets/image/coffee.png"),
                    fit: BoxFit.cover,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.red,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text("Promo",
                          style: TextStyle(color: Colors.white, fontSize: 25)),),
                    const SizedBox(height: 5),
                    const Text("Buy one get\n one Free",
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 30,
                            fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10),
              child: isLoadingCategories
                  ? const Center(child: CircularProgressIndicator())
                  : SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: categories.map((category) {
                    bool isSelected = selectedCategory == category;

                    return GestureDetector(
                      onTap: () {
                        setState(() {
                          selectedCategory = category;
                          //fetchCategories();
                          print(selectedCategory);
                        });
                      },
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected ? Colors.brown : Colors.white10,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          category["title"]!,
                          style: TextStyle(
                            color: isSelected ? Colors.black : Colors.black,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: GridView.builder(
                  itemCount: filteredProducts.length,
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.7,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                  ),
                    itemBuilder: (context, index) {
                      final coffee = filteredProducts[index]; // List<CoffeeProduct>

                      return CoffeeCard(
                        title: coffee.title,
                        price: coffee.price.toStringAsFixed(2),
                        imageUrl: coffee.imageUrl,
                        rating: coffee.rating,
                        description: coffee.description,
                        userData: widget.userData,
                        sizes: coffee.sizes,
                          available_qty:coffee.available_qty,
                        sizes_price: coffee.sizes_price,

                      );
                    }
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: Colors.brown,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Home"),
          BottomNavigationBarItem(icon: Icon(Icons.favorite_border), label: "Favorites"),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_bag), label: "cart"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Profile"),
        ],

      ),
    );
  }
}
class CoffeeCard extends StatefulWidget {
  final String title;
  final String price;
  final String imageUrl;
  final double rating;
  final String description;
  final int available_qty;
  final List<String> sizes_price;
  final List<String> sizes;
  final Map<String, dynamic> userData;

  const CoffeeCard({
    Key? key,
    required this.title,
    required this.price,
    required this.imageUrl,
    required this.description,
    required this.available_qty,
    required this.rating,
    required this.userData,
    required this.sizes,
    required this.sizes_price,
  }) : super(key: key);

  @override
  State<CoffeeCard> createState() => _CoffeeCardState();
}

class _CoffeeCardState extends State<CoffeeCard> {
  bool _isFavorited = false;

  List<Map<String, dynamic>> favoriteProducts = [];


  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _setFavorite(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = prefs.getStringList('favorites') ?? [];

    if (value) {
      // Create a Map of full product info
      final product = {
        'title': widget.title,
        'imageUrl': widget.imageUrl,
        'price': widget.price,
        'description': widget.description,
        'rating': widget.rating.toString(),
        'available_qty': widget.available_qty.toString(),
        // Optional: add sizes and sizes_price as JSON string or skip for now
      };

      // Check if already exists (to avoid duplicate)
      bool alreadyExists = favorites.any((item) {
        final decoded = jsonDecode(item);
        return decoded['title'] == widget.title;
      });

      if (!alreadyExists) {
        favorites.add(jsonEncode(product));
      }
    } else {
      // Remove the item from favorites
      favorites.removeWhere((item) {
        final decoded = jsonDecode(item);
        return decoded['title'] == widget.title;
      });
    }

    await prefs.setStringList('favorites', favorites);
    setState(() {
      _isFavorited = value;
    });
  }
  Future<void> _loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    final favorites = prefs.getStringList('favorites') ?? [];

    List<Map<String, String>> loadedFavorites = [];

    for (var item in favorites) {
      try {
        final decoded = jsonDecode(item);
        // Ensure all keys are strings
        loadedFavorites.add({
          'title': decoded['title'] ?? '',
          'imageUrl': decoded['imageUrl'] ?? '',
          'price': decoded['price'] ?? '0.0',
        });
      } catch (e) {
        print("Error decoding favorite item: $e");
      }
    }

    setState(() {
      favoriteProducts = loadedFavorites;
    });
  }


  Widget buildStarWithNumber(double rating) {
    IconData starIcon;
    if (rating >= 4.5) {
      starIcon = Icons.star;
    } else if (rating >= 3.0) {
      starIcon = Icons.star_half;
    } else {
      starIcon = Icons.star_border;
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(starIcon, color: Colors.orange, size: 18),
        const SizedBox(width: 4),
        Text(
          rating.toStringAsFixed(1),
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
      ),
      color: Colors.white,
      child: Container(
        width:  MediaQuery.of(context).size.width,
        decoration: BoxDecoration(
          color: Colors.white10,
          borderRadius: BorderRadius.circular(15),
        ),
        padding: const EdgeInsets.all(10),
        margin: const EdgeInsets.symmetric(horizontal: 8),
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: CachedNetworkImage(
                        imageUrl: widget.imageUrl,
                        fit: BoxFit.cover,
                        height: 120,
                        width: double.infinity,
                        placeholder: (context, url) => Shimmer.fromColors(
                          baseColor: Colors.grey.shade300,
                          highlightColor: Colors.grey.shade100,
                          child: Container(
                            height: 120,
                            width: double.infinity,
                            color: Colors.white,
                          ),
                        ),
                        errorWidget: (context, url, error) => const Icon(Icons.image_not_supported),
                      ),
                    ),


                    Positioned(
                      top: 8,
                      right: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: buildStarWithNumber(widget.rating),
                      ),
                    ),
                    Column(
                      children: [
                        IconButton(
                          icon: _isFavorited
                              ? const Icon(Icons.favorite, color: Colors.red)
                              : const Icon(Icons.favorite_border),
                          onPressed: () {
                            _setFavorite(!_isFavorited);
                          },
                        )
                      ],
                    )
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  widget.title,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Text(
                  "with Chocolate",
                  style: TextStyle(color: Colors.black, fontSize: 18),
                ),
                const SizedBox(height: 10),
                Text(
                  "\$${widget.price}",
                  style: const TextStyle(
                    color: Colors.brown,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            Positioned(
              bottom: 3,
              right:1 ,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.orangeAccent,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: IconButton(
                  icon: const Icon(Icons.add, color: Colors.white, size: 18),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CoffeeDetailPage(
                          userData: widget.userData,
                          product: Product(
                            title: widget.title,
                            price: double.parse(widget.price),
                            imageUrl: widget.imageUrl,
                            rating: widget.rating,
                            categoryId: 0,
                            description: widget.description,
                            sizes: widget.sizes,
                            available_qty: widget.available_qty,
                            sizes_price: widget.sizes_price,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}