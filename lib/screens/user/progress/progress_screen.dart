import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../providers/progress_provider.dart';
import '../../../providers/studycon_provider.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  @override
  void initState() {
    super.initState();

    Future.microtask(() async {
      final userId = FirebaseAuth.instance.currentUser!.uid;

      final progressProvider = context.read<ProgressProvider>();
      final studyconProvider = context.read<StudyconProvider>();

      await progressProvider.loadProgress(userId);

      await studyconProvider.loadStudycon(
        userId: userId,
        totalMinutes: progressProvider.totalStudyMinutes,
      );
    });
  }

  String formatHour(int minutes) {
    final hour = minutes ~/ 60;
    final minute = minutes % 60;
    return '${hour}j ${minute}m';
  }

  @override
  Widget build(BuildContext context) {
    final progress = context.watch<ProgressProvider>();
    final studycon = context.watch<StudyconProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Progress Belajar'),
      ),
      body: progress.isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () async {
                final userId = FirebaseAuth.instance.currentUser!.uid;
                await progress.loadProgress(userId);
                await context.read<StudyconProvider>().loadStudycon(
                      userId: userId,
                      totalMinutes: progress.totalStudyMinutes,
                    );
              },
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          Text(
                            studycon.icon,
                            style: const TextStyle(fontSize: 70),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            studycon.levelName,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Total belajar: ${formatHour(progress.totalStudyMinutes)}',
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.today),
                      title: const Text('Belajar Hari Ini'),
                      trailing: Text(formatHour(progress.todayStudyMinutes)),
                    ),
                  ),
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.timer),
                      title: const Text('Total Durasi Belajar'),
                      trailing: Text(formatHour(progress.totalStudyMinutes)),
                    ),
                  ),
                  Card(
                    child: ListTile(
                      leading: const Icon(Icons.check_circle),
                      title: const Text('Total Sesi'),
                      trailing: Text('${progress.totalSessions} sesi'),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}