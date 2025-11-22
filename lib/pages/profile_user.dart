import 'dart:io';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:movieapp/pages/home.dart';
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final currentUser = FirebaseAuth.instance.currentUser!;
  Map<String, dynamic>? userData;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final doc = await FirebaseFirestore.instance.collection('users').doc(currentUser.uid).get();
    if (doc.exists) {
      setState(() => userData = doc.data());
    }
  }

  Future<void> _showEditForm() async {
    File? _image;
    final nomController = TextEditingController(text: userData!['nom']);
    final prenomController = TextEditingController(text: userData!['prenom']);
    final ageController = TextEditingController(text: userData!['age'].toString());
    bool _isLoading = false;

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          backgroundColor: Colors.white,
          title: const Center(
            child: Text("Modifier Profil", style: TextStyle(fontWeight: FontWeight.bold)),
          ),
          content: SingleChildScrollView(
            child: Column(
              children: [
                GestureDetector(
                  onTap: () async {
                    final XFile? pickedFile = await _picker.pickImage(source: ImageSource.gallery, maxWidth: 600);
                    if (pickedFile != null) setState(() => _image = File(pickedFile.path));
                  },
                  child: CircleAvatar(
                    radius: 50,
                    backgroundImage: _image != null
                        ? FileImage(_image!)
                        : (userData!['photoUrl'] != null && userData!['photoUrl'] != ""
                        ? NetworkImage(userData!['photoUrl'])
                        : const AssetImage('assets/default_user.png')) as ImageProvider,
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: nomController,
                  decoration: InputDecoration(
                    labelText: "Nom",
                    filled: true,
                    fillColor: Colors.grey[100],
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: prenomController,
                  decoration: InputDecoration(
                    labelText: "Prénom",
                    filled: true,
                    fillColor: Colors.grey[100],
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: ageController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: "Âge",
                    filled: true,
                    fillColor: Colors.grey[100],
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Annuler"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: _isLoading
                  ? null
                  : () async {
                setState(() => _isLoading = true);
                try {
                  String? imageUrl = userData!['photoUrl'];
                  if (_image != null) {
                    String fileName = DateTime.now().millisecondsSinceEpoch.toString();
                    Reference ref = FirebaseStorage.instance.ref().child("profile_images").child(fileName);
                    TaskSnapshot snapshot = await ref.putFile(_image!);
                    imageUrl = await snapshot.ref.getDownloadURL();
                  }

                  await FirebaseFirestore.instance.collection('users').doc(currentUser.uid).update({
                    'nom': nomController.text.trim(),
                    'prenom': prenomController.text.trim(),
                    'age': int.tryParse(ageController.text.trim()) ?? 0,
                    'photoUrl': imageUrl,
                  });

                  await currentUser.updateDisplayName("${prenomController.text.trim()} ${nomController.text.trim()}");
                  if (imageUrl != null) await currentUser.updatePhotoURL(imageUrl);

                  Navigator.pop(context); // Fermer le dialog
                  _loadUserData(); // Recharger le profil
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Profil mis à jour ✅")));
                } catch (e) {
                  setState(() => _isLoading = false);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Erreur: $e")));
                }
              },
              child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text("Enregistrer"),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _signOut() async {
    await FirebaseAuth.instance.signOut();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const HomePage()),
    );
  }


  @override
  Widget build(BuildContext context) {
    if (userData == null) return const Center(child: CircularProgressIndicator());

    return Scaffold(
      appBar: AppBar(title: const Text("Mon Profil"), backgroundColor: Colors.deepPurple),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 30),
        child: Column(
          children: [
            GestureDetector(
              onTap: _showEditForm,
              child: CircleAvatar(
                radius: 60,
                backgroundImage: (userData!['photoUrl'] != null && userData!['photoUrl'] != ""
                    ? NetworkImage(userData!['photoUrl'])
                    : const AssetImage('assets/default_user.png')) as ImageProvider,
              ),
            ),
            const SizedBox(height: 12),
            Text("${userData!['prenom']} ${userData!['nom']}", style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text("Âge: ${userData!['age']}", style: const TextStyle(fontSize: 16, color: Colors.grey)),
            const SizedBox(height: 30),
            ElevatedButton.icon(
              onPressed: _showEditForm,
              icon: const Icon(Icons.edit),
              label: const Text("Modifier Profil"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurpleAccent,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: _signOut,
              icon: const Icon(Icons.logout),
              label: const Text("Déconnexion"),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                minimumSize: const Size(double.infinity, 50),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
