import 'package:flutter/material.dart';
import 'package:movieapp/pages/user.dart';
import 'package:movieapp/pages/admin.dart';
import 'package:movieapp/pages/home.dart';
class Page extends StatelessWidget {
  const Page({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Sidebar Flutter"),
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(
                color: Colors.blue,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.white,
                    child: Icon(Icons.person, size: 40, color: Colors.blue),
                  ),
                  SizedBox(height: 10),
                  Text(
                    "Ahlem Mastouri",
                    style: TextStyle(color: Colors.white, fontSize: 18),
                  ),
                ],
              ),
            ),

            // MENU ITEMS
            ListTile(
              leading: const Icon(Icons.home),
              title: const Text("Home"),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => UserPage(),
                  ),
                );
              },
            ),

            ListTile(
              leading: const Icon(Icons.movie),
              title: const Text("Films"),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>AdminPage()),

                );
              },
            ),


            const Divider(),

            ListTile(
              leading: const Icon(Icons.logout, color: Colors.red),
              title: const Text("Déconnexion"),
              onTap: () {
                Navigator.push(context, MaterialPageRoute(
                    builder: (context) =>HomePage()),
                );
              },
            ),
          ],
        ),
      ),


      body: const Center(
        child: Text(
          "Contenu de la page",
          style: TextStyle(fontSize: 22),
        ),
      ),

    );
  }
}
