import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FilmPage extends StatefulWidget {
  const FilmPage({super.key});

  @override
  State<FilmPage> createState() => _FilmPageState();
}

class _FilmPageState extends State<FilmPage> {
  final String imageBaseUrl = "https://image.tmdb.org/t/p/w200";
  String? currentUserId;

  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      currentUserId = user.uid;

      _ensureUserDocument();
    }
  }

  Future<void> _ensureUserDocument() async {
    final userRef =
    FirebaseFirestore.instance.collection('users').doc(currentUserId);

    final doc = await userRef.get();

    if (!doc.exists) {
      await userRef.set({'favoris': []});
      return;
    }

    // Ajouter la clé si elle manque
    final data = doc.data() as Map<String, dynamic>;
    if (!data.containsKey('favoris')) {
      await userRef.update({'favoris': []});
    }
  }

  /// ⭐ Ajouter / retirer un film des favoris
  Future<void> toggleFavoris(String movieId, bool isFavori) async {
    try {
      final userRef =
      FirebaseFirestore.instance.collection('users').doc(currentUserId);

      if (isFavori) {
        await userRef.update({'favoris': FieldValue.arrayRemove([movieId])});
      } else {
        await userRef.update({'favoris': FieldValue.arrayUnion([movieId])});
      }
    } catch (e) {
      print("Erreur favoris : $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    if (currentUserId == null) {
      return const Scaffold(
        body: Center(child: Text("Utilisateur non connecté")),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Liste des Films"),
        backgroundColor: Colors.deepPurple,
      ),

      /// 📌 1️⃣ Stream des films
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('movies').snapshots(),
        builder: (context, snapshotMovies) {
          if (!snapshotMovies.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final movies = snapshotMovies.data!.docs;

          if (movies.isEmpty) {
            return const Center(child: Text("Aucun film trouvé"));
          }

          /// 📌 2️⃣ Stream du user (favoris)
          return StreamBuilder<DocumentSnapshot>(
            stream: FirebaseFirestore.instance
                .collection('users')
                .doc(currentUserId)
                .snapshots(),
            builder: (context, snapshotUser) {
              if (!snapshotUser.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final userDoc = snapshotUser.data!;
              final data = userDoc.data() as Map<String, dynamic>?;

              // ⭐ Toujours retourner une liste
              final List favoris =
              data?['favoris'] is List ? data!['favoris'] : [];

              return ListView.builder(
                itemCount: movies.length,
                itemBuilder: (context, index) {
                  final movie = movies[index];
                  final movieId = movie.id;

                  final isFavori = favoris.contains(movieId);

                  return Card(
                    margin: const EdgeInsets.all(8),
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Row(
                        children: [
                          if (movie['poster_path'] != null)
                            Image.network(
                              imageBaseUrl + movie['poster_path'],
                              width: 80,
                              height: 120,
                              fit: BoxFit.cover,
                            ),
                          const SizedBox(width: 10),

                          /// 🔥 Titre + bouton favoris
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  movie['title'] ?? "Titre inconnu",
                                  style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 8),

                                ElevatedButton.icon(
                                  onPressed: () async {
                                    await toggleFavoris(movieId, isFavori);

                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          isFavori
                                              ? "Film retiré des favoris"
                                              : "Film ajouté aux favoris",
                                        ),
                                      ),
                                    );
                                  },
                                  icon: Icon(
                                    isFavori
                                        ? Icons.favorite
                                        : Icons.favorite_border,
                                    color: Colors.white,
                                  ),
                                  label: Text(
                                    isFavori ? "Supprimer" : "Favoris",
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor:
                                    isFavori ? Colors.red : Colors.deepPurple,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
