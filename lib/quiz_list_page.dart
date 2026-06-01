import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Shows all quizzes inside a package as cards with hero images from Supabase.
/// Usage: Navigator.push(context, MaterialPageRoute(
///   builder: (_) => QuizListPage(packageId: 'pkg_pahlawan_malang', packageTitle: 'Pahlawan Malang'),
/// ));
class QuizListPage extends StatefulWidget {
  final String packageId;
  final String packageTitle;

  const QuizListPage({
    super.key,
    required this.packageId,
    required this.packageTitle,
  });

  @override
  State<QuizListPage> createState() => _QuizListPageState();
}

class _QuizListPageState extends State<QuizListPage> {
  final _supabase = Supabase.instance.client;

  List<_QuizItem> _quizzes = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadQuizzes();
  }

  Future<void> _loadQuizzes() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final data = await _supabase
          .from('quizzes')
          .select('id, title, hero_name, image_url, levels, is_active')
          .eq('package_id', widget.packageId)
          .eq('is_active', true)
          .order('created_at');

      final quizzes = (data as List).map((row) {
        final levels = row['levels'] as Map<String, dynamic>? ?? {};
        final totalLevels = levels.length;

        // Find the highest unlocked level the user could play
        // (levels are stored as {"1": {..., isLocked: false}, "2": {..., isLocked: true}, ...})
        int currentLevel = 1;
        for (int i = 1; i <= totalLevels; i++) {
          final lvl = levels[i.toString()] as Map<String, dynamic>?;
          if (lvl != null && lvl['isLocked'] == false) {
            currentLevel = i;
          }
        }

        return _QuizItem(
          id: row['id'] as String,
          title: row['title'] as String? ?? '',
          heroName: row['hero_name'] as String? ?? '',
          imageUrl: row['image_url'] as String? ?? '',
          totalLevels: totalLevels,
          currentLevel: currentLevel,
        );
      }).toList();

      if (mounted) {
        setState(() {
          _quizzes = quizzes;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF0F4FF),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black87),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          widget.packageTitle,
          style: const TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.w700,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: _buildBody(theme),
    );
  }

  Widget _buildBody(ThemeData theme) {
    if (_loading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF192740)),
      );
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off_rounded, size: 48, color: Colors.grey),
              const SizedBox(height: 12),
              Text('Gagal memuat data', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              Text(_error!, style: theme.textTheme.bodySmall, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadQuizzes,
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (_quizzes.isEmpty) {
      return const Center(
        child: Text('Belum ada quiz tersedia.', style: TextStyle(color: Colors.grey)),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadQuizzes,
      color: const Color(0xFF192740),
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        itemCount: _quizzes.length,
        itemBuilder: (context, index) {
          return _QuizCard(
            number: index + 1,
            quiz: _quizzes[index],
            onTap: () => _onQuizTap(_quizzes[index]),
          );
        },
      ),
    );
  }

  void _onQuizTap(_QuizItem quiz) {
    // TODO: Navigate to quiz detail / level selection page
    // Example:
    // Navigator.push(context, MaterialPageRoute(
    //   builder: (_) => QuizDetailPage(quizId: quiz.id),
    // ));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Membuka: ${quiz.title}')),
    );
  }
}

// ── Data model ────────────────────────────────────────────────────────────────

class _QuizItem {
  final String id;
  final String title;
  final String heroName;
  final String imageUrl;
  final int totalLevels;
  final int currentLevel;

  const _QuizItem({
    required this.id,
    required this.title,
    required this.heroName,
    required this.imageUrl,
    required this.totalLevels,
    required this.currentLevel,
  });
}

// ── Quiz Card ─────────────────────────────────────────────────────────────────

class _QuizCard extends StatelessWidget {
  final int number;
  final _QuizItem quiz;
  final VoidCallback onTap;

  const _QuizCard({
    required this.number,
    required this.quiz,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              // Number badge
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: const Color(0xFF192740),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  '$number',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Title + level info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      quiz.title,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        _LevelPill(
                          label: 'Level ${quiz.currentLevel}',
                          color: const Color(0xFF192740),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Level ${quiz.currentLevel} / ${quiz.totalLevels}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 10),

              // Hero image
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SizedBox(
                  width: 72,
                  height: 72,
                  child: quiz.imageUrl.isNotEmpty
                      ? Image.network(
                          quiz.imageUrl,
                          fit: BoxFit.cover,
                          loadingBuilder: (_, child, progress) {
                            if (progress == null) return child;
                            return Container(
                              color: const Color(0xFFEEF2FF),
                              alignment: Alignment.center,
                              child: const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Color(0xFF192740),
                                ),
                              ),
                            );
                          },
                          errorBuilder: (_, __, ___) => _PlaceholderImage(),
                        )
                      : _PlaceholderImage(),
                ),
              ),

              const SizedBox(width: 6),
              const Icon(Icons.chevron_right_rounded, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Small widgets ─────────────────────────────────────────────────────────────

class _LevelPill extends StatelessWidget {
  final String label;
  final Color color;

  const _LevelPill({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _PlaceholderImage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFEEF2FF),
      alignment: Alignment.center,
      child: const Icon(
        Icons.person_outline_rounded,
        size: 32,
        color: Color(0xFF9AA5BE),
      ),
    );
  }
}
