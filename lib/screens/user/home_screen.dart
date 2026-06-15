import 'package:ai_study_buddy/providers/progress_provider.dart';
import 'package:ai_study_buddy/providers/studycon_provider.dart';
import 'package:ai_study_buddy/providers/theme_provider.dart';
import 'package:ai_study_buddy/services/auth_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  final bool showAppBar;

  const HomeScreen({
    super.key,
    this.showAppBar = true,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _db = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();

    Future.microtask(() async {
      final user = AuthService().currentUser;
      if (user == null) return;

      final progressProvider = context.read<ProgressProvider>();
      final studyconProvider = context.read<StudyconProvider>();

      await progressProvider.loadProgress(user.uid);

      await studyconProvider.loadStudycon(
        userId: user.uid,
        totalMinutes: progressProvider.totalStudyMinutes,
      );
    });
  }

  Future<void> _logout() async {
    await AuthService().logout();
  }

  Stream<DocumentSnapshot<Map<String, dynamic>>> _userStream(String userId) {
    return _db.collection('users').doc(userId).snapshots();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> _recentNotesStream(String userId) {
    return _db
        .collection('notes')
        .where('userId', isEqualTo: userId)
        .limit(20)
        .snapshots();
  }

  String _formatMinutes(int minutes) {
    final hour = minutes ~/ 60;
    final minute = minutes % 60;

    if (hour > 0) {
      return '${hour}j ${minute}m';
    }

    return '$minute Menit';
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthService().currentUser;
    final progress = context.watch<ProgressProvider>();
    final studycon = context.watch<StudyconProvider>();
    final appTheme = context.watch<ThemeProviderApp>();

    if (user == null) {
      return const Scaffold(
        body: Center(child: Text('User tidak ditemukan')),
      );
    }

    return Scaffold(
      backgroundColor: appTheme.backgroundColor,
      appBar: widget.showAppBar
          ? AppBar(
              elevation: 0,
              backgroundColor: appTheme.backgroundColor,
              title: Text(
                'AI Study Buddy',
                style: TextStyle(
                  color: appTheme.textColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
              actions: [
                IconButton(
                  onPressed: _logout,
                  icon: Icon(
                    Icons.logout,
                    color: appTheme.textColor,
                  ),
                ),
              ],
            )
          : null,
      body: RefreshIndicator(
        onRefresh: () async {
          await progress.loadProgress(user.uid);
          await context.read<StudyconProvider>().loadStudycon(
                userId: user.uid,
                totalMinutes: progress.totalStudyMinutes,
              );
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _HeroCard(
                email: user.email ?? 'User',
                primaryColor: appTheme.primaryColor,
                accentColor: appTheme.accentColor,
              ),
              const SizedBox(height: 24),

              Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      icon: Icons.timer,
                      title: _formatMinutes(progress.todayStudyMinutes),
                      subtitle: 'Belajar Hari Ini',
                      iconColor: appTheme.primaryColor,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      icon: Icons.local_fire_department,
                      title: '${progress.totalSessions}',
                      subtitle: 'Total Sesi',
                      iconColor: appTheme.primaryColor,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              const _SectionTitle(title: 'Studycon Saat Ini'),
              const SizedBox(height: 12),

              Card(
                child: ListTile(
                  leading: Text(
                    studycon.icon,
                    style: const TextStyle(fontSize: 34),
                  ),
                  title: Text(
                    studycon.levelName,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    'Total belajar: ${_formatMinutes(progress.totalStudyMinutes)}',
                  ),
                  trailing: const Icon(Icons.emoji_events),
                ),
              ),

              const SizedBox(height: 24),

              const _SectionTitle(title: 'Recent Music'),
              const SizedBox(height: 12),

              StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                stream: _userStream(user.uid),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const _LoadingCard();
                  }

                  final data = snapshot.data?.data();

                  final musicTitle = data?['lastPlayedMusicTitle'];
                  final musicUrl = data?['lastPlayedMusicUrl'];

                  if (musicUrl == null || musicUrl.toString().trim().isEmpty) {
                    return const Card(
                      child: ListTile(
                        leading: Icon(Icons.music_note),
                        title: Text('Belum ada musik diputar'),
                        subtitle: Text(
                          'Musik terakhir dari Timer akan muncul di sini',
                        ),
                        trailing: Icon(Icons.play_circle),
                      ),
                    );
                  }

                  return Card(
                    child: ListTile(
                      leading: const Icon(Icons.music_note),
                      title: Text(musicTitle ?? 'Musik terakhir diputar'),
                      subtitle: Text(
                        musicUrl,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: const Icon(Icons.play_circle),
                    ),
                  );
                },
              ),

              const SizedBox(height: 24),

              const _SectionTitle(title: 'Recent Notes'),
              const SizedBox(height: 12),

              StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                stream: _recentNotesStream(user.uid),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const _LoadingCard();
                  }

                  final docs = (snapshot.data?.docs ?? []).toList();

                  docs.sort((a, b) {
                    final aTime = a.data()['updatedAt'];
                    final bTime = b.data()['updatedAt'];

                    final aDate = aTime?.toDate() ?? DateTime(2000);
                    final bDate = bTime?.toDate() ?? DateTime(2000);

                    return bDate.compareTo(aDate);
                  });

                  if (docs.isEmpty) {
                    return const Card(
                      child: ListTile(
                        leading: Icon(Icons.note_alt),
                        title: Text('Belum ada catatan terbaru'),
                        subtitle: Text('Catatan terakhir akan tampil di sini'),
                        trailing: Icon(Icons.arrow_forward_ios),
                      ),
                    );
                  }

                  final data = docs.first.data();
                  final title = data['title'] ?? 'Tanpa Judul';
                  final content = data['content'] ?? '';

                  return Card(
                    child: ListTile(
                      leading: const Icon(Icons.note_alt),
                      title: Text(title),
                      subtitle: Text(
                        content,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios),
                    ),
                  );
                },
              ),

              const SizedBox(height: 24),

              Card(
                color: Theme.of(context).cardColor,
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      const Text(
                        '✨',
                        style: TextStyle(fontSize: 32),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Sedikit progress hari ini tetap lebih baik daripada tidak mulai sama sekali.',
                          style: TextStyle(
                            fontSize: 15,
                            color: appTheme.textColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  final String email;
  final Color primaryColor;
  final Color accentColor;

  const _HeroCard({
    required this.email,
    required this.primaryColor,
    required this.accentColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            primaryColor,
            accentColor,
          ],
        ),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Halo 👋',
            style: TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            email,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Siap belajar fokus hari ini?',
            style: TextStyle(
              color: Colors.white,
              fontSize: 17,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color iconColor;

  const _StatCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, color: iconColor, size: 30),
          const SizedBox(height: 10),
          Text(
            title,
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).textTheme.bodyMedium?.color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.color
                  ?.withValues(alpha: 0.65),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    final appTheme = context.watch<ThemeProviderApp>();

    return Text(
      title,
      style: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: appTheme.textColor,
      ),
    );
  }
}

class _LoadingCard extends StatelessWidget {
  const _LoadingCard();

  @override
  Widget build(BuildContext context) {
    return const Card(
      child: Padding(
        padding: EdgeInsets.all(20),
        child: Center(child: CircularProgressIndicator()),
      ),
    );
  }
}