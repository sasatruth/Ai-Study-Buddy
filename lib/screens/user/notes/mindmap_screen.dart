import 'package:flutter/material.dart';

class MindMapScreen extends StatelessWidget {
  final String noteTitle;
  final List<String> nodes;

  const MindMapScreen({
    super.key,
    required this.noteTitle,
    required this.nodes,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(noteTitle),
      ),
      body: nodes.isEmpty
          ? const Center(
              child: Text('Belum ada mind map.'),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: nodes.length,
              itemBuilder: (context, index) {
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      child: Text('${index + 1}'),
                    ),
                    title: Text(nodes[index]),
                  ),
                );
              },
            ),
    );
  }
}