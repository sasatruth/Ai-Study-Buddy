import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'add_theme_screen.dart';

class ManageThemeScreen extends StatelessWidget {
  const ManageThemeScreen({super.key});

  Future<void> _deleteTheme(String id) async {
    await FirebaseFirestore.instance.collection('themes').doc(id).delete();
  }

  Color _hexToColor(String? hex) {
    if (hex == null || hex.isEmpty) {
      return const Color(0xFF6C63FF);
    }

    String cleanHex = hex
        .replaceAll('#', '')
        .replaceAll(' ', '')
        .replaceAll('0x', '')
        .trim();

    if (cleanHex.length == 6) {
      cleanHex = 'FF$cleanHex';
    }

    if (cleanHex.length != 8) {
      return const Color(0xFF6C63FF);
    }

    return Color(int.parse(cleanHex, radix: 16));
  }

  @override
  Widget build(BuildContext context) {
    final themesRef = FirebaseFirestore.instance.collection('themes');

    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Tema')),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddThemeScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: themesRef.snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(child: Text('Belum ada tema.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data();

              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: _hexToColor(data['primaryColor']),
                  ),
                  title: Text(data['themeName'] ?? ''),
                  subtitle: Text(data['description'] ?? ''),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => _deleteTheme(doc.id),
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AddThemeScreen(
                          themeId: doc.id,
                          oldData: data,
                        ),
                      ),
                    );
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