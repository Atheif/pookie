import 'package:flutter/foundation.dart';
import '../Api/api_service.dart';
import '../models/pokemon_model.dart';

class PokemonProvider with ChangeNotifier {
  final ApiService _apiService = ApiService();

  List<PokemonModel> pokemons = [];
  bool isLoading = false; // for initial fetch
  bool isFetchingMore = false; // for scroll-based fetch
  int offset = 0;
  final int limit = 20;

  bool _isInitialized = false;

  void init() {
    if (!_isInitialized) {
      _isInitialized = true;
      fetchInitialPokemons();
    }
  }

  Future<void> fetchInitialPokemons() async {
    isLoading = true;
    notifyListeners();

    final newPokemons = await _apiService.fetchPokemons(offset, limit);
    pokemons.addAll(newPokemons);
    offset += limit;

    isLoading = false;
    notifyListeners();
  }

  Future<void> fetchMore() async {
    if (isFetchingMore) return;

    isFetchingMore = true;
    notifyListeners();

    final more = await _apiService.fetchPokemons(offset, limit);
    pokemons.addAll(more);
    offset += limit;

    isFetchingMore = false;
    notifyListeners();
  }
}
