import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'add_studycon_level_screen.dart';

class ManageStudyconLevelScreen extends StatelessWidget {
  const ManageStudyconLevelScreen({super.key});

  Future<void> _deleteLevel(String id) async {
    await FirebaseFirestore.instance.collection('studycon_levels').doc(id).delete();
  }

  @override
  Widget build(BuildContext context) {
    final ref = FirebaseFirestore.instance
        .collection('studycon_levels')
        .orderBy('requiredMinutes');

    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Studycon Level')),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddStudyconLevelScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: ref.snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(child: Text('Belum ada studycon level.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data();

              return Card(
                child: ListTile(
                  leading: Text(
                    data['icon'] ?? '🌱',
                    style: const TextStyle(fontSize: 28),
                  ),
                  title: Text(data['levelName'] ?? ''),
                  subtitle: Text(
                    'Pack: ${data['packId']} | Minimal: ${data['requiredMinutes']} menit',
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => _deleteLevel(doc.id),
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => AddStudyconLevelScreen(
                          levelId: doc.id,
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