import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../services/api_service.dart';
import '../services/watchlist_service.dart';
import '../widgets/movie_card.dart';
import 'detail_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Movie> _movies = [];
  final ScrollController _scrollController = ScrollController();
  final PageController _heroController = PageController();
  int _page = 1;
  bool _loading = false;
  bool _hasMore = true;
  int _heroIndex = 0;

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
    // Auto-scroll hero every 4 seconds
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 4));
      if (!mounted) return false;
      if (_movies.length > 1) {
        final next = (_heroIndex + 1) % _movies.length.clamp(1, 5);
        _heroController.animateToPage(
          next,
          duration: const Duration(milliseconds: 600),
          curve: Curves.easeInOut,
        );
      }
      return true;
    });
  }

  Future<void> _loadMore() async {
    if (_loading || !_hasMore) return;
    setState(() => _loading = true);
    try {
      final newMovies = await ApiService.fetchTrending(page: _page);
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
    _heroController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0F0F),
      body: _movies.isEmpty && _loading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFE50914)))
          : CustomScrollView(
        controller: _scrollController,
        slivers: [
          // App bar
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 52, 16, 8),
              child: Row(
                children: const [
                  Text('Movie', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white)),
                  Text('Lyf', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Color(0xFFE50914))),
                ],
              ),
            ),
          ),

          // Hero carousel
          if (_movies.isNotEmpty)
            SliverToBoxAdapter(child: _buildHero()),

          // Section title
          const SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(16, 24, 16, 12),
              child: Text('Trending This Week',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
            ),
          ),

          // Movie grid
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                    (_, i) {
                  if (i == _movies.length) {
                    return const Center(child: CircularProgressIndicator(color: Color(0xFFE50914)));
                  }
                  return MovieCard(movie: _movies[i]);
                },
                childCount: _movies.length + (_hasMore ? 1 : 0),
              ),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 0.65,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
              ),
            ),
          ),

          const SliverToBoxAdapter(child: SizedBox(height: 24)),
        ],
      ),
    );
  }

  Widget _buildHero() {
    final featured = _movies.take(5).toList();
    return SizedBox(
      height: 480,
      child: Stack(
        children: [
          // Page view
          PageView.builder(
            controller: _heroController,
            itemCount: featured.length,
            onPageChanged: (i) => setState(() => _heroIndex = i),
            itemBuilder: (_, i) {
              final movie = featured[i];
              return GestureDetector(
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => DetailScreen(movie: movie))),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Backdrop
                    movie.backdropUrl.isNotEmpty
                        ? Image.network(movie.backdropUrl, fit: BoxFit.cover)
                        : Image.network(movie.posterUrl, fit: BoxFit.cover),

                    // Gradient
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [Color(0xFF0F0F0F), Colors.transparent, Colors.transparent],
                          stops: [0.0, 0.5, 1.0],
                        ),
                      ),
                    ),

                    // Text + buttons
                    Positioned(
                      bottom: 48,
                      left: 20,
                      right: 20,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(movie.title,
                              style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                  shadows: [Shadow(blurRadius: 8, color: Colors.black)])),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              const Icon(Icons.star, color: Colors.amber, size: 16),
                              const SizedBox(width: 4),
                              Text(movie.voteAverage.toStringAsFixed(1),
                                  style: const TextStyle(color: Colors.white70, fontSize: 13)),
                              const SizedBox(width: 12),
                              Text(movie.year,
                                  style: const TextStyle(color: Colors.white38, fontSize: 13)),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              // Info button
                              OutlinedButton.icon(
                                onPressed: () => Navigator.push(context,
                                    MaterialPageRoute(builder: (_) => DetailScreen(movie: movie))),
                                icon: const Icon(Icons.info_outline, size: 16, color: Colors.white),
                                label: const Text('More Info', style: TextStyle(color: Colors.white)),
                                style: OutlinedButton.styleFrom(
                                  side: const BorderSide(color: Colors.white38),
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                ),
                              ),
                              const SizedBox(width: 10),
                              // Watchlist button
                              _WatchlistButton(movie: movie),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

          // Dot indicators
          Positioned(
            bottom: 20,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(featured.length, (i) => AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                margin: const EdgeInsets.symmetric(horizontal: 3),
                width: _heroIndex == i ? 20 : 6,
                height: 6,
                decoration: BoxDecoration(
                  color: _heroIndex == i ? const Color(0xFFE50914) : Colors.white38,
                  borderRadius: BorderRadius.circular(3),
                ),
              )),
            ),
          ),
        ],
      ),
    );
  }
}

// Separate widget so watchlist state is self-contained
class _WatchlistButton extends StatefulWidget {
  final Movie movie;
  const _WatchlistButton({required this.movie});

  @override
  State<_WatchlistButton> createState() => _WatchlistButtonState();
}

class _WatchlistButtonState extends State<_WatchlistButton> {
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    WatchlistService.isInWatchlist(widget.movie.id)
        .then((v) => setState(() => _saved = v));
  }

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: () async {
        if (_saved) {
          await WatchlistService.removeMovie(widget.movie.id);
        } else {
          await WatchlistService.addMovie(widget.movie);
        }
        setState(() => _saved = !_saved);
      },
      icon: Icon(_saved ? Icons.bookmark : Icons.bookmark_border, size: 16),
      label: Text(_saved ? 'Saved' : '+ Watchlist'),
      style: ElevatedButton.styleFrom(
        backgroundColor: _saved ? const Color(0xFFE50914) : Colors.white24,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      ),
    );
  }
}