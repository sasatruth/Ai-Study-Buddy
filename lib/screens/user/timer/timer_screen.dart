import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:provider/provider.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import '../../../models/playlist_model.dart';
import '../../../providers/timer_provider.dart';
import '../../../services/playlist_service.dart';
import '../../../services/session_service.dart';

class TimerScreen extends StatefulWidget {
  final Function(String url)? onMusicSelected;
  final VoidCallback? onMinimizePlayer;
  final String? selectedYoutubeUrl;
  final bool isMiniPlayer;
  final YoutubePlayerController? youtubeController;

  const TimerScreen({
    super.key,
    this.onMusicSelected,
    this.onMinimizePlayer,
    this.selectedYoutubeUrl,
    this.isMiniPlayer = false,
    this.youtubeController,
  });

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> {
  final _studyCtrl = TextEditingController(text: '25');
  final _breakCtrl = TextEditingController(text: '5');
  final _titleCtrl = TextEditingController();
  final _urlCtrl = TextEditingController();

  String? selectedYoutubeUrl;

  final _playlistService = PlaylistService();
  final _sessionService = SessionService();

  String get userId => FirebaseAuth.instance.currentUser!.uid;

  @override
  void initState() {
    super.initState();
    selectedYoutubeUrl = widget.selectedYoutubeUrl;
  }

  @override
  void didUpdateWidget(covariant TimerScreen oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.selectedYoutubeUrl != widget.selectedYoutubeUrl) {
      setState(() {
        selectedYoutubeUrl = widget.selectedYoutubeUrl;
      });
    }
  }

  @override
  void dispose() {
    _studyCtrl.dispose();
    _breakCtrl.dispose();
    _titleCtrl.dispose();
    _urlCtrl.dispose();
    super.dispose();
  }

  Future<void> _playSound(String path) async {
    try {
      final player = AudioPlayer();
      await player.setAsset(path);
      await player.play();

      player.playerStateStream.listen((state) {
        if (state.processingState == ProcessingState.completed) {
          player.dispose();
        }
      });
    } catch (e) {
      debugPrint('Sound error: $e');
    }
  }

  Future<void> _playClickSound() async {
    await _playSound('assets/sounds/click.mp3');
  }

  Future<void> _playFocusDoneSound() async {
    await _playSound('assets/sounds/focus_done.mp3');
  }

  Future<void> _playBreakDoneSound() async {
    await _playSound('assets/sounds/break_done.mp3');
  }

  void _showTimerPopup({
    required String title,
    required String message,
  }) {
    if (!mounted) return;

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Oke'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _addPlaylist() async {
    if (_titleCtrl.text.trim().isEmpty || _urlCtrl.text.trim().isEmpty) {
      return;
    }

    await _playlistService.addPlaylist(
      userId: userId,
      title: _titleCtrl.text.trim(),
      youtubeUrl: _urlCtrl.text.trim(),
    );

    _titleCtrl.clear();
    _urlCtrl.clear();

    if (mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Musik berhasil ditambahkan')),
      );
    }
  }

  void _showAddPlaylistDialog() {
    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text('Tambah Musik YouTube'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Judul Musik / Playlist',
                ),
              ),
              TextField(
                controller: _urlCtrl,
                decoration: const InputDecoration(
                  labelText: 'Link YouTube',
                  hintText: 'https://youtube.com/watch?v=...',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: _addPlaylist,
              child: const Text('Simpan'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _saveSession() async {
    final studyMinutes = int.tryParse(_studyCtrl.text) ?? 25;
    final breakMinutes = int.tryParse(_breakCtrl.text) ?? 5;

    await _sessionService.saveSession(
      userId: userId,
      studyMinutes: studyMinutes,
      breakMinutes: breakMinutes,
      playlistUrl: selectedYoutubeUrl,
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sesi belajar berhasil disimpan')),
      );
    }
  }

  Future<void> _selectMusic(PlaylistModel item) async {
    setState(() {
      selectedYoutubeUrl = item.youtubeUrl;
    });

    await FirebaseFirestore.instance.collection('users').doc(userId).set({
      'lastPlayedMusicUrl': item.youtubeUrl,
      'lastPlayedMusicTitle': item.title,
      'lastPlayedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    widget.onMusicSelected?.call(item.youtubeUrl);

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${item.title} dipilih')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final timer = context.watch<TimerProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Focus Timer'),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddPlaylistDialog,
        child: const Icon(Icons.add),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      timer.modeText,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      timer.formattedTime,
                      style: const TextStyle(
                        fontSize: 56,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _studyCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Menit Belajar',
                              border: OutlineInputBorder(),
                            ),
                            onChanged: (value) {
                              final minutes = int.tryParse(value);
                              if (minutes != null && minutes > 0) {
                                timer.setStudyMinutes(minutes);
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: _breakCtrl,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Menit Break',
                              border: OutlineInputBorder(),
                            ),
                            onChanged: (value) {
                              final minutes = int.tryParse(value);
                              if (minutes != null && minutes > 0) {
                                timer.setBreakMinutes(minutes);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        ElevatedButton.icon(
                          onPressed: () async {
                            await _playClickSound();

                            timer.startTimer(
                              onStudyFinished: () async {
                                await _playFocusDoneSound();

                                _showTimerPopup(
                                  title: 'Focus Time Selesai!',
                                  message: 'Waktunya istirahat dulu 🌸',
                                );
                              },
                              onBreakFinished: () async {
                                await _playBreakDoneSound();

                                _showTimerPopup(
                                  title: 'Break Time Selesai!',
                                  message: 'Sesi belajar selesai. Good job! ✨',
                                );

                                await _saveSession();
                              },
                            );
                          },
                          icon: const Icon(Icons.play_arrow),
                          label: const Text('Start'),
                        ),
                        ElevatedButton.icon(
                          onPressed: () async {
                            await _playClickSound();
                            timer.pauseTimer();
                          },
                          icon: const Icon(Icons.pause),
                          label: const Text('Pause'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () async {
                            await _playClickSound();
                            timer.resetTimer();
                          },
                          icon: const Icon(Icons.refresh),
                          label: const Text('Reset'),
                        ),
                        OutlinedButton.icon(
                          onPressed: () async {
                            await _playClickSound();
                            timer.endTimer();
                            await _saveSession();
                          },
                          icon: const Icon(Icons.stop),
                          label: const Text('End & Save'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Musik Tersimpan',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton.icon(
                  onPressed: _showAddPlaylistDialog,
                  icon: const Icon(Icons.add),
                  label: const Text('Tambah'),
                ),
              ],
            ),

            StreamBuilder<List<PlaylistModel>>(
              stream: _playlistService.getUserPlaylists(userId),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.all(20),
                    child: CircularProgressIndicator(),
                  );
                }

                final playlists = snapshot.data ?? [];

                if (playlists.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('Belum ada musik tersimpan.'),
                  );
                }

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: playlists.length,
                  itemBuilder: (context, index) {
                    final item = playlists[index];
                    final isSelected = selectedYoutubeUrl == item.youtubeUrl;

                    return Card(
                      child: ListTile(
                        leading: Icon(
                          isSelected
                              ? Icons.play_circle_fill
                              : Icons.music_note,
                        ),
                        title: Text(item.title),
                        subtitle: Text(
                          item.youtubeUrl,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        selected: isSelected,
                        onTap: () async {
                          await _selectMusic(item);
                        },
                        trailing: IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () async {
                            await _playlistService.deletePlaylist(item.id);
                          },
                        ),
                      ),
                    );
                  },
                );
              },
            ),

            const SizedBox(height: 20),

            const Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Rekomendasi Playlist Admin',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),

            StreamBuilder<List<PlaylistModel>>(
              stream: _playlistService.getAdminPlaylists(),
              builder: (context, snapshot) {
                final playlists = snapshot.data ?? [];

                if (playlists.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('Belum ada rekomendasi playlist.'),
                  );
                }

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: playlists.length,
                  itemBuilder: (context, index) {
                    final item = playlists[index];
                    final isSelected = selectedYoutubeUrl == item.youtubeUrl;

                    return Card(
                      child: ListTile(
                        leading: Icon(
                          isSelected
                              ? Icons.play_circle_fill
                              : Icons.recommend,
                        ),
                        title: Text(item.title),
                        subtitle: Text(
                          item.youtubeUrl,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        selected: isSelected,
                        onTap: () async {
                          await _selectMusic(item);
                        },
                      ),
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}