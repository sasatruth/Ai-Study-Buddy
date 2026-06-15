import 'package:ai_study_buddy/services/auth_service.dart';
import 'package:flutter/material.dart';

import 'manage_theme_screen.dart';
import 'manage_studycon_pack_screen.dart';
import 'manage_studycon_level_screen.dart';
import 'manage_playlist_screen.dart';
import 'manage_user_screen.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  Future<void> _logout() async {
    await AuthService().logout();
  }

  Widget _menuCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required Widget page,
  }) {
    return Card(
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => page),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService().currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            onPressed: _logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Halo Admin',
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          Text(user?.email ?? ''),
          const SizedBox(height: 20),

          _menuCard(
            context: context,
            icon: Icons.palette,
            title: 'Kelola Tema',
            subtitle: 'Tambah, edit, dan hapus tema aplikasi',
            page: const ManageThemeScreen(),
          ),

          _menuCard(
            context: context,
            icon: Icons.emoji_events,
            title: 'Kelola Studycon Pack',
            subtitle: 'Tambah paket studycon',
            page: const ManageStudyconPackScreen(),
          ),

          _menuCard(
            context: context,
            icon: Icons.star,
            title: 'Kelola Studycon Level',
            subtitle: 'Atur icon berdasarkan durasi belajar',
            page: const ManageStudyconLevelScreen(),
          ),

          _menuCard(
            context: context,
            icon: Icons.music_note,
            title: 'Kelola Playlist',
            subtitle: 'Tambah rekomendasi playlist YouTube',
            page: const ManagePlaylistScreen(),
          ),

          _menuCard(
            context: context,
            icon: Icons.people,
            title: 'Kelola User',
            subtitle: 'Lihat user terdaftar',
            page: const ManageUserScreen(),
          ),
        ],
      ),
    );
  }
}