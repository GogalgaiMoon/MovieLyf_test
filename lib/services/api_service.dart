import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/movie.dart';

class ApiService {
  // 🔑 PASTE YOUR TMDB API KEY BELOW (replace the placeholder)
  static const String _apiKey = 'YOUR_TMDB_API_KEY_HERE';
  static const String _baseUrl = 'https://api.themoviedb.org/3';

  static Future<List<Movie>> fetchTrending() async {
    final url = Uri.parse('$_baseUrl/trending/movie/week?api_key=$_apiKey');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final results = data['results'] as List;
      return results.map((e) => Movie.fromJson(e)).toList();
    } else {
      throw Exception('Failed to fetch trending movies');
    }
  }

  static Future<List<Movie>> searchMovies(String query) async {
    if (query.trim().isEmpty) return [];

    final url = Uri.parse(
        '$_baseUrl/search/movie?api_key=$_apiKey&query=${Uri.encodeComponent(query)}');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final results = data['results'] as List;
      return results.map((e) => Movie.fromJson(e)).toList();
    } else {
      throw Exception('Failed to search movies');
    }
  }
}
