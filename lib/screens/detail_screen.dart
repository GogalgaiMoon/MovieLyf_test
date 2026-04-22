import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/movie.dart';
import '../services/api_service.dart';
import '../services/watchlist_service.dart';

class DetailScreen extends StatefulWidget {
  final Movie movie;
  const DetailScreen({super.key, required this.movie});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  bool _inWatchlist = false;
  Map<String, dynamic>? _details;
  bool _loadingDetails = true;

  @override
  void initState() {
    super.initState();
    WatchlistService.isInWatchlist(widget.movie.id)
        .then((val) => setState(() => _inWatchlist = val));
    _fetchDetails();
  }

  Future<void> _fetchDetails() async {
    try {
      final data = await ApiService.fetchMovieDetails(widget.movie.id);
      setState(() {
        _details = data;
        _loadingDetails = false;
      });
    } catch (e) {
      setState(() => _loadingDetails = false);
    }
  }

  void _toggleWatchlist() async {
    if (_inWatchlist) {
      await WatchlistService.removeMovie(widget.movie.id);
    } else {
      await WatchlistService.addMovie(widget.movie);
    }
    setState(() => _inWatchlist = !_inWatchlist);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      backgroundColor: const Color(0xFF1C1C1C),
      content: Text(
        _inWatchlist ? 'Added to Watchlist' : 'Removed from Watchlist',
        style: const TextStyle(color: Colors.white),
      ),
      duration: const Duration(seconds: 1),
    ));
  }

  String? _getTrailerKey() {
    if (_details == null) return null;
    final videos = _details!['videos']?['results'] as List?;
    if (videos == null || videos.isEmpty) return null;
    final trailer = videos.firstWhere(
          (v) => v['type'] == 'Trailer' && v['site'] == 'YouTube',
      orElse: () => videos.first,
    );
    return trailer['key'];
  }

  List _getCast() {
    if (_details == null) return [];
    return (_details!['credits']?['cast'] as List? ?? []).take(10).toList();
  }

  List _getGenres() {
    if (_details == null) return [];
    return _details!['genres'] as List? ?? [];
  }

  String _getRuntime() {
    if (_details == null) return '';
    final mins = _details!['runtime'];
    if (mins == null) return '';
    final h = mins ~/ 60;
    final m = mins % 60;
    return h > 0 ? '${h}h ${m}m' : '${m}m';
  }

  @override
  Widget build(BuildContext context) {
    final movie = widget.movie;
    final trailerKey = _getTrailerKey();
    final cast = _getCast();
    final genres = _getGenres();
    final runtime = _getRuntime();

    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: CustomScrollView(
        slivers: [
          // Big backdrop header
          SliverAppBar(
            expandedHeight: 420,
            pinned: true,
            backgroundColor: const Color(0xFF0A0A0A),
            leading: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 18),
              ),
            ),
            actions: [
              GestureDetector(
                onTap: _toggleWatchlist,
                child: Container(
                  margin: const EdgeInsets.all(8),
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Icon(
                    _inWatchlist ? Icons.bookmark : Icons.bookmark_border,
                    color: _inWatchlist ? const Color(0xFFE50914) : Colors.white,
                    size: 20,
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  movie.backdropUrl.isNotEmpty
                      ? Image.network(movie.backdropUrl, fit: BoxFit.cover)
                      : movie.posterUrl.isNotEmpty
                      ? Image.network(movie.posterUrl, fit: BoxFit.cover)
                      : Container(color: const Color(0xFF1C1C1C)),
                  // Deep gradient
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [Color(0xFF0A0A0A), Colors.transparent],
                        stops: [0.0, 0.6],
                      ),
                    ),
                  ),
                  // Play button overlay if trailer exists
                  if (trailerKey != null)
                    Center(
                      child: GestureDetector(
                        onTap: () => launchUrl(
                          Uri.parse('https://www.youtube.com/watch?v=$trailerKey'),
                          mode: LaunchMode.externalApplication,
                        ),
                        child: Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: const Color(0xFFE50914),
                            borderRadius: BorderRadius.circular(32),
                          ),
                          child: const Icon(Icons.play_arrow, color: Colors.white, size: 36),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // Title
                  Text(movie.title,
                      style: const TextStyle(
                          color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold, height: 1.2)),
                  const SizedBox(height: 12),

                  // Meta row
                  Wrap(
                    spacing: 16,
                    runSpacing: 6,
                    children: [
                      Row(mainAxisSize: MainAxisSize.min, children: [
                        const Icon(Icons.star, color: Colors.amber, size: 16),
                        const SizedBox(width: 4),
                        Text(movie.voteAverage.toStringAsFixed(1),
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ]),
                      if (movie.year.isNotEmpty)
                        Text(movie.year, style: const TextStyle(color: Colors.white54)),
                      if (runtime.isNotEmpty)
                        Text(runtime, style: const TextStyle(color: Colors.white54)),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Genre chips
                  if (genres.isNotEmpty)
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: genres.map((g) => Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                        decoration: BoxDecoration(
                          border: Border.all(color: const Color(0xFFE50914).withAlpha(150)),
                          borderRadius: BorderRadius.circular(20),
                          color: const Color(0xFFE50914).withAlpha(25),
                        ),
                        child: Text(g['name'],
                            style: const TextStyle(color: Colors.white70, fontSize: 12)),
                      )).toList(),
                    ),

                  const SizedBox(height: 20),

                  // Trailer button
                  if (trailerKey != null) ...[
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () => launchUrl(
                          Uri.parse('https://www.youtube.com/watch?v=$trailerKey'),
                          mode: LaunchMode.externalApplication,
                        ),
                        icon: const Icon(Icons.play_circle_outline, color: Colors.white),
                        label: const Text('Watch Trailer on YouTube',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFE50914),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Overview
                  const Text('Overview',
                      style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Text(
                    movie.overview.isNotEmpty ? movie.overview : 'No overview available.',
                    style: const TextStyle(color: Colors.white60, fontSize: 14, height: 1.7),
                  ),

                  // Cast
                  if (cast.isNotEmpty) ...[
                    const SizedBox(height: 28),
                    const Text('Cast',
                        style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 14),
                    SizedBox(
                      height: 110,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: cast.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 12),
                        itemBuilder: (_, i) {
                          final actor = cast[i];
                          final photo = actor['profile_path'];
                          return Column(
                            children: [
                              CircleAvatar(
                                radius: 36,
                                backgroundColor: const Color(0xFF1C1C1C),
                                backgroundImage: photo != null
                                    ? NetworkImage('https://image.tmdb.org/t/p/w185$photo')
                                    : null,
                                child: photo == null
                                    ? const Icon(Icons.person, color: Colors.white38, size: 30)
                                    : null,
                              ),
                              const SizedBox(height: 6),
                              SizedBox(
                                width: 72,
                                child: Text(
                                  actor['name'] ?? '',
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(color: Colors.white60, fontSize: 11),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                  ],

                  // Loading indicator for details
                  if (_loadingDetails) ...[
                    const SizedBox(height: 20),
                    const Center(child: CircularProgressIndicator(color: Color(0xFFE50914), strokeWidth: 2)),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}