import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/movie.dart';

class ApiService {
  static const String _apiKey = '4a5a499cfd11a10868964c40fcd8365a';
  static const String _baseUrl = 'https://api.themoviedb.org/3';

  static Future<List<Movie>> fetchTrending({int page = 1}) async {
    final url = Uri.parse('$_baseUrl/trending/movie/week?api_key=$_apiKey&page=$page');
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

  static Future<List<Movie>> fetchByGenre({required int genreId, int page = 1}) async {
    final url = Uri.parse(
        '$_baseUrl/discover/movie?api_key=$_apiKey&with_genres=$genreId&page=$page');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final results = data['results'] as List;
      return results.map((e) => Movie.fromJson(e)).toList();
    } else {
      throw Exception('Failed to fetch genre movies');
    }
  }

  static Future<Map<String, dynamic>> fetchMovieDetails(int movieId) async {
    final detailUrl = Uri.parse(
        '$_baseUrl/movie/$movieId?api_key=$_apiKey&append_to_response=credits,videos');
    final response = await http.get(detailUrl);

    if (response.statusCode == 200) {
      return json.decode(response.body);
    } else {
      throw Exception('Failed to fetch movie details');
    }
  }

  /// Searches TMDB for a movie by exact title and returns the best match.
  /// Returns null if no result found.
  static Future<Movie?> searchMovieByTitle(String title) async {
    if (title.trim().isEmpty) return null;

    final url = Uri.parse(
        '$_baseUrl/search/movie?api_key=$_apiKey&query=${Uri.encodeComponent(title)}&page=1');
    final response = await http.get(url);

    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      final results = data['results'] as List;
      if (results.isEmpty) return null;
      // Pick the first result — TMDB relevance ranking is reliable for exact titles
      return Movie.fromJson(results.first);
    } else {
      return null;
    }
  }
}
