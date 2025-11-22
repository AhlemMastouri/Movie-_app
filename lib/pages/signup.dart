import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:movieapp/pages/user_page.dart'; // adapte le chemin selon ton projet

class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final nomController = TextEditingController();
  final prenomController = TextEditingController();
  final ageController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  File? _image;
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickImage() async {
    final XFile? pickedFile =
    await _picker.pickImage(source: ImageSource.gallery, maxWidth: 600);
    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path);
      });
    }
  }
  Future<void> inscription() async {
    final nom = nomController.text.trim();
    final prenom = prenomController.text.trim();
    final age = ageController.text.trim();
    final email = emailController.text.trim();
    final password = passwordController.text.trim();
    final confirm = confirmPasswordController.text.trim();

    if (nom.isEmpty || prenom.isEmpty || age.isEmpty || email.isEmpty || password.isEmpty || confirm.isEmpty) {
      _showAlert("Tous les champs sont obligatoires");
      return;
    }

    if (password != confirm) {
      _showAlert("Les mots de passe ne correspondent pas");
      return;
    }

    try {
      // 1️⃣ Créer l’utilisateur dans Firebase Auth
      UserCredential userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // 2️⃣ Uploader la photo si elle existe
      String? imageUrl;
      if (_image != null) {
        String fileName = DateTime.now().millisecondsSinceEpoch.toString();
        Reference ref = FirebaseStorage.instance.ref().child("profile_images").child(fileName);
        UploadTask uploadTask = ref.putFile(_image!);
        TaskSnapshot snapshot = await uploadTask;
        imageUrl = await snapshot.ref.getDownloadURL();
      }

      // 3️⃣ Stocker les infos dans Firestore
      await FirebaseFirestore.instance.collection("users").doc(userCredential.user!.uid).set({
        "uid": userCredential.user!.uid,
        "nom": nom,
        "prenom": prenom,
        "age": int.tryParse(age) ?? 0,
        "email": email,
        "photoUrl": imageUrl ?? "",
        "favoris": [],
      });

      // 4️⃣ Mettre à jour le profil Firebase Auth
      await userCredential.user!.updateDisplayName("$prenom $nom");
      if (imageUrl != null) {
        await userCredential.user!.updatePhotoURL(imageUrl);
      }

      // 5️⃣ Redirection vers la page Profil
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainPage()),
      );

    } on FirebaseAuthException catch (e) {
      _showAlert(e.message ?? "Erreur inconnue");
    } catch (e) {
      _showAlert("Erreur: $e");
    }
  }


  void _showAlert(String message, {bool success = false}) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(success ? "Succès" : "Erreur"),
        content: Text(message),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context), child: const Text("Fermer"))
        ],
      ),
    );
  }




@override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Inscription"),
        backgroundColor: Colors.deepPurple,
      ),
      body: Card(
        borderOnForeground: true,
        margin: EdgeInsets.symmetric(vertical: 15, horizontal: 30),
        elevation: 7,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: SingleChildScrollView(
            child: Column(
              children: [
                // 🔹 Nom
                TextField(
                  controller: nomController,
                  decoration: InputDecoration(
                    labelText: "Nom",
                    labelStyle: const TextStyle(color: Colors.black),
                    hintText: "Entrez votre nom",
                    hintStyle: const TextStyle(color: Colors.black),
                    prefixIcon: const Icon(Icons.person, color: Colors.deepPurpleAccent),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.deepPurple, width: 1.5),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.deepPurpleAccent, width: 2),
                    ),
                  ),
                  style: const TextStyle(color: Colors.black),
                ),
                const SizedBox(height: 10),

                // 🔹 Prénom
                TextField(
                  controller: prenomController,
                  decoration: InputDecoration(
                    labelText: "Prénom",
                    labelStyle: const TextStyle(color: Colors.black),
                    hintText: "Entrez votre prénom",
                    hintStyle: const TextStyle(color: Colors.black),
                    prefixIcon: const Icon(Icons.person_outline, color: Colors.deepPurpleAccent),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.deepPurple, width: 1.5),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.deepPurpleAccent, width: 2),
                    ),
                  ),
                  style: const TextStyle(color: Colors.black),
                ),
                const SizedBox(height: 10),

                // 🔹 Âge
                TextField(
                  controller: ageController,
                  decoration: InputDecoration(
                    labelText: "Âge",
                    labelStyle: const TextStyle(color: Colors.black),
                    hintText: "Entrez votre âge",
                    hintStyle: const TextStyle(color: Colors.black),
                    prefixIcon: const Icon(Icons.calendar_month, color: Colors.deepPurpleAccent),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.deepPurple, width: 1.5),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.deepPurpleAccent, width: 2),
                    ),
                  ),
                  style: const TextStyle(color: Colors.black),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 10),

                // 🔹 Email
                TextField(
                  controller: emailController,
                  decoration: InputDecoration(
                    labelText: "Email",
                    labelStyle: const TextStyle(color: Colors.black),
                    hintText: "Entrez votre email",
                    hintStyle: const TextStyle(color: Colors.black),
                    prefixIcon: const Icon(Icons.email, color: Colors.deepPurpleAccent),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.deepPurple, width: 1.5),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.deepPurpleAccent, width: 2),
                    ),
                  ),
                  style: const TextStyle(color: Colors.black),
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 10),

                // 🔹 Mot de passe
                TextField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: "Mot de passe",
                    labelStyle: const TextStyle(color: Colors.black),
                    hintText: "Entrez votre mot de passe",
                    hintStyle: const TextStyle(color: Colors.black),
                    prefixIcon: const Icon(Icons.lock, color: Colors.deepPurpleAccent),
                    suffixIcon: const Icon(Icons.remove_red_eye, color: Colors.deepPurpleAccent),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.deepPurple, width: 1.5),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.deepPurpleAccent, width: 2),
                    ),
                  ),
                  style: const TextStyle(color: Colors.black),
                ),
                const SizedBox(height: 10),

                // 🔹 Confirmation mot de passe
                TextField(
                  controller: confirmPasswordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    labelText: "Confirmez le mot de passe",
                    labelStyle: const TextStyle(color: Colors.black),
                    hintText: "Saisissez à nouveau votre mot de passe",
                    hintStyle: const TextStyle(color: Colors.black),
                    prefixIcon: const Icon(Icons.lock_outline, color: Colors.deepPurpleAccent),
                    suffixIcon: const Icon(Icons.remove_red_eye, color: Colors.deepPurpleAccent),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.deepPurple, width: 1.5),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Colors.deepPurpleAccent, width: 2),
                    ),
                  ),
                  style: const TextStyle(color: Colors.black),
                ),
                const SizedBox(height: 10),

                // 🔹 Champ pour ajouter une photo
                GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    height: 150,
                    width: 150,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.deepPurple, width: 1.5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: _image != null
                        ? ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.file(_image!, fit: BoxFit.cover),
                    )
                        : const Icon(Icons.camera_alt, size: 50, color: Colors.deepPurpleAccent),
                  ),
                ),
                const SizedBox(height: 5),
                const Text("Cliquez pour ajouter une photo"),
                const SizedBox(height: 20),


                ElevatedButton(
                  onPressed: inscription,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurpleAccent,
                    padding: const EdgeInsets.symmetric(horizontal: 80, vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    "S’inscrire",
                    style: TextStyle(fontSize: 18, color: Colors.black, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

