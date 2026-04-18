import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../services/watchlist_service.dart';
import '../widgets/movie_card.dart';

class WatchlistScreen extends StatefulWidget {
  const WatchlistScreen({super.key});

  @override
  State<WatchlistScreen> createState() => _WatchlistScreenState();
}

class _WatchlistScreenState extends State<WatchlistScreen> {
  List<Movie> _movies = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final movies = await WatchlistService.getWatchlist();
    setState(() {
      _movies = movies;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F0F),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 20, 16, 16),
              child: Text('Watchlist', style: TextStyle(
                  fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white)),
            ),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator(color: Color(0xFFE50914)))
                  : _movies.isEmpty
                  ? const Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.bookmark_border, color: Colors.white24, size: 56),
                    SizedBox(height: 12),
                    Text('No movies saved yet.',
                        style: TextStyle(color: Colors.white38, fontSize: 15)),
                    SizedBox(height: 6),
                    Text('Tap ＋ on any movie to add it here.',
                        style: TextStyle(color: Colors.white24, fontSize: 13)),
                  ],
                ),
              )
                  : GridView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.65,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                itemCount: _movies.length,
                itemBuilder: (_, i) => MovieCard(movie: _movies[i]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}