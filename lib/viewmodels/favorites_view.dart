import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../providers/favorites_provider.dart';
import '../../models/pokemon_model.dart';
import 'detail_view.dart';

class FavoritesView extends StatelessWidget {
  const FavoritesView({super.key,});


  @override
  Widget build(BuildContext context) {

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const Center(child: Text("Not logged in"));

    final favRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('favorites');

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Favorites'),
      ),
      body: StreamBuilder(
        stream: favRef.snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return const Center(child: CircularProgressIndicator());
          final docs = snapshot.data!.docs;
          if (docs.isEmpty)
            return const Center(child: Text('No favorites yet.'));

          return GridView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 3 / 4,
            ),
            itemBuilder: (context, index) {
              final data = docs[index].data();
              final pokemon = PokemonModel(
                id: data['id'] ?? '',
                name: data['name'],
                url: data['url'],
                description: data['description'],
                types: (data['types'] as List?)?.cast<String>() ?? [],
              );


              return buildPokemonCard(
                context: context,
                pokemon: pokemon,
                color: Colors.amber.shade100,
                imageUrl: data['imageUrl'],
                name: (pokemon.name),
               id: pokemon.id,
              );
            },
          );
        },
      ),
    );
  }

  Widget buildPokemonCard({
    required BuildContext context,
    required PokemonModel pokemon,
    required String name,
    required String id,
    required Color color,
    required String imageUrl,
  }) {
    return Consumer<FavoritesProvider>(
      builder: (context, favProvider, _) {
        final isFav = favProvider.isFavorite(pokemon.id);

        return GestureDetector(
          onTap: () {
            // Navigate to detail page
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => PokemonDetailView(pokemon: pokemon,cardColor: color,), // Replace with your detail page
              ),
            );
          },
          child: Stack(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.all(12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.network(
                      imageUrl,
                      height: 150,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      name,
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                        color: const Color(0xFF2D3152),
                      ),
                    ),
                    Text(
                      '#${id.padLeft(3, '0')}',
                      style: GoogleFonts.poppins(
                        color: Colors.grey[600],
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),

              // Favorite icon – excluded from main tap area
              Positioned(
                top: 8,
                right: 8,
                child: GestureDetector(
                  onTap: () {
                    favProvider.toggleFavorite(pokemon); // Pass card color if required
                  },
                  child: Icon(
                    isFav ? Icons.favorite : Icons.favorite_border,
                    color: isFav ? Colors.red : Colors.grey,
                    size: 24,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }


}