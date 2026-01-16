import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MainApp());
}

/// helper function สำหรับดึง Pokémon ID จาก URL
String getPokemonId(String url) {
  final parts = url.split('/');
  return parts[parts.length - 2];
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: PokemonListScreen(),
    );
  }
}

//
// =======================
// 1st Screen : Pokemon List
// =======================
//
class PokemonListScreen extends StatefulWidget {
  const PokemonListScreen({super.key});

  @override
  State<PokemonListScreen> createState() => _PokemonListScreenState();
}

class _PokemonListScreenState extends State<PokemonListScreen> {
  List<dynamic> pokemons = [];
  int offset = 0;
  final int limit = 20;
  bool isLoading = false;
  bool isGrid = false;

  @override
  void initState() {
    super.initState();
    fetchPokemon();
  }

  Future<void> fetchPokemon() async {
    if (isLoading) return;
    isLoading = true;

    final url = Uri.parse(
      'https://pokeapi.co/api/v2/pokemon?limit=$limit&offset=$offset',
    );

    final response = await http.get(url);
    final jsonData = jsonDecode(response.body);

    setState(() {
      pokemons.addAll(jsonData['results']);
      offset += limit;
    });

    isLoading = false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pokedex'),
        actions: [
          IconButton(
            icon: Icon(isGrid ? Icons.list : Icons.grid_view),
            onPressed: () {
              setState(() {
                isGrid = !isGrid;
              });
            },
          ),
        ],
      ),
      body: isGrid ? buildGridView() : buildListView(),
    );
  }

  /// ---------- LIST VIEW ----------
  Widget buildListView() {
    return ListView.builder(
      itemCount: pokemons.length + 1,
      itemBuilder: (context, index) {
        if (index == pokemons.length) {
          return loadMoreButton();
        }

        final pokemon = pokemons[index];
        final id = getPokemonId(pokemon['url']);

        return ListTile(
          leading: Hero(
            tag: id,
            child: Image.network(
              'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/$id.png',
              width: 50,
            ),
          ),
          title: Text(
            '#$id ${pokemon['name']}',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => PokemonDetailScreen(
                  id: id,
                  name: pokemon['name'],
                ),
              ),
            );
          },
        );
      },
    );
  }

  /// ---------- GRID VIEW ----------
  Widget buildGridView() {
    return GridView.builder(
      padding: const EdgeInsets.all(8),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1,
      ),
      itemCount: pokemons.length + 1,
      itemBuilder: (context, index) {
        if (index == pokemons.length) {
          return loadMoreButton();
        }

        final pokemon = pokemons[index];
        final id = getPokemonId(pokemon['url']);

        return GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => PokemonDetailScreen(
                  id: id,
                  name: pokemon['name'],
                ),
              ),
            );
          },
          child: Card(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Hero(
                  tag: id,
                  child: Image.network(
                    'https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/$id.png',
                    width: 80,
                  ),
                ),
                const SizedBox(height: 8),
                Text('#$id'),
                Text(
                  pokemon['name'],
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget loadMoreButton() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: ElevatedButton(
        onPressed: fetchPokemon,
        child: const Text('Load more'),
      ),
    );
  }
}

//
// =======================
// 2nd Screen : Pokemon Detail
// =======================
//
class PokemonDetailScreen extends StatefulWidget {
  final String id;
  final String name;

  const PokemonDetailScreen({
    super.key,
    required this.id,
    required this.name,
  });

  @override
  State<PokemonDetailScreen> createState() => _PokemonDetailScreenState();
}

class _PokemonDetailScreenState extends State<PokemonDetailScreen> {
  Map<String, dynamic>? detail;

  @override
  void initState() {
    super.initState();
    fetchDetail();
  }

  Future<void> fetchDetail() async {
    final url =
        Uri.parse('https://pokeapi.co/api/v2/pokemon/${widget.id}');
    final response = await http.get(url);
    setState(() {
      detail = jsonDecode(response.body);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (detail == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(widget.name)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Hero(
                tag: widget.id,
                child: Image.network(
                  detail!['sprites']['front_default'],
                  width: 160,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                widget.name.toUpperCase(),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 10),
              Text('Height: ${detail!['height']}'),
              Text('Weight: ${detail!['weight']}'),
              const SizedBox(height: 16),
              const Text(
                'Types',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              Wrap(
                spacing: 8,
                children: detail!['types']
                    .map<Widget>(
                      (t) => Chip(
                        label: Text(t['type']['name']),
                      ),
                    )
                    .toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
