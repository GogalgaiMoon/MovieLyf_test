import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/movie.dart';

class WatchlistService {
  static const _key = 'watchlist';

  static Future<List<Movie>> getWatchlist() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getStringList(_key) ?? [];
    return data.map((e) => Movie.fromJson(json.decode(e))).toList();
  }

  static Future<void> addMovie(Movie movie) async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getStringList(_key) ?? [];
    final encoded = json.encode({
      'id': movie.id,
      'title': movie.title,
      'overview': movie.overview,
      'poster_path': movie.posterPath,
      'vote_average': movie.voteAverage,
      'release_date': movie.releaseDate,
    });
    if (!data.contains(encoded)) {
      data.add(encoded);
      await prefs.setStringList(_key, data);
    }
  }

  static Future<void> removeMovie(int movieId) async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getStringList(_key) ?? [];
    data.removeWhere((e) {
      final decoded = json.decode(e);
      return decoded['id'] == movieId;
    });
    await prefs.setStringList(_key, data);
  }

  static Future<bool> isInWatchlist(int movieId) async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getStringList(_key) ?? [];
    return data.any((e) => json.decode(e)['id'] == movieId);
  }
}