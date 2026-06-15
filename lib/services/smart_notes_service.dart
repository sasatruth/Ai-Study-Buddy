import 'dart:convert';
import 'package:http/http.dart' as http;

class SmartNotesService {
  // Groq API Key - https://console.groq.com
  // Gratis, tidak perlu kartu kredit!
  static const String apiKey = "YOUR_GROQ_API_KEY";
  static const String _model = 'llama-3.1-8b-instant'; // gratis & cepat
  static const String _baseUrl = 'https://api.groq.com/openai/v1/chat/completions';

  Future<String> _callGroq(String prompt) async {
    final response = await http.post(
      Uri.parse(_baseUrl),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $_apiKey',
      },
      body: jsonEncode({
        'model': _model,
        'messages': [
          {'role': 'user', 'content': prompt}
        ],
        'temperature': 0.7,
        'max_tokens': 1024,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['choices'][0]['message']['content'] as String;
    } else if (response.statusCode == 429) {
      throw Exception('Quota habis sebentar. Tunggu 1 menit lalu coba lagi.');
    } else {
      final error = jsonDecode(response.body);
      final msg = error['error']?['message'] ?? response.body;
      throw Exception('AI error ${response.statusCode}: $msg');
    }
  }

  /// Generate ringkasan singkat dari isi catatan
  Future<String> generateSummary(String noteContent) async {
    if (noteContent.trim().isEmpty) throw Exception('Catatan kosong');

    final prompt = '''
Buat ringkasan singkat dari catatan berikut dalam Bahasa Indonesia.
Maksimal 5 kalimat, format paragraf. Tulis ringkasannya saja tanpa kalimat pembuka.

Catatan:
$noteContent
''';
    return await _callGroq(prompt);
  }

  /// Generate flashcard (Q&A) dari isi catatan
  Future<List<Map<String, String>>> generateFlashcards(
      String noteContent) async {
    if (noteContent.trim().isEmpty) throw Exception('Catatan kosong');

    final prompt = '''
Buat 5 flashcard dari catatan berikut dalam Bahasa Indonesia.
Balas HANYA dengan JSON array yang valid, tanpa teks lain, tanpa markdown.
Format: [{"question":"pertanyaan?","answer":"jawaban singkat"}]

Catatan:
$noteContent
''';

    final result = await _callGroq(prompt);
    return _parseJsonArray(result);
  }

  /// Generate struktur mind map dari isi catatan
  Future<Map<String, dynamic>> generateMindMap(String noteContent) async {
    if (noteContent.trim().isEmpty) throw Exception('Catatan kosong');

    final prompt = '''
Buat struktur mind map dari catatan berikut dalam Bahasa Indonesia.
Balas HANYA dengan JSON object yang valid, tanpa teks lain, tanpa markdown.
Format: {"central":"Topik Utama","branches":[{"title":"Cabang 1","children":["sub1","sub2"]},{"title":"Cabang 2","children":["sub3","sub4"]}]}

Catatan:
$noteContent
''';

    final result = await _callGroq(prompt);
    return _parseJsonObject(result);
  }

  List<Map<String, String>> _parseJsonArray(String raw) {
    final clean = _cleanJson(raw);
    try {
      final parsed = jsonDecode(clean) as List;
      return parsed
          .map((item) => {
                'question': (item['question'] ?? '').toString(),
                'answer': (item['answer'] ?? '').toString(),
              })
          .toList();
    } catch (e) {
      throw Exception('Format response AI tidak valid. Coba lagi.');
    }
  }

  Map<String, dynamic> _parseJsonObject(String raw) {
    final clean = _cleanJson(raw);
    try {
      return jsonDecode(clean) as Map<String, dynamic>;
    } catch (e) {
      throw Exception('Format response AI tidak valid. Coba lagi.');
    }
  }

  String _cleanJson(String raw) {
    String clean = raw.trim();
    clean = clean.replaceAll(RegExp(r'^```json\s*', multiLine: true), '');
    clean = clean.replaceAll(RegExp(r'^```\s*', multiLine: true), '');
    clean = clean.replaceAll(RegExp(r'\s*```$', multiLine: true), '');
    final arrayMatch = RegExp(r'\[[\s\S]*\]').firstMatch(clean);
    final objMatch = RegExp(r'\{[\s\S]*\}').firstMatch(clean);
    if (arrayMatch != null && clean.trimLeft().startsWith('[')) {
      return arrayMatch.group(0)!;
    }
    if (objMatch != null) return objMatch.group(0)!;
    return clean.trim();
  }
}