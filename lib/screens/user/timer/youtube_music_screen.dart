import 'package:flutter/material.dart';
import 'package:youtube_player_iframe/youtube_player_iframe.dart';

class YoutubeMusicScreen extends StatelessWidget {
  final YoutubePlayerController controller;
  final bool mini;

  const YoutubeMusicScreen({
    super.key,
    required this.controller,
    required this.mini,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: mini ? 220 : 520,
      height: mini ? 124 : 292,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: YoutubePlayer(
          controller: controller,
          aspectRatio: 16 / 9,
        ),
      ),
    );
  }
}