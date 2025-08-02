import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../models/pokemon_model.dart';

class PokemonDetailView extends StatefulWidget {
  final PokemonModel pokemon;
  final Color cardColor;

  const PokemonDetailView({super.key, required this.pokemon, required this.cardColor,});

  @override
  State<PokemonDetailView> createState() => _PokemonDetailViewState();
}

class _PokemonDetailViewState extends State<PokemonDetailView> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool isFavorite = false;

  @override
  void initState() {
    _tabController = TabController(length: 5, vsync: this);
    super.initState();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pokemon = widget.pokemon;

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const BackButton(color: Colors.black),
        centerTitle: true,
        title: Column(
          children: [
            Text(
              pokemon.name,
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            Text(
              '#${pokemon.id.padLeft(3, '0')}',
              style: GoogleFonts.poppins(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(
              isFavorite ? Icons.favorite : Icons.favorite_border,
              color: isFavorite ? Colors.red : Colors.grey,
            ),
            onPressed: () {
              setState(() {
                isFavorite = !isFavorite;
              });
            },
          )
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 8),
          // Pokémon image with rounded background
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 24),
            decoration: BoxDecoration(
              color: widget.cardColor,// Adjust based on type
              borderRadius: BorderRadius.circular(24),
            ),
            padding: const EdgeInsets.all(13),
            child: Image.network(
              pokemon.imageUrl,
              height: 300,
              width: MediaQuery.of(context).size.width,
              fit: BoxFit.contain,
            ),
          ),
          const SizedBox(height: 16),

          // Tabs
          TabBar(
            controller: _tabController,
            labelColor: Colors.black,
            unselectedLabelColor: Colors.grey,
            indicatorColor: Colors.black,
            isScrollable: true,

            // Selected tab text style
            labelStyle: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.2,
            ),

            // Unselected tab text style
            unselectedLabelStyle: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.3,
            ),

            tabs: const [
              Tab(text: "Forms"),
              Tab(text: "Detail"),
              Tab(text: "Types"),
              Tab(text: "Stats"),
              Tab(text: "Weakness"),
            ],
          ),

          const SizedBox(height: 8),

          // Tab content
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildFormsTab(pokemon),
                _buildDetailTab(pokemon),
                _buildTypesTab(pokemon),
                _buildStatsTab(pokemon),
                _buildWeaknessTab(pokemon),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormsTab(PokemonModel pokemon) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(

        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Example thumbnails
          Row(
            children: [
              _formImage(pokemon.imageUrl),
              const SizedBox(width: 8),
              _formImage(pokemon.imageUrl),
              const SizedBox(width: 8),
              _formImage(pokemon.imageUrl, greyed: true),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            "Mega Evolution",
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            "In order to support its flower, which has grown larger due to Mega Evolution, its back and legs have become stronger.",
            style: GoogleFonts.poppins(fontSize: 15, color: Colors.black87),
          ),
        ],
      ),
    );
  }

  Widget _formImage(String url, {bool greyed = false}) {
    return Container(
      height: 90,
      width: 90,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: greyed ? Colors.grey.shade200 : const Color(0xFFEAF7F1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Image.network(url),
    );
  }

  Widget _buildDetailTab(PokemonModel pokemon) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Text(
        pokemon.description ?? "No description available.",
        style: GoogleFonts.poppins(fontSize: 14),
      ),
    );
  }

  Widget _buildTypesTab(PokemonModel pokemon) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Wrap(
        spacing: 10,
        children: pokemon.types.map((type) {
          return Chip(
            label: Text(type),
            backgroundColor: Colors.tealAccent.shade100,
          );
        }).toList(),
      ),
    );
  }

  Widget _buildStatsTab(PokemonModel pokemon) {
    return const Center(child: Text("Stats coming soon..."));
  }

  Widget _buildWeaknessTab(PokemonModel pokemon) {
    return const Center(child: Text("Weaknesses coming soon..."));
  }
}
