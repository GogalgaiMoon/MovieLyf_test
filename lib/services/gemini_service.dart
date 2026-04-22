import 'dart:convert';
import 'package:http/http.dart' as http;

class GeminiService {
  static const String _apiKey = 'AIzaSyA9iGi7nOoltXTBKEq8XfO3HU4lVB3CBH4';
  static const String _baseUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-1.5-flash:generateContent';

  /// Returns a list of {title, reason} maps for the given mood
  static Future<List<Map<String, String>>> getMoviesForMood(String mood) async {
    final url = Uri.parse('$_baseUrl?key=$_apiKey');

    final prompt = '''
You are a world-class film curator. A user is feeling "$mood" right now.

Recommend exactly 8 movies that perfectly match this mood. 
For each movie give a one-sentence reason (max 12 words) why it fits the mood.

Respond ONLY with valid JSON — no markdown, no backticks, no explanation.
Format:
[
  {"title": "Exact Movie Title", "reason": "One sentence reason here."},
  ...
]
''';

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'contents': [
          {
            'parts': [
              {'text': prompt}
            ]
          }
        ],
        'generationConfig': {
          'temperature': 0.8,
          'maxOutputTokens': 1024,
        }
      }),
    );

    if (response.statusCode != 200) {
      throw Exception('Gemini API error: ${response.statusCode}');
    }

    final data = json.decode(response.body);
    final text = data['candidates'][0]['content']['parts'][0]['text'] as String;

    // Strip any accidental markdown fences
    final cleaned = text
        .replaceAll('```json', '')
        .replaceAll('```', '')
        .trim();

    final List<dynamic> parsed = json.decode(cleaned);
    return parsed
        .map((e) => {
      'title': (e['title'] ?? '').toString(),
      'reason': (e['reason'] ?? '').toString(),
    })
        .toList();
  }
}
