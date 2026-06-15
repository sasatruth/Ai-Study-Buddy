import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../providers/theme_provider.dart';
import '../../../services/theme_service.dart';

class SelectThemeScreen extends StatelessWidget {
  const SelectThemeScreen({super.key});

  Color hexToColor(String hex) {
    hex = hex.trim();
    hex = hex.replaceAll('#', '');
    hex = hex.replaceAll(' ', '');

    if (hex.length == 6) {
      hex = 'FF$hex';
    }

    return Color(int.parse(hex, radix: 16));
  }

  @override
  Widget build(BuildContext context) {
    final themeService = ThemeService();
    final userId = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pilih Tema'),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: themeService.getThemes(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data?.docs ?? [];

          if (docs.isEmpty) {
            return const Center(
              child: Text('Belum ada tema. Tambahkan data dummy dulu.'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data();

              final primaryColor =
                  hexToColor(data['primaryColor'] ?? '#6C63FF');
              final backgroundColor =
                  hexToColor(data['backgroundColor'] ?? '#F8F7FC');

              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: primaryColor,
                  ),
                  title: Text(data['themeName'] ?? 'Tema'),
                  subtitle: Text(data['description'] ?? ''),
                  trailing: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: backgroundColor,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey),
                    ),
                  ),
                  onTap: () async {
                    await themeService.updateSelectedTheme(
                      userId: userId,
                      themeId: doc.id,
                    );

                    context.read<ThemeProviderApp>().setThemeFromMap(data);

                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Tema berhasil dipilih')),
                      );
                    }
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}