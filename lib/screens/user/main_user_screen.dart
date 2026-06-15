import 'package:flutter/material.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

import 'home_screen.dart';
import 'timer/timer_screen.dart';
import 'notes/notes_screen.dart';
import 'progress/progress_screen.dart';
import 'profile/profile_screen.dart';

class MainUserScreen extends StatefulWidget {
  const MainUserScreen({super.key});

  @override
  State<MainUserScreen> createState() => _MainUserScreenState();
}

class _MainUserScreenState extends State<MainUserScreen> {
  int _currentIndex = 0;
  bool _isMiniPlayer = false;

  String? _selectedYoutubeUrl;
  YoutubePlayerController? _youtubeController;

  void setSelectedYoutubeUrl(String url) {
    final videoId = YoutubePlayerController.convertUrlToId(url);

    if (videoId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Link YouTube tidak valid')),
      );
      return;
    }

    if (_youtubeController == null) {
      _youtubeController = YoutubePlayerController.fromVideoId(
        videoId: videoId,
        autoPlay: true,
        params: const YoutubePlayerParams(
          showControls: true,
          showFullscreenButton: false,
          strictRelatedVideos: true,
        ),
      );
    } else {
      _youtubeController!.loadVideoById(videoId: videoId);
    }

    setState(() {
      _selectedYoutubeUrl = url;
      _isMiniPlayer = false;
      _currentIndex = 1;
    });
  }

  @override
  void dispose() {
    _youtubeController?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      const HomeScreen(),
      TimerScreen(
        youtubeController: _youtubeController,
        selectedYoutubeUrl: _selectedYoutubeUrl,
        isMiniPlayer: _isMiniPlayer,
        onMusicSelected: setSelectedYoutubeUrl,
        onMinimizePlayer: () {
          setState(() {
            _isMiniPlayer = true;
          });
        },
      ),
      const NotesScreen(),
      const ProgressScreen(),
      const ProfileScreen(),
    ];

    return Stack(
      children: [
        Scaffold(
          body: IndexedStack(
            index: _currentIndex,
            children: pages,
          ),
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: _currentIndex,
            type: BottomNavigationBarType.fixed,
            selectedItemColor: Colors.deepPurple,
            unselectedItemColor: Colors.grey,
            onTap: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.home),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.timer),
                label: 'Timer',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.note_alt),
                label: 'Notes',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.bar_chart),
                label: 'Progress',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person),
                label: 'Profile',
              ),
            ],
          ),
        ),

        if (_youtubeController != null)
          Positioned(
            right: _isMiniPlayer ? 16 : 0,
            left: _isMiniPlayer ? null : 0,
            bottom: _isMiniPlayer ? 90 : 100,
            child: Material(
              color: Colors.transparent,
              child: Center(
                child: Container(
                  width: _isMiniPlayer ? 230 : 560,
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F2FA),
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.18),
                        blurRadius: 14,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SizedBox(
                        height: 34,
                        child: Row(
                          children: [
                            Text(
                              _isMiniPlayer ? 'Mini Player' : 'Now Playing',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                            const Spacer(),
                            IconButton(
                              padding: EdgeInsets.zero,
                              onPressed: () {
                                setState(() {
                                  if (_isMiniPlayer) {
                                    _currentIndex = 1;
                                    _isMiniPlayer = false;
                                  } else {
                                    _isMiniPlayer = true;
                                  }
                                });
                              },
                              icon: Icon(
                                _isMiniPlayer
                                    ? Icons.open_in_full
                                    : Icons.picture_in_picture_alt,
                                size: 18,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        width: _isMiniPlayer ? 210 : 520,
                        height: _isMiniPlayer ? 118 : 292,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: YoutubePlayer(
                            controller: _youtubeController!,
                            aspectRatio: 16 / 9,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}