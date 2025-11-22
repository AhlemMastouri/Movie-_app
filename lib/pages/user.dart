import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
Future<void> supprimer_user(String uid) async {
  try {
    await FirebaseFirestore.instance.collection('users').doc(uid).delete();
    print("Utilisateur supprimé avec succès !");
  } catch (e) {
    print("Erreur lors de la suppression : $e");
  }
}

class UserPage extends StatefulWidget {
  const UserPage({super.key});

  @override
  State<UserPage> createState() => _UserPageState();
}

class _UserPageState extends State<UserPage> {
  String searchQuery = "";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Liste des Utilisateurs"),
        backgroundColor: Colors.deepPurple,
      ),
      body: Column(
        children: [
          // Champ de recherche
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: TextField(
              onChanged: (value) {
                setState(() {
                  searchQuery = value.toLowerCase();
                });
              },
              decoration: InputDecoration(
                labelText: "Rechercher un utilisateur",
                suffixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('users')
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text("Aucun utilisateur trouvé"));
                }

                // Récupération + filtrage
                final allUsers = snapshot.data!.docs
                    .map((doc) => doc.data() as Map<String, dynamic>)
                    .toList();

                final filteredUsers = allUsers.where((user) {
                  final name = user['nom']?.toString().toLowerCase() ?? '';
                  final prenom = user['prenom']?.toString().toLowerCase() ?? '';
                  return name.contains(searchQuery) ||
                      prenom.contains(searchQuery);
                }).toList();

                if (filteredUsers.isEmpty) {
                  return const Center(
                      child: Text("Aucun utilisateur correspondant"));
                }

                return ListView.builder(
                  itemCount: filteredUsers.length,
                  itemBuilder: (context, index) {
                    final user = filteredUsers[index];

                    return Card(
                      margin: const EdgeInsets.all(12),
                      elevation: 4,
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Row(
                          children: [
                            // Photo de profil
                            CircleAvatar(
                              radius: 30,
                              backgroundImage: (user['photoUrl'] != null &&
                                  user['photoUrl'] != "")
                                  ? NetworkImage(user['photoUrl'])
                                  : null,
                              child: (user['photoUrl'] == null ||
                                  user['photoUrl'] == "")
                                  ? const Icon(Icons.person, size: 30)
                                  : null,
                            ),

                            const SizedBox(width: 15),

                            // Infos utilisateur
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "${user['prenom'] ?? ''} ${user['nom'] ?? ''}",
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text("Email : ${user['email'] ?? 'N/A'}"),
                                  Text("Âge : ${user['age'] ?? 'N/A'}"),
                                 
                                ],
                              ),
                            ),
                            ElevatedButton(
                              onPressed: () {
                                supprimer_user(user['uid']); // fonction appelée au clic
                              },
                              child: const Icon(Icons.delete),
                            )

                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
