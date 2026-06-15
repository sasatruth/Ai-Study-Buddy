import 'dart:math';

import 'package:flutter/material.dart';

import '../../../models/flashcard_model.dart';
import '../../../services/note_service.dart';

class FlashcardScreen extends StatefulWidget {
  final String noteId;

  const FlashcardScreen({
    super.key,
    required this.noteId,
  });

  @override
  State<FlashcardScreen> createState() => _FlashcardScreenState();
}

class _FlashcardScreenState extends State<FlashcardScreen>
    with SingleTickerProviderStateMixin {
  final NoteService _noteService = NoteService();

  late AnimationController _flipController;
  late Animation<double> _flipAnimation;

  int _currentIndex = 0;
  bool _isFlipped = false;
  int _memorizedCount = 0;
  Set<int> _memorizedIndices = {};

  @override
  void initState() {
    super.initState();

    _flipController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _flipAnimation = Tween<double>(begin: 0, end: pi).animate(
      CurvedAnimation(
        parent: _flipController,
        curve: Curves.easeInOut,
      ),
    );
  }

  @override
  void dispose() {
    _flipController.dispose();
    super.dispose();
  }

  void _flipCard() {
    if (_flipController.isAnimating) return;

    if (_isFlipped) {
      _flipController.reverse();
    } else {
      _flipController.forward();
    }

    setState(() => _isFlipped = !_isFlipped);
  }

  void _nextCard(int total) {
    if (_currentIndex < total - 1) {
      setState(() {
        _currentIndex++;
        _isFlipped = false;
      });
      _flipController.reset();
    }
  }

  void _prevCard() {
    if (_currentIndex > 0) {
      setState(() {
        _currentIndex--;
        _isFlipped = false;
      });
      _flipController.reset();
    }
  }

  void _toggleMemorized() {
    setState(() {
      if (_memorizedIndices.contains(_currentIndex)) {
        _memorizedIndices.remove(_currentIndex);
        _memorizedCount--;
      } else {
        _memorizedIndices.add(_currentIndex);
        _memorizedCount++;
      }
    });
  }

  void _resetProgress() {
    setState(() {
      _currentIndex = 0;
      _isFlipped = false;
      _memorizedCount = 0;
      _memorizedIndices = {};
    });
    _flipController.reset();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: _buildAppBar(),
      body: StreamBuilder<List<FlashcardModel>>(
        stream: _noteService.getFlashcardsByNote(widget.noteId),
        builder: (context, snapshot) {
          final flashcards = snapshot.data ?? [];

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: Color(0xFF6C63FF),
              ),
            );
          }

          if (flashcards.isEmpty) {
            return const Center(
              child: Text('Belum ada flashcard.'),
            );
          }

          if (_currentIndex >= flashcards.length) {
            _currentIndex = flashcards.length - 1;
          }

          final isMemorized = _memorizedIndices.contains(_currentIndex);

          return Column(
            children: [
              _buildProgressBar(flashcards.length),
              _buildStatRow(
                total: flashcards.length,
                isMemorized: isMemorized,
              ),
              Expanded(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _buildFlipCard(flashcards[_currentIndex]),
                        const SizedBox(height: 12),
                        _buildFlipHint(),
                        const SizedBox(height: 24),
                        _buildNavigation(
                          total: flashcards.length,
                          isMemorized: isMemorized,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(
          Icons.arrow_back_ios_new,
          size: 20,
          color: Color(0xFF1A1A2E),
        ),
        onPressed: () => Navigator.pop(context),
      ),
      title: const Text(
        'Flashcard',
        style: TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w700,
          color: Color(0xFF1A1A2E),
        ),
      ),
      actions: [
        IconButton(
          icon: const Icon(
            Icons.refresh,
            color: Color(0xFF6C63FF),
          ),
          onPressed: _resetProgress,
          tooltip: 'Reset',
        ),
      ],
    );
  }

  Widget _buildProgressBar(int total) {
    final progress = (_currentIndex + 1) / total;

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: Column(
        children: [
          Row(
            children: [
              Text(
                'Kartu ${_currentIndex + 1} dari $total',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Spacer(),
              Text(
                '${(progress * 100).toInt()}%',
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF6C63FF),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.grey[200],
              valueColor: const AlwaysStoppedAnimation<Color>(
                Color(0xFF6C63FF),
              ),
              minHeight: 6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow({
    required int total,
    required bool isMemorized,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Row(
        children: [
          _statChip(
            '✅ Hafal: $_memorizedCount',
            const Color(0xFF4CAF50),
          ),
          const SizedBox(width: 10),
          _statChip(
            '📚 Sisa: ${total - _memorizedCount}',
            Colors.orange,
          ),
          const Spacer(),
          if (isMemorized)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 5,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFF4CAF50).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Text(
                '✓ Hafal',
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF4CAF50),
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _statChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildFlipCard(FlashcardModel flashcard) {
    return GestureDetector(
      onTap: _flipCard,
      child: AnimatedBuilder(
        animation: _flipAnimation,
        builder: (context, child) {
          final isBack = _flipAnimation.value > pi / 2;

          return Transform(
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateY(_flipAnimation.value),
            alignment: Alignment.center,
            child: isBack
                ? Transform(
                    transform: Matrix4.identity()..rotateY(pi),
                    alignment: Alignment.center,
                    child: _buildCardBack(flashcard.answer),
                  )
                : _buildCardFront(flashcard.question),
          );
        },
      ),
    );
  }

  Widget _buildCardFront(String question) {
    return _buildCardContainer(
      label: 'PERTANYAAN',
      labelColor: const Color(0xFF6C63FF),
      bgColor: Colors.white,
      content: question,
      contentColor: const Color(0xFF1A1A2E),
      icon: Icons.help_outline,
    );
  }

  Widget _buildCardBack(String answer) {
    return _buildCardContainer(
      label: 'JAWABAN',
      labelColor: const Color(0xFF4CAF50),
      bgColor: const Color(0xFFF1FFF4),
      content: answer,
      contentColor: const Color(0xFF1A1A2E),
      icon: Icons.check_circle_outline,
    );
  }

  Widget _buildCardContainer({
    required String label,
    required Color labelColor,
    required Color bgColor,
    required String content,
    required Color contentColor,
    required IconData icon,
  }) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 220),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
        border: Border.all(
          color: labelColor.withValues(alpha: 0.2),
          width: 1.5,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 14, color: labelColor),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: labelColor,
                  letterSpacing: 1.5,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            content,
            style: TextStyle(
              fontSize: 17,
              color: contentColor,
              height: 1.6,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildFlipHint() {
    return Text(
      _isFlipped
          ? 'Ketuk kartu untuk lihat pertanyaan'
          : 'Ketuk kartu untuk lihat jawaban',
      style: TextStyle(
        fontSize: 12,
        color: Colors.grey[400],
        fontStyle: FontStyle.italic,
      ),
    );
  }

  Widget _buildNavigation({
    required int total,
    required bool isMemorized,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _navButton(
          icon: Icons.arrow_back_ios_new,
          onTap: _currentIndex > 0 ? _prevCard : null,
        ),
        const SizedBox(width: 16),
        GestureDetector(
          onTap: _toggleMemorized,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 14,
            ),
            decoration: BoxDecoration(
              color: isMemorized
                  ? const Color(0xFF4CAF50)
                  : const Color(0xFF6C63FF),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: (isMemorized
                          ? const Color(0xFF4CAF50)
                          : const Color(0xFF6C63FF))
                      .withValues(alpha: 0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isMemorized ? Icons.check : Icons.bookmark_outline,
                  color: Colors.white,
                  size: 18,
                ),
                const SizedBox(width: 8),
                Text(
                  isMemorized ? 'Sudah Hafal' : 'Tandai Hafal',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 16),
        _navButton(
          icon: Icons.arrow_forward_ios,
          onTap: _currentIndex < total - 1 ? () => _nextCard(total) : null,
        ),
      ],
    );
  }

  Widget _navButton({
    required IconData icon,
    required VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          color: onTap != null ? Colors.white : Colors.grey[100],
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: onTap != null ? Colors.grey[300]! : Colors.grey[200]!,
          ),
          boxShadow: onTap != null
              ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Icon(
          icon,
          size: 18,
          color: onTap != null ? const Color(0xFF1A1A2E) : Colors.grey[300],
        ),
      ),
    );
  }
}