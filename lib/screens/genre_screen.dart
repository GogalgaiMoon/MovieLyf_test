import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../services/api_service.dart';
import '../widgets/movie_card.dart';

class GenreScreen extends StatelessWidget {
  const GenreScreen({super.key});

  static const List<Map<String, dynamic>> genres = [
    {'id': 28,    'name': 'Action',    'icon': Icons.local_fire_department, 'color': 0xFFE50914},
    {'id': 35,    'name': 'Comedy',    'icon': Icons.sentiment_very_satisfied, 'color': 0xFFF5A623},
    {'id': 27,    'name': 'Horror',    'icon': Icons.nightlight, 'color': 0xFF6A0DAD},
    {'id': 10749, 'name': 'Romance',   'icon': Icons.favorite, 'color': 0xFFE91E8C},
    {'id': 878,   'name': 'Sci-Fi',    'icon': Icons.rocket_launch, 'color': 0xFF00BCD4},
    {'id': 18,    'name': 'Drama',     'icon': Icons.theater_comedy, 'color': 0xFF4CAF50},
    {'id': 16,    'name': 'Animation', 'icon': Icons.animation, 'color': 0xFFFF9800},
    {'id': 53,    'name': 'Thriller',  'icon': Icons.visibility, 'color': 0xFF607D8B},
  ];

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
              child: Text('Genres', style: TextStyle(
                  fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white)),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 1.4,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                ),
                itemCount: genres.length,
                itemBuilder: (_, i) {
                  final g = genres[i];
                  return GestureDetector(
                    onTap: () => Navigator.push(context, MaterialPageRoute(
                      builder: (_) => GenreMoviesScreen(
                        genreId: g['id'],
                        genreName: g['name'],
                      ),
                    )),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Color(g['color']).withAlpha(40),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Color(g['color']).withAlpha(80)),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(g['icon'], color: Color(g['color']), size: 36),
                          const SizedBox(height: 8),
                          Text(g['name'], style: const TextStyle(
                              color: Colors.white, fontWeight: FontWeight.w600, fontSize: 15)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class GenreMoviesScreen extends StatefulWidget {
  final int genreId;
  final String genreName;

  const GenreMoviesScreen({super.key, required this.genreId, required this.genreName});

  @override
  State<GenreMoviesScreen> createState() => _GenreMoviesScreenState();
}

class _GenreMoviesScreenState extends State<GenreMoviesScreen> {
  final List<Movie> _movies = [];
  final ScrollController _scrollController = ScrollController();
  int _page = 1;
  bool _loading = false;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();
    _loadMore();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 300) {
        _loadMore();
      }
    });
  }

  Future<void> _loadMore() async {
    if (_loading || !_hasMore) return;
    setState(() => _loading = true);
    try {
      final newMovies = await ApiService.fetchByGenre(genreId: widget.genreId, page: _page);
      setState(() {
        _movies.addAll(newMovies);
        _page++;
        _hasMore = newMovies.isNotEmpty;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F0F),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F0F0F),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(widget.genreName,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
      body: _movies.isEmpty && _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFE50914)))
          : GridView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.all(12),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.65,
          crossAxisSpacing: 10,
          mainAxisSpacing: 10,
        ),
        itemCount: _movies.length + (_hasMore ? 1 : 0),
        itemBuilder: (_, i) {
          if (i == _movies.length) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFFE50914)));
          }
          return MovieCard(movie: _movies[i]);
        },
      ),
    );
  }
}