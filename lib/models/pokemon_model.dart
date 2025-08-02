class PokemonModel {
  final String id;
  final String name;
  final String url;
  final String? description;
  final List<String> types;

  PokemonModel({
    required this.id,
    required this.name,
    required this.url,
    this.description,
    required this.types,
  });

  factory PokemonModel.fromJson(Map<String, dynamic> json) {
    final url = json['url'] as String;
    final idFromUrl = url.split('/')[6]; // safe: ["https:", "", "pokeapi.co", ..., "pokemon", "1", ""]

    return PokemonModel(
      id: idFromUrl,
      name: json['name'],
      url: url,
      description: json['description'],
      types: (json['types'] as List?)?.cast<String>() ?? [],
    );
  }

  String get imageUrl =>
      'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/$id.png';
}
