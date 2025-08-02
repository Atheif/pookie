import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/pokemon_model.dart';

class FavoritesProvider with ChangeNotifier {
  final List<String> _favoriteIds = [];
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  List<String> get favoriteIds => _favoriteIds;

  bool isFavorite(String id) => _favoriteIds.contains(id);

  Future<void> fetchFavorites() async {
    final user = _auth.currentUser;
    if (user == null) return;

    final snapshot = await _firestore
        .collection('users')
        .doc(user.uid)
        .collection('favorites')
        .get();

    _favoriteIds.clear();
    _favoriteIds.addAll(snapshot.docs.map((doc) => doc.id));
    notifyListeners();
  }

  void toggleFavorite(PokemonModel pokemon) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final favRef = FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .collection('favorites')
        .doc(pokemon.id);

    final favSnapshot = await favRef.get();

    if (favSnapshot.exists) {
      await favRef.delete();
      _favoriteIds.remove(pokemon.id);
    } else {
      await favRef.set({
        'id': pokemon.id,
        'name': pokemon.name,
        'url': pokemon.url,
        'description': pokemon.description,
        'types': pokemon.types,
        'imageUrl': pokemon.imageUrl,
        'colorHex': Colors.amber.shade100.value,
      });
      _favoriteIds.add(pokemon.id);
    }

    notifyListeners(); // <-- THIS WAS MISSING
  }
}
