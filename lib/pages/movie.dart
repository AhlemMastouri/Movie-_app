import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class MovieDetailsPage extends StatelessWidget {
  final Map<String, dynamic> movie;

  const MovieDetailsPage({super.key, required this.movie});

  // Map pour convertir genre_ids en noms
  final Map<int, String> genreMap = const {
    28: "Action",
    12: "Aventure",
    16: "Animation",
    35: "Comédie",
    80: "Crime",
    99: "Documentaire",
    18: "Drame",
    10751: "Familial",
    14: "Fantasy",
    36: "Histoire",
    27: "Horreur",
    10402: "Musique",
    9648: "Mystère",
    10749: "Romance",
    878: "Science-Fiction",
    10770: "Téléfilm",
    53: "Thriller",
    10752: "Guerre",
    37: "Western",
  };

  Future<bool> addtodatabas() async {
    try {
      // Vérifier si le film existe déjà dans Firestore (ici on utilise le titre)
      final querySnapshot = await FirebaseFirestore.instance
          .collection('movies')
          .where('title', isEqualTo: movie['title'] ?? '')
          .get();

      if (querySnapshot.docs.isNotEmpty) {
        print("Le film existe déjà dans Firestore !");
        return false; // ou true si tu veux considérer comme un "succès"
      }

      // Ajouter le film si non existant
      await FirebaseFirestore.instance.collection('movies').add({
        'title': movie['title'] ?? '',
        'overview': movie['overview'] ?? '',
        'poster_path': movie['poster_path'] ?? '',
        'release_date': movie['release_date'] ?? '',
        'vote_average': (movie['vote_average'] ?? 0).toDouble(),
        'vote_count': (movie['vote_count'] ?? 0).toInt(),
        'popularity': (movie['popularity'] ?? 0).toDouble(),
        'original_language': movie['original_language'] ?? '',
        'genre_ids': List<int>.from(movie['genre_ids'] ?? []),
        'addedAt': FieldValue.serverTimestamp(),
      });

      print("Film ajouté à Firestore !");
      return true;
    } catch (e, stackTrace) {
      print("Erreur lors de l'ajout : $e");
      print(stackTrace);
      return false;
    }
  }


  @override
  Widget build(BuildContext context) {
    final posterPath = movie['poster_path'];
    final imageUrl = posterPath != null
        ? "https://image.tmdb.org/t/p/w500$posterPath"
        : null;


    List<String> genres = [];
    if (movie['genre_ids'] != null) {
      genres = (movie['genre_ids'] as List)
          .map((id) => genreMap[id] ?? "Inconnu")
          .toList();
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(movie['title'] ?? "Détails du film"),
        backgroundColor: Colors.deepPurple,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Poster
            if (imageUrl != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  imageUrl,
                  height: 350,
                  fit: BoxFit.cover,
                ),
              ),
            const SizedBox(height: 20),

            // Titre
            Text(
              movie['title'] ?? "Titre inconnu",
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 10),

            // Genres
            if (genres.isNotEmpty)
              Wrap(
                spacing: 6,
                children: genres
                    .map((g) => Chip(
                  label: Text(g),
                  backgroundColor: Colors.deepPurple.shade100,
                ))
                    .toList(),
              ),
            const SizedBox(height: 10),

            // Description
            Text(
              movie['overview'] ?? "Pas de description disponible.",
              style: const TextStyle(fontSize: 16),
              textAlign: TextAlign.justify,
            ),
            const SizedBox(height: 20),

            // Infos supplémentaires
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(
                  children: [
                    const Icon(Icons.star, color: Colors.amber),
                    Text("Note : ${(movie['vote_average'] ?? 0).toString()}"),
                  ],
                ),
                Column(
                  children: [
                    const Icon(Icons.people),
                    Text("Votes : ${(movie['vote_count'] ?? 0).toString()}"),
                  ],
                ),
                Column(
                  children: [
                    const Icon(Icons.calendar_today, color: Colors.green),
                    Text("${movie['release_date'] ?? 'NC'}"),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 10),

            // Popularité et langue
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(
                  children: [
                    const Icon(Icons.whatshot, color: Colors.red),
                    Text("Pop : ${(movie['popularity'] ?? 0).toString()}"),
                  ],
                ),
                Column(
                  children: [
                    const Icon(Icons.language, color: Colors.blue),
                    Text(
                        "${(movie['original_language'] ?? 'NC').toString().toUpperCase()}"),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),

            // Bouton Ajouter à Firestore
            ElevatedButton(
              onPressed: () async {
                bool success = await addtodatabas();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(success
                        ? 'Film ajouté à Firestore !'
                        : 'Erreur lors de l\'ajout.'),
                    duration: const Duration(seconds: 2),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurpleAccent,
                padding:
                const EdgeInsets.symmetric(horizontal: 50, vertical: 20),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                "Ajouter à la base de données",
                style: TextStyle(
                    fontSize: 18,
                    color: Colors.black,
                    fontWeight: FontWeight.bold),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
