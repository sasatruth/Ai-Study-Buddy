import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import 'select_studycon_screen.dart';
import 'select_theme_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          CircleAvatar(
            radius: 40,
            backgroundColor: Colors.deepPurple.shade100,
            child: const Icon(
              Icons.person,
              size: 40,
            ),
          ),

          const SizedBox(height: 16),

          Center(
            child: Text(
              user?.email ?? '-',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(height: 24),

          Card(
            child: ListTile(
              leading: const Icon(Icons.palette),
              title: const Text('Pilih Tema'),
              subtitle: const Text('Ubah tampilan aplikasi'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const SelectThemeScreen(),
                  ),
                );
              },
            ),
          ),

          Card(
            child: ListTile(
              leading: const Icon(Icons.emoji_events),
              title: const Text('Pilih Studycon'),
              subtitle: const Text('Pilih paket icon belajar'),
              trailing: const Icon(Icons.arrow_forward_ios),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const SelectStudyconScreen(),
                  ),
                );
              },
            ),
          ),

          const SizedBox(height: 24),

          ElevatedButton.icon(
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
            },
            icon: const Icon(Icons.logout),
            label: const Text('Logout'),
          ),
        ],
      ),
    );
  }
}