import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AddStudyconPackScreen extends StatefulWidget {
  final String? packId;
  final Map<String, dynamic>? oldData;

  const AddStudyconPackScreen({
    super.key,
    this.packId,
    this.oldData,
  });

  @override
  State<AddStudyconPackScreen> createState() => _AddStudyconPackScreenState();
}

class _AddStudyconPackScreenState extends State<AddStudyconPackScreen> {
  final _nameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  bool _isActive = true;
  bool get isEdit => widget.packId != null;

  @override
  void initState() {
    super.initState();

    final data = widget.oldData;
    if (data != null) {
      _nameCtrl.text = data['packName'] ?? '';
      _descCtrl.text = data['description'] ?? '';
      _isActive = data['isActive'] ?? true;
    }
  }

  Future<void> _savePack() async {
    final data = {
      'packName': _nameCtrl.text.trim(),
      'description': _descCtrl.text.trim(),
      'isActive': _isActive,
      'createdAt': DateTime.now(),
    };

    final ref = FirebaseFirestore.instance.collection('studycon_packs');

    if (isEdit) {
      await ref.doc(widget.packId).update(data);
    } else {
      await ref.add(data);
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar:
          AppBar(title: Text(isEdit ? 'Edit Studycon Pack' : 'Tambah Studycon Pack')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _nameCtrl,
            decoration: const InputDecoration(
              labelText: 'Nama Pack',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _descCtrl,
            decoration: const InputDecoration(
              labelText: 'Deskripsi',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            title: const Text('Aktif'),
            value: _isActive,
            onChanged: (value) {
              setState(() => _isActive = value);
            },
          ),
          ElevatedButton.icon(
            onPressed: _savePack,
            icon: const Icon(Icons.save),
            label: Text(isEdit ? 'Update Pack' : 'Simpan Pack'),
          ),
        ],
      ),
    );
  }
}