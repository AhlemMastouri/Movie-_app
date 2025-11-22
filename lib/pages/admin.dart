import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:movieapp/pages/movie.dart';

class AdminPage extends StatefulWidget {
  const AdminPage({super.key});

  @override
  State<AdminPage> createState() => _AdminPageState();
}

class _AdminPageState extends State<AdminPage> {
  final String apiKey = 'e483fb31c5c42b2aab183aa96c6069b9';
  List<Map<String, dynamic>> movies = [];
  List<Map<String, dynamic>> filteredMovies = [];
  bool isLoading = true;
  int currentPage = 1;
  bool isLoadingMore = false;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    fetchMovies();

    // Scroll listener pour le scroll infini
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 100 &&
          !isLoadingMore) {
        loadMoreMovies();
      }
    });
  }

  Future<void> fetchMovies({int page = 1}) async {
    final url = Uri.parse(
        'https://api.themoviedb.org/3/movie/popular?api_key=$apiKey&language=fr-FR&page=$page');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final List results = data['results'];
      setState(() {
        final newMovies = results
            .map<Map<String, dynamic>>((movie) => movie as Map<String, dynamic>)
            .toList();
        if (page == 1) {
          movies = newMovies;
        } else {
          movies.addAll(newMovies);
        }
        filteredMovies = movies;
        isLoading = false;
        isLoadingMore = false;
      });
    } else {
      setState(() {
        isLoading = false;
        isLoadingMore = false;
      });
      debugPrint('Erreur API: ${response.statusCode}');
    }
  }

  void loadMoreMovies() {
    setState(() {
      isLoadingMore = true;
      currentPage++;
    });
    fetchMovies(page: currentPage);
  }

  void _filterMovies(String query) {
    setState(() {
      filteredMovies = movies
          .where((movie) =>
      (movie['title']?.toString().toLowerCase().contains(query.toLowerCase()) ??
          false))
          .toList();
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("MovieDB"),
        backgroundColor: Colors.deepPurple,
      ),
      body: Column(
        children: [
          // Barre de recherche
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: TextField(
              onChanged: _filterMovies,
              decoration: InputDecoration(
                labelText: "Rechercher un film",
                suffixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          // Grille scrollable
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : filteredMovies.isEmpty
                ? const Center(child: Text("Aucun film trouvé"))
                : GridView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(10),
              gridDelegate:
              const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 0.6,
              ),
              itemCount: filteredMovies.length +
                  (isLoadingMore ? 1 : 0), // loader en bas
              itemBuilder: (context, index) {
                if (index == filteredMovies.length) {
                  return const Center(
                      child: CircularProgressIndicator());
                }

                final movie = filteredMovies[index];
                final posterPath = movie['poster_path'] ?? '';
                final imageUrl = posterPath.isNotEmpty
                    ? 'https://image.tmdb.org/t/p/w500$posterPath'
                    : '';

                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => MovieDetailsPage(movie: movie),
                      ),
                    );
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.deepPurple[50],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        Expanded(
                          child: ClipRRect(
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                            child: posterPath.isNotEmpty
                                ? Image.network(
                              imageUrl,
                              fit: BoxFit.cover,
                              width: double.infinity,
                              errorBuilder: (context, error, stackTrace) {
                                return const Center(child: Icon(Icons.broken_image));
                              },
                            )
                                : const Center(child: Icon(Icons.broken_image, size: 50)),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Text(
                            movie['title'] ?? 'Titre inconnu',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );

              },
            ),
          ),
        ],
      ),
    );
  }
}