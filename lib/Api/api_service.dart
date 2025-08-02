import 'package:dio/dio.dart';
import '../models/pokemon_model.dart';

class ApiService {
  final Dio _dio = Dio();
  final String baseUrl = 'https://pokeapi.co/api/v2/pokemon';

  Future<List<PokemonModel>> fetchPokemons(int offset, int limit) async {
    final res = await _dio.get('$baseUrl?offset=$offset&limit=$limit');
    List results = res.data['results'];
    return results.map((e) => PokemonModel.fromJson(e)).toList();
  }
}
