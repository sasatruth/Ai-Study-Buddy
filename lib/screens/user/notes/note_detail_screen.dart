import 'package:flutter/material.dart';
import '../../../models/note_model.dart';
import '../../../services/note_service.dart';
import '../../../services/smart_notes_service.dart';
import '../../../services/ai_quota_service.dart';
import 'flashcard_screen.dart';
import 'mindmap_screen.dart';

class NoteDetailScreen extends StatefulWidget {
  final NoteModel note;

  const NoteDetailScreen({
    super.key,
    required this.note,
  });

  @override
  State<NoteDetailScreen> createState() => _NoteDetailScreenState();
}

class _NoteDetailScreenState extends State<NoteDetailScreen> {
  late TextEditingController _titleCtrl;
  late TextEditingController _contentCtrl;

  final NoteService _noteService = NoteService();
  final SmartNotesService _smartService = SmartNotesService();
  final AiQuotaService _quotaService = AiQuotaService();

  String _summary = '';
  int _remainingQuota = 5;

  bool _isUpdating = false;
  bool _isGeneratingSummary = false;
  bool _isGeneratingFlashcards = false;
  bool _isGeneratingMindMap = false;
  bool _hasFlashcards = false;
  bool _hasMindMap = false;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(text: widget.note.title);
    _contentCtrl = TextEditingController(text: widget.note.content);
    _summary = widget.note.summary ?? '';
    _loadQuota();
  }

  Future<void> _loadQuota() async {
    final remaining = await _quotaService.getRemainingQuota();
    if (mounted) setState(() => _remainingQuota = remaining);
  }

  Future<bool> _checkQuota() async {
    final canUse = await _quotaService.canUseAI();
    if (!canUse) {
      if (mounted) {
        showDialog(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: const Text('Quota Habis 😔'),
            content: const Text(
              'Kamu sudah pakai 5x generate hari ini.\nCoba lagi besok ya!',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Oke'),
              ),
            ],
          ),
        );
      }
      return false;
    }
    return true;
  }

  Future<void> _updateNote() async {
    final title = _titleCtrl.text.trim();
    final content = _contentCtrl.text.trim();

    if (title.isEmpty || content.isEmpty) {
      _showErrorSnackbar('Judul dan isi catatan wajib diisi');
      return;
    }

    setState(() => _isUpdating = true);

    try {
      await _noteService.updateNote(
        noteId: widget.note.id,
        title: title,
        content: content,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Catatan berhasil diperbarui'),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Color(0xFF6C63FF),
          ),
        );
      }
    } catch (e) {
      if (mounted) _showErrorSnackbar('Gagal update catatan: $e');
    } finally {
      if (mounted) setState(() => _isUpdating = false);
    }
  }

  Future<void> _generateSummary() async {
    if (!await _checkQuota()) return;
    setState(() => _isGeneratingSummary = true);

    try {
      final summary = await _smartService.generateSummary(_contentCtrl.text);
      await _noteService.updateSummary(
        noteId: widget.note.id,
        summary: summary,
      );
      await _quotaService.incrementUsage();
      await _loadQuota();

      if (mounted) {
        setState(() => _summary = summary);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ringkasan berhasil dibuat! ✨'),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Color(0xFF6C63FF),
          ),
        );
      }
    } catch (e) {
      if (mounted) _showErrorSnackbar('Gagal membuat ringkasan: $e');
    } finally {
      if (mounted) setState(() => _isGeneratingSummary = false);
    }
  }

  Future<void> _generateFlashcards() async {
    if (!await _checkQuota()) return;
    setState(() => _isGeneratingFlashcards = true);

    try {
      final flashcards = await _smartService.generateFlashcards(
        _contentCtrl.text,
      );
      await _noteService.saveFlashcards(
        userId: widget.note.userId,
        noteId: widget.note.id,
        flashcards: flashcards,
      );
      await _quotaService.incrementUsage();
      await _loadQuota();

      if (mounted) {
        setState(() => _hasFlashcards = true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Flashcard berhasil dibuat! 🃏'),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Color(0xFF6C63FF),
          ),
        );
      }
    } catch (e) {
      if (mounted) _showErrorSnackbar('Gagal membuat flashcard: $e');
    } finally {
      if (mounted) setState(() => _isGeneratingFlashcards = false);
    }
  }

  Future<void> _generateMindMap() async {
    if (!await _checkQuota()) return;
    setState(() => _isGeneratingMindMap = true);

    try {
      await _smartService.generateMindMap(_contentCtrl.text);
      await _quotaService.incrementUsage();
      await _loadQuota();

      if (mounted) {
        setState(() => _hasMindMap = true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Mind map berhasil dibuat! 🗺️'),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Color(0xFF6C63FF),
          ),
        );
      }
    } catch (e) {
      if (mounted) _showErrorSnackbar('Gagal membuat mind map: $e');
    } finally {
      if (mounted) setState(() => _isGeneratingMindMap = false);
    }
  }

  void _openFlashcards() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FlashcardScreen(noteId: widget.note.id),
      ),
    );
  }

  Future<void> _openMindMap() async {
    final result = await _smartService.generateMindMap(_contentCtrl.text);
    final List<String> nodes = [];

    if (result['branches'] != null) {
      for (final branch in result['branches']) {
        nodes.add(branch['title']);
        if (branch['children'] != null) {
          for (final child in branch['children']) {
            nodes.add('• $child');
          }
        }
      }
    }

    if (!mounted) return;

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MindMapScreen(
          noteTitle: _titleCtrl.text,
          nodes: nodes,
        ),
      ),
    );
  }

  Future<void> _deleteNote() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Hapus catatan?'),
        content: const Text('Catatan yang dihapus tidak bisa dikembalikan.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    await _noteService.deleteNote(widget.note.id);

    if (mounted) Navigator.pop(context);
  }

  void _showErrorSnackbar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.red[400],
      ),
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'Mei', 'Jun',
      'Jul', 'Agu', 'Sep', 'Okt', 'Nov', 'Des',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}, '
        '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _contentCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasSummary = _summary.trim().isNotEmpty;

    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildMetaInfo(),
                  const SizedBox(height: 20),
                  _buildContentSection(),
                  const SizedBox(height: 20),
                  _buildUpdateButton(),
                  const SizedBox(height: 24),
                  _buildAISection(),
                  const SizedBox(height: 24),
                  if (hasSummary) ...[
                    _buildSummaryCard(),
                    const SizedBox(height: 16),
                  ],
                  _buildActionCards(),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      floating: true,
      snap: true,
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
        'Detail Catatan',
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: Color(0xFF1A1A2E),
        ),
      ),
      actions: [
        IconButton(
          onPressed: _deleteNote,
          icon: const Icon(Icons.delete_outline, color: Colors.red),
        ),
        const SizedBox(width: 8),
      ],
    );
  }

  Widget _buildMetaInfo() {
    return Row(
      children: [
        Icon(Icons.access_time_outlined, size: 14, color: Colors.grey[400]),
        const SizedBox(width: 4),
        Text(
          'Diperbarui ${_formatDate(widget.note.updatedAt)}',
          style: TextStyle(fontSize: 12, color: Colors.grey[400]),
        ),
      ],
    );
  }

  Widget _buildContentSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _titleCtrl,
          style: const TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
            color: Color(0xFF1A1A2E),
            letterSpacing: -0.5,
            height: 1.2,
          ),
          decoration: const InputDecoration(
            hintText: 'Judul catatan...',
            border: InputBorder.none,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFF8F9FA),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: Colors.grey[200]!),
          ),
          child: TextField(
            controller: _contentCtrl,
            maxLines: null,
            style: TextStyle(
              fontSize: 15,
              color: Colors.grey[800],
              height: 1.7,
            ),
            decoration: const InputDecoration(
              hintText: 'Isi catatan...',
              border: InputBorder.none,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildUpdateButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: _isUpdating ? null : _updateNote,
        icon: _isUpdating
            ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Icon(Icons.save_outlined),
        label: Text(_isUpdating ? 'Menyimpan...' : 'Update Catatan'),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF6C63FF),
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
    );
  }

  Widget _buildAISection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF6C63FF), Color(0xFF9C6FFF)],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.auto_awesome, size: 14, color: Colors.white),
                  SizedBox(width: 5),
                  Text(
                    'Smart Notes AI',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            // ✅ Sisa quota ditampilkan di sebelah kanan badge
            Text(
              'Sisa: $_remainingQuota/5 hari ini',
              style: TextStyle(
                fontSize: 11,
                color: _remainingQuota <= 1 ? Colors.red[400] : Colors.grey[500],
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            _buildAIButton(
              label: 'Ringkasan',
              icon: Icons.summarize_outlined,
              color: const Color(0xFF2196F3),
              isLoading: _isGeneratingSummary,
              isDone: _summary.trim().isNotEmpty,
              onTap: _generateSummary,
            ),
            const SizedBox(width: 10),
            _buildAIButton(
              label: 'Flashcard',
              icon: Icons.style_outlined,
              color: const Color(0xFFFF9800),
              isLoading: _isGeneratingFlashcards,
              isDone: _hasFlashcards,
              onTap: _generateFlashcards,
            ),
            const SizedBox(width: 10),
            _buildAIButton(
              label: 'Mind Map',
              icon: Icons.account_tree_outlined,
              color: const Color(0xFF4CAF50),
              isLoading: _isGeneratingMindMap,
              isDone: _hasMindMap,
              onTap: _generateMindMap,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildAIButton({
    required String label,
    required IconData icon,
    required Color color,
    required bool isLoading,
    required bool isDone,
    required VoidCallback onTap,
  }) {
    final isDisabled = isLoading || _remainingQuota <= 0;

    return Expanded(
      child: GestureDetector(
        onTap: isDisabled ? null : onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
          decoration: BoxDecoration(
            color: isDone
                ? color.withValues(alpha: 0.12)
                : _remainingQuota <= 0
                    ? Colors.grey[100]
                    : Colors.grey[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isDone
                  ? color.withValues(alpha: 0.3)
                  : Colors.grey[200]!,
              width: 1.5,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              isLoading
                  ? SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: color,
                      ),
                    )
                  : Icon(
                      _remainingQuota <= 0
                          ? Icons.lock_outline
                          : isDone
                              ? Icons.check_circle_outline
                              : icon,
                      size: 22,
                      color: _remainingQuota <= 0
                          ? Colors.grey[400]
                          : isDone
                              ? color
                              : Colors.grey[500],
                    ),
              const SizedBox(height: 5),
              Text(
                isLoading ? 'Loading...' : label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: _remainingQuota <= 0
                      ? Colors.grey[400]
                      : isDone
                          ? color
                          : Colors.grey[600],
                ),
              ),
              if (isDone && _remainingQuota > 0) ...[
                const SizedBox(height: 2),
                Text(
                  'Regenerate',
                  style: TextStyle(
                    fontSize: 9,
                    color: color.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSummaryCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFE3F2FD),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFF2196F3).withValues(alpha: 0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.summarize_outlined, size: 16, color: Color(0xFF2196F3)),
              SizedBox(width: 8),
              Text(
                'Ringkasan AI',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF2196F3),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            _summary,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[700],
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionCards() {
    return Column(
      children: [
        if (_hasFlashcards)
          _buildActionCard(
            title: 'Belajar dengan Flashcard',
            subtitle: 'Kartu siap dipelajari',
            icon: Icons.style_outlined,
            color: const Color(0xFFFF9800),
            onTap: _openFlashcards,
          ),
        if (_hasFlashcards && _hasMindMap) const SizedBox(height: 10),
        if (_hasMindMap)
          _buildActionCard(
            title: 'Lihat Mind Map',
            subtitle: 'Visualisasi struktur catatan',
            icon: Icons.account_tree_outlined,
            color: const Color(0xFF4CAF50),
            onTap: _openMindMap,
          ),
      ],
    );
  }

  Widget _buildActionCard({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withValues(alpha: 0.25)),
        ),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: Colors.grey[900],
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios, size: 16, color: color),
          ],
        ),
      ),
    );
  }
}