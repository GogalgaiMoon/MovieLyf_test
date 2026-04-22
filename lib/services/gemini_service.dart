import 'dart:convert';
import 'package:http/http.dart' as http;

class GeminiService {
  // Replace with your real Google AI Studio key
  static const String _apiKey = 'AIzaSyC7nSHbczJhFce4ncO82K4yX5E0WR7rkf4';

  // This appears to be working for you now since 404 changed into JSON parsing.
  // If needed, you can try gemini-2.0-flash instead.
  static const String _model = 'gemini-2.5-flash';

  static const String _baseUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/$_model:generateContent';

  static bool _isLoading = false;

  /// Returns a list like:
  /// [
  ///   {"title": "Movie Title", "reason": "Short reason"},
  /// ]
  static Future<List<Map<String, String>>> getMoviesForMood(String mood) async {
    if (_isLoading) return [];
    _isLoading = true;

    try {
      final url = Uri.parse(_baseUrl);

      final prompt = '''
Recommend exactly 8 real movies for this mood: "$mood".

Rules:
- Only choose real movies that exist in TMDB.
- Keep each reason under 12 words.
- Return only movie title and reason.
''';

      http.Response? response;

      for (int attempt = 0; attempt < 3; attempt++) {
        try {
          response = await http
              .post(
            url,
            headers: {
              'Content-Type': 'application/json',
              'x-goog-api-key': _apiKey,
            },
            body: json.encode({
              'contents': [
                {
                  'parts': [
                    {'text': prompt}
                  ]
                }
              ],
              'generationConfig': {
                'temperature': 0.7,
                'maxOutputTokens': 1024,
                'responseMimeType': 'application/json',
                'responseJsonSchema': {
                  'type': 'array',
                  'items': {
                    'type': 'object',
                    'properties': {
                      'title': {
                        'type': 'string',
                        'description': 'A real movie title'
                      },
                      'reason': {
                        'type': 'string',
                        'description': 'A short reason under 12 words'
                      }
                    },
                    'required': ['title', 'reason']
                  }
                }
              }
            }),
          )
              .timeout(const Duration(seconds: 15));
        } catch (e) {
          if (attempt == 2) rethrow;
          await Future.delayed(Duration(seconds: 2 * (attempt + 1)));
          continue;
        }

        if (response.statusCode == 200) {
          break;
        }

        if (response.statusCode == 429) {
          await Future.delayed(Duration(seconds: 2 * (attempt + 1)));
          continue;
        }

        print('Gemini error ${response.statusCode}: ${response.body}');
        throw Exception('Gemini API error: ${response.statusCode}');
      }

      if (response == null || response.statusCode != 200) {
        throw Exception('Failed after retries: ${response?.statusCode}');
      }

      final data = json.decode(response.body);
      final text = data['candidates']?[0]?['content']?['parts']?[0]?['text'];

      if (text == null || text is! String || text.trim().isEmpty) {
        print('Gemini raw response: ${response.body}');
        throw Exception('Invalid Gemini response format');
      }

      final decoded = json.decode(text);

      if (decoded is! List) {
        throw Exception('Gemini response is not a JSON list');
      }

      final results = decoded
          .whereType<Map>()
          .map<Map<String, String>>((item) => {
        'title': (item['title'] ?? '').toString().trim(),
        'reason': (item['reason'] ?? '').toString().trim(),
      })
          .where((item) => item['title']!.isNotEmpty && item['reason']!.isNotEmpty)
          .toList();

      return results;
    } catch (e) {
      print('GeminiService error: $e');
      return [];
    } finally {
      _isLoading = false;
    }
  }
}
