import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../services/api_service.dart';
import '../widgets/movie_card.dart';

class _GenreItem {
  final int id;
  final String name;
  final String subtitle;
  final IconData icon;
  final Color color;

  const _GenreItem({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.icon,
    required this.color,
  });
}

const List<_GenreItem> _genres = [
  _GenreItem(
    id: 28,
    name: 'Action',
    subtitle: 'Big set pieces, velocity, and pure momentum.',
    icon: Icons.local_fire_department_rounded,
    color: Color(0xFFE50914),
  ),
  _GenreItem(
    id: 35,
    name: 'Comedy',
    subtitle: 'Easy watches, lighter tone, strong rewatch value.',
    icon: Icons.sentiment_very_satisfied_rounded,
    color: Color(0xFFFFB300),
  ),
  _GenreItem(
    id: 27,
    name: 'Horror',
    subtitle: 'Dread, shocks, and darker late-night picks.',
    icon: Icons.dark_mode_rounded,
    color: Color(0xFF8E24AA),
  ),
  _GenreItem(
    id: 10749,
    name: 'Romance',
    subtitle: 'Heart-led stories with softer pacing.',
    icon: Icons.favorite_rounded,
    color: Color(0xFFD81B60),
  ),
  _GenreItem(
    id: 878,
    name: 'Sci-Fi',
    subtitle: 'Ideas first, scale second, always immersive.',
    icon: Icons.rocket_launch_rounded,
    color: Color(0xFF00ACC1),
  ),
  _GenreItem(
    id: 18,
    name: 'Drama',
    subtitle: 'Character-heavy stories with emotional weight.',
    icon: Icons.theater_comedy_rounded,
    color: Color(0xFF43A047),
  ),
  _GenreItem(
    id: 16,
    name: 'Animation',
    subtitle: 'Stylized worlds, warmth, and precision.',
    icon: Icons.auto_awesome_rounded,
    color: Color(0xFFFB8C00),
  ),
  _GenreItem(
    id: 53,
    name: 'Thriller',
    subtitle: 'Suspense, pressure, and tight pacing.',
    icon: Icons.visibility_rounded,
    color: Color(0xFF607D8B),
  ),
];

class GenreScreen extends StatelessWidget {
  const GenreScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F0F),
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(16, 22, 16, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Genres',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        height: 1.1,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Browse cleanly by tone, pace, and type of watch.',
                      style: TextStyle(
                        color: Colors.white54,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverList(
              delegate: SliverChildBuilderDelegate(
                    (_, i) {
                  final genre = _genres[i];
                  return _GenreRowCard(genre: genre);
                },
                childCount: _genres.length,
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 20)),
          ],
        ),
      ),
    );
  }
}

class _GenreRowCard extends StatelessWidget {
  final _GenreItem genre;

  const _GenreRowCard({required this.genre});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 6, 12, 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => GenreMoviesScreen(
              genreId: genre.id,
              genreName: genre.name,
              accentColor: genre.color,
            ),
          ),
        ),
        child: Ink(
          decoration: BoxDecoration(
            color: const Color(0xFF151515),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white10),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 14, 16),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: genre.color.withAlpha(28),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(genre.icon, color: genre.color, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        genre.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        genre.subtitle,
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 12.5,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                const Icon(Icons.chevron_right_rounded, color: Colors.white30, size: 22),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class GenreMoviesScreen extends StatefulWidget {
  final int genreId;
  final String genreName;
  final Color accentColor;

  const GenreMoviesScreen({
    super.key,
    required this.genreId,
    required this.genreName,
    required this.accentColor,
  });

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

    if (!mounted) return;
    setState(() => _loading = true);

    try {
      final newMovies = await ApiService.fetchByGenre(
        genreId: widget.genreId,
        page: _page,
      );

      if (!mounted) return;

      setState(() {
        _movies.addAll(newMovies);
        _page++;
        _hasMore = newMovies.isNotEmpty;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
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
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 150,
            backgroundColor: const Color(0xFF0F0F0F),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            flexibleSpace: FlexibleSpaceBar(
              titlePadding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
              title: Text(
                widget.genreName,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 22,
                ),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      widget.accentColor.withAlpha(70),
                      const Color(0xFF0F0F0F),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: Text(
                'Popular picks in this lane.',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 13,
                ),
              ),
            ),
          ),
          if (_movies.isEmpty && _loading)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: CircularProgressIndicator(color: Color(0xFFE50914)),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                      (_, i) {
                    if (i == _movies.length) {
                      return const Center(
                        child: CircularProgressIndicator(color: Color(0xFFE50914)),
                      );
                    }
                    return MovieCard(movie: _movies[i]);
                  },
                  childCount: _movies.length + (_hasMore ? 1 : 0),
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.65,
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 12,
                ),
              ),
            ),
          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }
}
