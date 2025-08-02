import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../providers/pokemon_provider.dart';
import '../../providers/favorites_provider.dart'; // Add this import
import '../../models/pokemon_model.dart';
import 'detail_view.dart';
import 'favorites_view.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    // Delayed call after first frame
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<PokemonProvider>(context, listen: false);
      provider.fetchInitialPokemons();
    });

    _scrollController.addListener(() {
      final provider = Provider.of<PokemonProvider>(context, listen: false);
      if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 300) {
        provider.fetchMore();
      }
    });
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F8),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ❤️ Favorites Icon on Top-Right
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const FavoritesView()),
                          );
                        },
                        child: Container(
                          margin: const EdgeInsets.only(top: 10, bottom: 8),
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 4,
                                offset: const Offset(2, 2),
                              )
                            ],
                          ),
                          child: const Icon(Icons.favorite, color: Colors.red),
                        ),
                      ),
                    ],
                  ),

                  // 🔤 Title
                  Text(
                    'Pokédex',
                    style: GoogleFonts.poppins(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: const Color(0xFF2D3152),
                    ),
                  ),

                  const SizedBox(height: 4),

                  // 🔍 Subtitle
                  Text(
                    'Search for a Pokémon by name or using its National Pokédex number.',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      color: Colors.grey[700],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // 🔍 Search bar + filter icon
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      decoration: InputDecoration(
                        hintText: 'Name or number',
                        prefixIcon: const Icon(Icons.search),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding:
                        const EdgeInsets.symmetric(vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    height: 50,
                    width: 50,
                    decoration: BoxDecoration(
                      color: const Color(0xFF2D3152),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.tune, color: Colors.white),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // 🧩 Pokémon Grid with API data
              Expanded(
                child: Consumer<PokemonProvider>(
                  builder: (context, provider, _) {
                    if (provider.isLoading && provider.pokemons.isEmpty) {
                      return const Center(child: CircularProgressIndicator());
                    } else if (provider.pokemons.isEmpty) {
                      return const Center(child: Text('No Pokémon found'));
                    } else {
                      return GridView.builder(
                        controller: _scrollController,
                        itemCount: provider.pokemons.length + (provider.isFetchingMore ? 1 : 0),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 3 / 4,
                        ),
                        itemBuilder: (context, index) {
                          if (index < provider.pokemons.length) {
                            final pokemon = provider.pokemons[index];
                            final bgColor = _getCardColor(index);

                            return buildPokemonCard(
                              context: context,
                              pokemon: pokemon,
                              name: capitalize(pokemon.name),
                              id: pokemon.id,
                              color: bgColor,
                              imageUrl: pokemon.imageUrl,
                            );
                          } else {
                            return const Padding(
                              padding: EdgeInsets.all(16.0),
                              child: Center(child: CircularProgressIndicator()),
                            );
                          }
                        },
                      );
                    }
                  },
                ),
              )

            ],
          ),
        ),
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


  // 🌈 Optional: Assign card colors for variety
  Color _getCardColor(int index) {
    const colors = [
      Color(0xFFD4ECE1),
      Color(0xFFCBE8F0),
      Color(0xFFF9D9C5),
      Color(0xFFF7C8C8),
      Color(0xFFEAD7F4),
    ];
    return colors[index % colors.length];
  }

  String capitalize(String s) => s[0].toUpperCase() + s.substring(1);
}
