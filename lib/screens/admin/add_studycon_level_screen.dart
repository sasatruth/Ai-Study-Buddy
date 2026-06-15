import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AddStudyconLevelScreen extends StatefulWidget {
  final String? levelId;
  final Map<String, dynamic>? oldData;

  const AddStudyconLevelScreen({
    super.key,
    this.levelId,
    this.oldData,
  });

  @override
  State<AddStudyconLevelScreen> createState() => _AddStudyconLevelScreenState();
}

class _AddStudyconLevelScreenState extends State<AddStudyconLevelScreen> {
  final _packIdCtrl = TextEditingController();
  final _requiredMinutesCtrl = TextEditingController();
  final _iconCtrl = TextEditingController();
  final _levelNameCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  bool get isEdit => widget.levelId != null;

  @override
  void initState() {
    super.initState();

    final data = widget.oldData;
    if (data != null) {
      _packIdCtrl.text = data['packId'] ?? '';
      _requiredMinutesCtrl.text = '${data['requiredMinutes'] ?? 0}';
      _iconCtrl.text = data['icon'] ?? '';
      _levelNameCtrl.text = data['levelName'] ?? '';
      _descCtrl.text = data['description'] ?? '';
    }
  }

  Future<void> _saveLevel() async {
    final data = {
      'packId': _packIdCtrl.text.trim(),
      'requiredMinutes': int.tryParse(_requiredMinutesCtrl.text.trim()) ?? 0,
      'icon': _iconCtrl.text.trim(),
      'levelName': _levelNameCtrl.text.trim(),
      'description': _descCtrl.text.trim(),
      'createdAt': DateTime.now(),
    };

    final ref = FirebaseFirestore.instance.collection('studycon_levels');

    if (isEdit) {
      await ref.doc(widget.levelId).update(data);
    } else {
      await ref.add(data);
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  void dispose() {
    _packIdCtrl.dispose();
    _requiredMinutesCtrl.dispose();
    _iconCtrl.dispose();
    _levelNameCtrl.dispose();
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
      appBar:
          AppBar(title: Text(isEdit ? 'Edit Studycon Level' : 'Tambah Studycon Level')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _field('Pack ID, contoh: cute_study', _packIdCtrl),
          _field('Required Minutes, contoh: 60', _requiredMinutesCtrl),
          _field('Icon, contoh: 🌱', _iconCtrl),
          _field('Nama Level', _levelNameCtrl),
          _field('Deskripsi', _descCtrl),
          ElevatedButton.icon(
            onPressed: _saveLevel,
            icon: const Icon(Icons.save),
            label: Text(isEdit ? 'Update Level' : 'Simpan Level'),
          ),
        ],
      ),
    );
  }
}