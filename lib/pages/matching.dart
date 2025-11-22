import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  String uid;
  String nom;
  String prenom;
  List<String> favoris;
  bool active;

  UserModel({
    required this.uid,
    required this.nom,
    required this.prenom,
    required this.favoris,
    required this.active,
  });

  factory UserModel.fromMap(Map<String, dynamic> map, String uid) {
    return UserModel(
      uid: uid,
      nom: map['nom'] ?? '',
      prenom: map['prenom'] ?? '',
      favoris: List<String>.from(map['favoris'] ?? []),
      active: map['active'] ?? true,
    );
  }
}

class MatchingPage extends StatefulWidget {
  final String currentUid;

  const MatchingPage({super.key, required this.currentUid});

  @override
  State<MatchingPage> createState() => _MatchingPageState();
}

class _MatchingPageState extends State<MatchingPage> {
  UserModel? currentUser;
  List<Map<String, dynamic>> matches = [];

  @override
  void initState() {
    super.initState();
    fetchUsersAndMatch();
  }

  double calculerMatch(List<String> favorisA, List<String> favorisB) {
    int communs = favorisA.where((film) => favorisB.contains(film)).length;
    if (favorisA.isEmpty) return 0;
    return (communs / favorisA.length) * 100;
  }

  Future<void> fetchUsersAndMatch() async {
    final snapshot = await FirebaseFirestore.instance.collection('users').get();

    // Récupération de l'utilisateur courant
    final currentDoc = snapshot.docs.firstWhere((doc) => doc.id == widget.currentUid);
    currentUser = UserModel.fromMap(currentDoc.data() as Map<String, dynamic>, currentDoc.id);

    List<Map<String, dynamic>> tempMatches = [];

    for (var doc in snapshot.docs) {
      if (doc.id == widget.currentUid) continue;
      UserModel user = UserModel.fromMap(doc.data() as Map<String, dynamic>, doc.id);

      if (!user.active) continue; // ignorer les désactivés

      double taux = calculerMatch(currentUser!.favoris, user.favoris);
      if (taux >= 75) {
        tempMatches.add({'user': user, 'taux': taux});
      }
    }

    setState(() {
      matches = tempMatches;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (currentUser == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(title: const Text("Matching Utilisateurs"),
      backgroundColor: Colors.deepPurple,),

      body: matches.isEmpty
          ? const Center(child: Text("Aucun utilisateur compatible"))
          : ListView.builder(
        itemCount: matches.length,
        itemBuilder: (context, index) {
          final user = matches[index]['user'] as UserModel;
          final taux = matches[index]['taux'] as double;

          return ListTile(
            leading: CircleAvatar(child: Text(user.prenom[0])),
            title: Text("${user.prenom} ${user.nom}"),
            subtitle: Text("Match: ${taux.toStringAsFixed(1)}%"),
          );
        },
      ),
    );
  }
}
