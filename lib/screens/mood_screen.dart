import 'package:flutter/material.dart';
import '../models/movie.dart';
import '../services/gemini_service.dart';
import '../services/api_service.dart';
import 'detail_screen.dart';

// A mood entry with display label, emoji, gradient colors, and prompt string
class _Mood {
  final String label;
  final String emoji;
  final List<Color> colors;
  final String prompt;

  const _Mood({
    required this.label,
    required this.emoji,
    required this.colors,
    required this.prompt,
  });
}

const List<_Mood> _moods = [
  _Mood(
    label: 'Happy',
    emoji: '😄',
    colors: [Color(0xFFFF8C00), Color(0xFFFFD700)],
    prompt: 'happy, joyful, uplifting, feel-good',
  ),
  _Mood(
    label: 'Sad',
    emoji: '😢',
    colors: [Color(0xFF1A237E), Color(0xFF3949AB)],
    prompt: 'melancholic, emotional, tearjerker, bittersweet',
  ),
  _Mood(
    label: 'Hyped',
    emoji: '⚡',
    colors: [Color(0xFFE50914), Color(0xFFFF5722)],
    prompt: 'action-packed, adrenaline, high energy, thrilling',
  ),
  _Mood(
    label: 'Cosy',
    emoji: '☕',
    colors: [Color(0xFF4E342E), Color(0xFF8D6E63)],
    prompt: 'cosy, warm, comfort, light-hearted, feel-good',
  ),
  _Mood(
    label: 'Scared',
    emoji: '👻',
    colors: [Color(0xFF1B1B2F), Color(0xFF6A0DAD)],
    prompt: 'scary, horror, suspenseful, terrifying, chilling',
  ),
  _Mood(
    label: 'Romantic',
    emoji: '💕',
    colors: [Color(0xFFAD1457), Color(0xFFE91E8C)],
    prompt: 'romantic, love story, heartwarming, passionate',
  ),
  _Mood(
    label: 'Curious',
    emoji: '🔍',
    colors: [Color(0xFF00695C), Color(0xFF26A69A)],
    prompt: 'mind-bending, thought-provoking, mysterious, cerebral',
  ),
  _Mood(
    label: 'Nostalgic',
    emoji: '🎞️',
    colors: [Color(0xFF4527A0), Color(0xFF7B1FA2)],
    prompt: 'nostalgic, classic, timeless, retro, reminiscent',
  ),
];

class MoodScreen extends StatefulWidget {
  const MoodScreen({super.key});

  @override
  State<MoodScreen> createState() => _MoodScreenState();
}

class _MoodScreenState extends State<MoodScreen> {
  _Mood? _selectedMood;
  bool _loading = false;
  String? _error;

  // Stores {movie, reason} pairs
  List<Map<String, dynamic>> _results = [];

  Future<void> _fetchRecommendations(_Mood mood) async {
    setState(() {
      _loading = true;
      _error = null;
      _results = [];
      _selectedMood = mood;
    });

    try {
      // 1. Ask Gemini for movie titles + reasons
      final geminiResults = await GeminiService.getMoviesForMood(mood.prompt);

      // 2. For each title, fetch real TMDB data concurrently
      final futures = geminiResults.map((entry) async {
        final movie = await ApiService.searchMovieByTitle(entry['title']!);
        if (movie == null) return null;
        return {'movie': movie, 'reason': entry['reason']!};
      });

      final settled = await Future.wait(futures);
      final valid = settled.whereType<Map<String, dynamic>>().toList();

      setState(() {
        _results = valid;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0A0A),
      body: CustomScrollView(
        slivers: [
          // Header
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 52, 16, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: const [
                      Text('Mood', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Colors.white)),
                      Text('Pick', style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, color: Color(0xFFE50914))),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'How are you feeling? We\'ll find the perfect watch.',
                    style: TextStyle(fontSize: 13, color: Colors.white54),
                  ),
                ],
              ),
            ),
          ),

          // Mood grid
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 16, 12, 8),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _moods.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 4,
                  childAspectRatio: 0.85,
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                itemBuilder: (_, i) => _MoodTile(
                  mood: _moods[i],
                  isSelected: _selectedMood == _moods[i],
                  onTap: () => _fetchRecommendations(_moods[i]),
                ),
              ),
            ),
          ),

          // Loading state
          if (_loading)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 60),
                child: Column(
                  children: [
                    const CircularProgressIndicator(color: Color(0xFFE50914)),
                    const SizedBox(height: 20),
                    Text(
                      'Finding ${_selectedMood?.label.toLowerCase() ?? ''} movies for you...',
                      style: const TextStyle(color: Colors.white54, fontSize: 14),
                    ),
                  ],
                ),
              ),
            ),

          // Error state
          if (_error != null && !_loading)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Center(
                  child: Text(_error!,
                      style: const TextStyle(color: Colors.white54, fontSize: 14),
                      textAlign: TextAlign.center),
                ),
              ),
            ),

          // Results header
          if (_results.isNotEmpty && !_loading)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 4),
                child: Row(
                  children: [
                    Text(
                      _selectedMood?.emoji ?? '',
                      style: const TextStyle(fontSize: 18),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${_selectedMood?.label} picks for you',
                      style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),

          // Results list
          if (_results.isNotEmpty && !_loading)
            SliverList(
              delegate: SliverChildBuilderDelegate(
                    (_, i) {
                  final movie = _results[i]['movie'] as Movie;
                  final reason = _results[i]['reason'] as String;
                  return _MoodMovieTile(
                    movie: movie,
                    reason: reason,
                    moodColors: _selectedMood!.colors,
                  );
                },
                childCount: _results.length,
              ),
            ),

          const SliverToBoxAdapter(child: SizedBox(height: 32)),
        ],
      ),
    );
  }
}

// ── Mood chip tile ──────────────────────────────────────────────────────────

class _MoodTile extends StatelessWidget {
  final _Mood mood;
  final bool isSelected;
  final VoidCallback onTap;

  const _MoodTile({
    required this.mood,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isSelected
                ? mood.colors
                : [const Color(0xFF1C1C1C), const Color(0xFF1C1C1C)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isSelected ? mood.colors.last : Colors.white12,
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(mood.emoji, style: const TextStyle(fontSize: 26)),
            const SizedBox(height: 6),
            Text(
              mood.label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : Colors.white60,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Result movie tile ───────────────────────────────────────────────────────

class _MoodMovieTile extends StatelessWidget {
  final Movie movie;
  final String reason;
  final List<Color> moodColors;

  const _MoodMovieTile({
    required this.movie,
    required this.reason,
    required this.moodColors,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => DetailScreen(movie: movie)),
      ),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: const Color(0xFF161616),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white10),
        ),
        child: Row(
          children: [
            // Poster
            ClipRRect(
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(14),
                bottomLeft: Radius.circular(14),
              ),
              child: movie.posterUrl.isNotEmpty
                  ? Image.network(
                movie.posterUrl,
                width: 80,
                height: 118,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => _posterPlaceholder(),
              )
                  : _posterPlaceholder(),
            ),

            // Info
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      movie.title,
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.star, color: Colors.amber, size: 12),
                        const SizedBox(width: 3),
                        Text(
                          movie.voteAverage.toStringAsFixed(1),
                          style: const TextStyle(color: Colors.white60, fontSize: 11),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          movie.year,
                          style: const TextStyle(color: Colors.white38, fontSize: 11),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Gemini reason pill
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: moodColors),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        reason,
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w500),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const Padding(
              padding: EdgeInsets.only(right: 12),
              child: Icon(Icons.chevron_right, color: Colors.white24, size: 20),
            ),
          ],
        ),
      ),
    );
  }

  Widget _posterPlaceholder() {
    return Container(
      width: 80,
      height: 118,
      color: const Color(0xFF222222),
      child: const Icon(Icons.movie, color: Colors.white24, size: 28),
    );
  }
}
