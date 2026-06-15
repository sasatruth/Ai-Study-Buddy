import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class ManageUserScreen extends StatelessWidget {
  const ManageUserScreen({super.key});

  Future<void> _toggleRole(String userId, String currentRole) async {
    final newRole = currentRole == 'admin' ? 'user' : 'admin';

    await FirebaseFirestore.instance.collection('users').doc(userId).update({
      'role': newRole,
    });
  }

  @override
  Widget build(BuildContext context) {
    final ref = FirebaseFirestore.instance.collection('users');

    return Scaffold(
      appBar: AppBar(title: const Text('Kelola User')),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: ref.snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return const Center(child: Text('Belum ada user.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data();
              final role = data['role'] ?? 'user';

              return Card(
                child: ListTile(
                  leading: Icon(
                    role == 'admin'
                        ? Icons.admin_panel_settings
                        : Icons.person,
                  ),
                  title: Text(data['name'] ?? 'No Name'),
                  subtitle: Text('${data['email'] ?? ''}\nRole: $role'),
                  isThreeLine: true,
                  trailing: TextButton(
                    onPressed: () => _toggleRole(doc.id, role),
                    child: Text(role == 'admin' ? 'Jadikan User' : 'Jadikan Admin'),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}