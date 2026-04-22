import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../services/api_service.dart';
import 'detail_screen.dart';

class _MoodIntent {
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> colors;
  final List<int> genreIds;

  const _MoodIntent({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.colors,
    required this.genreIds,
  });
}

const List<_MoodIntent> _intents = [
  _MoodIntent(
    title: 'Comfort Watch',
    subtitle: 'Easy, warm, and low-stress.',
    icon: Icons.weekend_rounded,
    colors: [Color(0xFF9C6B3F), Color(0xFF5A3E2B)],
    genreIds: [35, 10751, 16],
  ),
  _MoodIntent(
    title: 'Dark Night',
    subtitle: 'Tense, eerie, and a little unsettling.',
    icon: Icons.dark_mode_rounded,
    colors: [Color(0xFF5C2A9D), Color(0xFF1C1731)],
    genreIds: [27, 53, 9648],
  ),
  _MoodIntent(
    title: 'Need Energy',
    subtitle: 'Momentum, action, and pressure.',
    icon: Icons.bolt_rounded,
    colors: [Color(0xFFE50914), Color(0xFF7A0D14)],
    genreIds: [28, 53, 878],
  ),
  _MoodIntent(
    title: 'Something Smart',
    subtitle: 'Mystery, ideas, and pull-you-in pacing.',
    icon: Icons.psychology_alt_rounded,
    colors: [Color(0xFF0D8A7A), Color(0xFF083B36)],
    genreIds: [9648, 878, 53],
  ),
  _MoodIntent(
    title: 'Soft Evening',
    subtitle: 'Romantic, emotional, and easy to settle into.',
    icon: Icons.favorite_rounded,
    colors: [Color(0xFFD63A6E), Color(0xFF6D1633)],
    genreIds: [10749, 18, 35],
  ),
  _MoodIntent(
    title: 'Throwback Feel',
    subtitle: 'Familiar, warm, and rewatch-friendly.',
    icon: Icons.history_rounded,
    colors: [Color(0xFF6F52C8), Color(0xFF2E1E68)],
    genreIds: [10751, 16, 35],
  ),
];

class MoodScreen extends StatefulWidget {
  const MoodScreen({super.key});

  @override
  State<MoodScreen> createState() => _MoodScreenState();
}

class _MoodScreenState extends State<MoodScreen> {
  _MoodIntent? _selectedIntent;
  bool _loading = false;
  String? _error;
  List<Movie> _results = [];
  int _requestId = 0;

  Future<List<Movie>> _safeFetchGenre(int genreId) async {
    try {
      return await ApiService.fetchByGenre(genreId: genreId, page: 1);
    } catch (e) {
      debugPrint('Mood genre fetch failed for $genreId: $e');
      return [];
    }
  }

  int _parseYear(Movie movie) {
    return int.tryParse(movie.year) ?? 0;
  }

  List<Movie> _rankMovies(List<Movie> movies) {
    final sorted = [...movies];
    sorted.sort((a, b) {
      final ratingCompare = b.voteAverage.compareTo(a.voteAverage);
      if (ratingCompare != 0) return ratingCompare;
      return _parseYear(b).compareTo(_parseYear(a));
    });
    return sorted;
  }

  Future<void> _loadIntent(_MoodIntent intent) async {
    final requestId = ++_requestId;

    setState(() {
      _selectedIntent = intent;
      _loading = true;
      _error = null;
      _results = [];
    });

    final genreResults = await Future.wait(
      intent.genreIds.map(_safeFetchGenre),
    );

    if (!mounted || requestId != _requestId) return;

    final unique = <int, Movie>{};
    final maxLength = genreResults.fold<int>(
      0,
          (max, list) => list.length > max ? list.length : max,
    );

    for (int i = 0; i < maxLength; i++) {
      for (final list in genreResults) {
        if (i < list.length) {
          final movie = list[i];
          unique.putIfAbsent(movie.id, () => movie);
        }
      }
    }

    final ranked = _rankMovies(unique.values.toList()).take(18).toList();

    setState(() {
      _loading = false;
      _results = ranked;
      _error = ranked.isEmpty ? 'Nothing strong came back right now.' : null;
    });
  }

  List<Movie> get _featuredPool => _results.take(1).toList();
  List<Movie> get _rowOne => _results.skip(1).take(6).toList();
  List<Movie> get _rowTwo => _results.skip(7).take(6).toList();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF090909),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 52, 16, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RichText(
                    text: const TextSpan(
                      children: [
                        TextSpan(
                          text: 'Tonight',
                          style: TextStyle(
                            fontSize: 29,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            height: 1.05,
                          ),
                        ),
                        TextSpan(
                          text: ' Picks',
                          style: TextStyle(
                            fontSize: 29,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFFE50914),
                            height: 1.05,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Pick the kind of night you want, not a genre.',
                    style: TextStyle(
                      color: Colors.white54,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: SizedBox(
              height: 168,
              child: ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                scrollDirection: Axis.horizontal,
                itemCount: _intents.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (_, i) {
                  final intent = _intents[i];
                  final selected = _selectedIntent == intent;
                  return _IntentCard(
                    intent: intent,
                    selected: selected,
                    onTap: () => _loadIntent(intent),
                  );
                },
              ),
            ),
          ),

          if (_loading)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 56),
                child: Center(
                  child: CircularProgressIndicator(
                    color: Color(0xFFE50914),
                    strokeWidth: 2.2,
                  ),
                ),
              ),
            ),

          if (_error != null && !_loading)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 26, 16, 8),
                child: Text(
                  _error!,
                  style: const TextStyle(
                    color: Colors.white38,
                    fontSize: 14,
                  ),
                ),
              ),
            ),

          if (_featuredPool.isNotEmpty && !_loading)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 12),
                child: Row(
                  children: [
                    Text(
                      _selectedIntent?.title ?? 'Start Here',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Expanded(
                      child: Divider(color: Colors.white12, thickness: 1),
                    ),
                  ],
                ),
              ),
            ),

          if (_featuredPool.isNotEmpty && !_loading)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _FeaturedMovieCard(
                  movie: _featuredPool.first,
                  intent: _selectedIntent!,
                ),
              ),
            ),

          if (_rowOne.isNotEmpty && !_loading)
            SliverToBoxAdapter(
              child: _MovieShelf(
                title: 'Keep It Going',
                movies: _rowOne,
              ),
            ),

          if (_rowTwo.isNotEmpty && !_loading)
            SliverToBoxAdapter(
              child: _MovieShelf(
                title: 'More In This Lane',
                movies: _rowTwo,
              ),
            ),

          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }
}

class _IntentCard extends StatelessWidget {
  final _MoodIntent intent;
  final bool selected;
  final VoidCallback onTap;

  const _IntentCard({
    required this.intent,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 208,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: selected
                ? intent.colors
                : const [Color(0xFF171717), Color(0xFF111111)],
          ),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: selected ? Colors.white24 : Colors.white10,
            width: 1,
          ),
          boxShadow: selected
              ? [
            BoxShadow(
              color: intent.colors.first.withAlpha(28),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ]
              : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              intent.icon,
              color: Colors.white,
              size: 22,
            ),
            const Spacer(),
            Text(
              intent.title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                height: 1.15,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              intent.subtitle,
              style: TextStyle(
                color: selected ? Colors.white70 : Colors.white54,
                fontSize: 12.5,
                height: 1.35,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeaturedMovieCard extends StatelessWidget {
  final Movie movie;
  final _MoodIntent intent;

  const _FeaturedMovieCard({
    required this.movie,
    required this.intent,
  });

  @override
  Widget build(BuildContext context) {
    final imageUrl = movie.backdropUrl.isNotEmpty
        ? movie.backdropUrl
        : movie.posterUrl;

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => DetailScreen(movie: movie)),
      ),
      child: Container(
        height: 220,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          color: const Color(0xFF151515),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            imageUrl.isNotEmpty
                ? Image.network(
              imageUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => _placeholder(),
            )
                : _placeholder(),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomLeft,
                  end: Alignment.topRight,
                  colors: [
                    Colors.black.withOpacity(0.92),
                    Colors.black.withOpacity(0.20),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: intent.colors.first.withAlpha(190),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      'Tonight\'s lead pick',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    movie.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      height: 1.05,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 15),
                      const SizedBox(width: 4),
                      Text(
                        movie.voteAverage.toStringAsFixed(1),
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        movie.year,
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    movie.overview.isNotEmpty
                        ? movie.overview
                        : 'Open details to see more.',
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white60,
                      fontSize: 13,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      color: const Color(0xFF1A1A1A),
      child: const Center(
        child: Icon(Icons.movie_creation_outlined, color: Colors.white24, size: 38),
      ),
    );
  }
}

class _MovieShelf extends StatelessWidget {
  final String title;
  final List<Movie> movies;

  const _MovieShelf({
    required this.title,
    required this.movies,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          SizedBox(
            height: 214,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: movies.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (_, i) => _ShelfMovieCard(movie: movies[i]),
            ),
          ),
        ],
      ),
    );
  }
}

class _ShelfMovieCard extends StatelessWidget {
  final Movie movie;

  const _ShelfMovieCard({required this.movie});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => DetailScreen(movie: movie)),
      ),
      child: SizedBox(
        width: 122,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: movie.posterUrl.isNotEmpty
                    ? Image.network(
                  movie.posterUrl,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  errorBuilder: (_, __, ___) => _placeholder(),
                )
                    : _placeholder(),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              movie.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                height: 1.25,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              movie.year,
              style: const TextStyle(
                color: Colors.white38,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _placeholder() {
    return Container(
      color: const Color(0xFF1A1A1A),
      child: const Icon(Icons.movie, color: Colors.white24, size: 30),
    );
  }
}
