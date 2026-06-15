import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AddThemeScreen extends StatefulWidget {
  final String? themeId;
  final Map<String, dynamic>? oldData;

  const AddThemeScreen({
    super.key,
    this.themeId,
    this.oldData,
  });

  @override
  State<AddThemeScreen> createState() => _AddThemeScreenState();
}

class _AddThemeScreenState extends State<AddThemeScreen> {
  final _nameCtrl = TextEditingController();
  final _primaryCtrl = TextEditingController();
  final _backgroundCtrl = TextEditingController();
  final _accentCtrl = TextEditingController();
  final _textCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  bool _isActive = true;

  bool get isEdit => widget.themeId != null;

  @override
  void initState() {
    super.initState();

    final data = widget.oldData;
    if (data != null) {
      _nameCtrl.text = data['themeName'] ?? '';
      _primaryCtrl.text = data['primaryColor'] ?? '#6C63FF';
      _backgroundCtrl.text = data['backgroundColor'] ?? '#F8F7FC';
      _accentCtrl.text = data['accentColor'] ?? '#FFB703';
      _textCtrl.text = data['textColor'] ?? '#222222';
      _descCtrl.text = data['description'] ?? '';
      _isActive = data['isActive'] ?? true;
    } else {
      _primaryCtrl.text = '#6C63FF';
      _backgroundCtrl.text = '#F8F7FC';
      _accentCtrl.text = '#FFB703';
      _textCtrl.text = '#222222';
    }
  }

  Future<void> _saveTheme() async {
    final data = {
      'themeName': _nameCtrl.text.trim(),
      'primaryColor': _primaryCtrl.text.trim(),
      'backgroundColor': _backgroundCtrl.text.trim(),
      'accentColor': _accentCtrl.text.trim(),
      'textColor': _textCtrl.text.trim(),
      'description': _descCtrl.text.trim(),
      'isActive': _isActive,
      'createdAt': DateTime.now(),
    };

    final ref = FirebaseFirestore.instance.collection('themes');

    if (isEdit) {
      await ref.doc(widget.themeId).update(data);
    } else {
      await ref.add(data);
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _primaryCtrl.dispose();
    _backgroundCtrl.dispose();
    _accentCtrl.dispose();
    _textCtrl.dispose();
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
        title: Text(isEdit ? 'Edit Tema' : 'Tambah Tema'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _field('Nama Tema', _nameCtrl),
          _field('Primary Color, contoh #6C63FF', _primaryCtrl),
          _field('Background Color, contoh #F8F7FC', _backgroundCtrl),
          _field('Accent Color, contoh #FFB703', _accentCtrl),
          _field('Text Color, contoh #222222', _textCtrl),
          _field('Deskripsi', _descCtrl),
          SwitchListTile(
            title: const Text('Aktif'),
            value: _isActive,
            onChanged: (value) {
              setState(() => _isActive = value);
            },
          ),
          ElevatedButton.icon(
            onPressed: _saveTheme,
            icon: const Icon(Icons.save),
            label: Text(isEdit ? 'Update Tema' : 'Simpan Tema'),
          ),
        ],
      ),
    );
  }
}