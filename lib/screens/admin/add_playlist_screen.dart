import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AddPlaylistScreen extends StatefulWidget {
  final String? playlistId;
  final Map<String, dynamic>? oldData;

  const AddPlaylistScreen({
    super.key,
    this.playlistId,
    this.oldData,
  });

  @override
  State<AddPlaylistScreen> createState() => _AddPlaylistScreenState();
}

class _AddPlaylistScreenState extends State<AddPlaylistScreen> {
  final _titleCtrl = TextEditingController();
  final _categoryCtrl = TextEditingController();
  final _urlCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  bool _isActive = true;
  bool get isEdit => widget.playlistId != null;

  @override
  void initState() {
    super.initState();

    final data = widget.oldData;
    if (data != null) {
      _titleCtrl.text = data['title'] ?? '';
      _categoryCtrl.text = data['category'] ?? '';
      _urlCtrl.text = data['youtubeUrl'] ?? '';
      _descCtrl.text = data['description'] ?? '';
      _isActive = data['isActive'] ?? true;
    }
  }

  Future<void> _savePlaylist() async {
    final data = {
      'title': _titleCtrl.text.trim(),
      'category': _categoryCtrl.text.trim(),
      'youtubeUrl': _urlCtrl.text.trim(),
      'description': _descCtrl.text.trim(),
      'isActive': _isActive,
      'createdAt': DateTime.now(),
    };

    final ref = FirebaseFirestore.instance.collection('admin_playlists');

    if (isEdit) {
      await ref.doc(widget.playlistId).update(data);
    } else {
      await ref.add(data);
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _categoryCtrl.dispose();
    _urlCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  Widget _field(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Playlist' : 'Tambah Playlist'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _field('Judul Playlist', _titleCtrl),
          _field('Kategori, contoh: lofi / rain / cafe', _categoryCtrl),
          _field('Link YouTube', _urlCtrl),
          _field('Deskripsi', _descCtrl),
          SwitchListTile(
            title: const Text('Aktif'),
            value: _isActive,
            onChanged: (value) {
              setState(() => _isActive = value);
            },
          ),
          ElevatedButton.icon(
            onPressed: _savePlaylist,
            icon: const Icon(Icons.save),
            label: Text(isEdit ? 'Update Playlist' : 'Simpan Playlist'),
          ),
        ],
      ),
    );
  }
}