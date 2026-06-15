import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../services/studycon_service.dart';

class SelectStudyconScreen extends StatelessWidget {
  const SelectStudyconScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = StudyconService();
    final userId = FirebaseAuth.instance.currentUser!.uid;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pilih Studycon Pack'),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: service.getStudyconPacks(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data?.docs ?? [];

          if (docs.isEmpty) {
            return const Center(
              child: Text('Belum ada studycon pack. Tambahkan data dummy dulu.'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final pack = docs[index];
              final data = pack.data();

              return Card(
                child: ListTile(
                  leading: const Icon(Icons.emoji_events),
                  title: Text(data['packName'] ?? 'Studycon Pack'),
                  subtitle: Text(data['description'] ?? ''),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () async {
                    await service.updateSelectedStudyconPack(
                      userId: userId,
                      packId: pack.id,
                    );

                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Studycon pack berhasil dipilih'),
                        ),
                      );
                      Navigator.pop(context);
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