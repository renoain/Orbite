import 'package:flutter/material.dart';

import 'package:orbite/app/di.dart';
import 'package:orbite/core/error/app_failure.dart';
import 'package:orbite/features/progress/domain/entities/quiz_question.dart';
import 'package:orbite/features/progress/domain/entities/scope_progress.dart';
import 'package:orbite/features/progress/domain/repositories/progress_repository.dart';

class QuizPage extends StatefulWidget {
  final String planetName;
  final ProgressRepository? repository;

  const QuizPage({
    super.key,
    required this.planetName,
    this.repository,
  });

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  static const _planetIds = {
    'merkurius': 'mercury',
    'mercury': 'mercury',
    'venus': 'venus',
    'bumi': 'earth',
    'earth': 'earth',
    'mars': 'mars',
    'jupiter': 'jupiter',
    'saturnus': 'saturn',
    'saturn': 'saturn',
    'uranus': 'uranus',
    'neptunus': 'neptune',
    'neptune': 'neptune',
    'matahari': 'sun',
    'sun': 'sun',
  };

  String get _planetId {
    final lower = widget.planetName.toLowerCase();
    for (final entry in _planetIds.entries) {
      if (lower.contains(entry.key)) return entry.value;
    }
    return 'earth';
  }

  String get _planetName {
    const names = {
      'mercury': 'Merkurius',
      'venus': 'Venus',
      'earth': 'Bumi',
      'mars': 'Mars',
      'jupiter': 'Jupiter',
      'saturn': 'Saturnus',
      'uranus': 'Uranus',
      'neptune': 'Neptunus',
      'sun': 'Matahari',
    };
    return names[_planetId] ?? widget.planetName;
  }

  ProgressRepository get _repository =>
      widget.repository ?? AppDependencies.progressRepository;

  bool _loading = true;
  bool _submitting = false;
  String? _error;
  List<QuizQuestion> _questions = [];
  int _index = 0;
  int _score = 0;
  int? _selected;
  int? _correctIndex;
  bool _answered = false;
  bool _lastCorrect = false;
  String _explanation = '';
  bool _finished = false;
  ScopeProgress? _progress;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final pack = await _repository.getPlanetQuiz(_planetId);
      if (!mounted) return;
      setState(() {
        _questions = pack.questions;
        _progress = pack.progress;
        _loading = false;
      });
    } on AppFailure catch (failure) {
      if (!mounted) return;
      setState(() {
        _error = failure.message;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Kuis tidak bisa dimuat. Coba lagi.';
        _loading = false;
      });
    }
  }

  Future<void> _select(int index) async {
    if (_answered || _submitting) return;
    final question = _questions[_index];
    setState(() => _submitting = true);

    try {
      final result = await _repository.submitAnswer(
        questionId: question.id,
        choiceIndex: index,
      );
      if (!mounted) return;
      setState(() {
        _selected = index;
        _answered = true;
        _lastCorrect = result.correct;
        _correctIndex = result.correctIndex;
        _explanation = result.explanation;
        _progress = result.progress ?? _progress;
        if (result.correct) _score++;
        _submitting = false;
      });
    } on AppFailure catch (failure) {
      if (!mounted) return;
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(failure.message)),
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Jawaban belum bisa dikirim. Coba lagi.')),
      );
    }
  }

  void _next() {
    if (_index + 1 >= _questions.length) {
      setState(() => _finished = true);
    } else {
      setState(() {
        _index++;
        _selected = null;
        _correctIndex = null;
        _answered = false;
        _lastCorrect = false;
        _explanation = '';
      });
    }
  }

  void _restart() {
    setState(() {
      _index = 0;
      _score = 0;
      _selected = null;
      _correctIndex = null;
      _answered = false;
      _lastCorrect = false;
      _explanation = '';
      _finished = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(title: Text('Kuis $_planetName')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.cloud_off, color: Colors.white54),
                    const SizedBox(height: 8),
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton(
                      onPressed: _load,
                      child: const Text('Coba Lagi'),
                    ),
                  ],
                ),
              ),
            )
          : _questions.isEmpty
          ? const Center(
              child: Text(
                'Belum ada kuis untuk planet ini.',
                style: TextStyle(color: Colors.white70),
              ),
            )
          : _finished
          ? _ResultView(
              score: _score,
              total: _questions.length,
              onRestart: _restart,
            )
          : _QuestionView(
              question: _questions[_index],
              index: _index,
              total: _questions.length,
              selected: _selected,
              correctIndex: _correctIndex,
              answered: _answered,
              correct: _lastCorrect,
              explanation: _explanation,
              submitting: _submitting,
              progress: _progress,
              onSelect: _select,
              onNext: _next,
            ),
    );
  }
}

class _QuestionView extends StatelessWidget {
  final QuizQuestion question;
  final int index;
  final int total;
  final int? selected;
  final int? correctIndex;
  final bool answered;
  final bool correct;
  final String explanation;
  final bool submitting;
  final ScopeProgress? progress;
  final void Function(int) onSelect;
  final VoidCallback onNext;

  const _QuestionView({
    required this.question,
    required this.index,
    required this.total,
    required this.selected,
    required this.correctIndex,
    required this.answered,
    required this.correct,
    required this.explanation,
    required this.submitting,
    required this.progress,
    required this.onSelect,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final accent = Theme.of(context).colorScheme.secondary;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Pertanyaan ${index + 1} dari $total',
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white54, fontSize: 13),
              ),
            ),
            if (progress != null)
              Text(
                'Dikuasai ${progress!.correct}/${progress!.total}',
                style: TextStyle(color: accent, fontSize: 12),
              ),
          ],
        ),
        if (submitting) ...[
          const SizedBox(height: 8),
          const LinearProgressIndicator(minHeight: 2),
        ],
        const SizedBox(height: 12),
        Text(
          question.question,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 20),
        ...List.generate(question.options.length, (i) {
          Color bg = Colors.grey[800]!;
          Color border = Colors.white54;
          if (answered) {
            if (i == correctIndex) {
              bg = Colors.green.withValues(alpha: 0.25);
              border = Colors.green;
            } else if (i == selected) {
              bg = Colors.red.withValues(alpha: 0.25);
              border = Colors.red;
            }
          }
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: InkWell(
              onTap: answered || submitting ? null : () => onSelect(i),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: border),
                ),
                child: Text(
                  question.options[i],
                  style: const TextStyle(color: Colors.white, fontSize: 15),
                ),
              ),
            ),
          );
        }),
        if (answered) ...[
          const SizedBox(height: 8),
          Text(
            correct ? 'Benar!' : 'Belum tepat',
            style: TextStyle(
              color: correct ? Colors.greenAccent : Colors.redAccent,
              fontWeight: FontWeight.w700,
            ),
          ),
          if (explanation.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              explanation,
              style: const TextStyle(color: Colors.white70, height: 1.45),
            ),
          ],
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: onNext,
            child: Text(index + 1 >= total ? 'Lihat Skor' : 'Lanjut'),
          ),
        ],
      ],
    );
  }
}

class _ResultView extends StatelessWidget {
  final int score;
  final int total;
  final VoidCallback onRestart;

  const _ResultView({
    required this.score,
    required this.total,
    required this.onRestart,
  });

  @override
  Widget build(BuildContext context) {
    final pct = total == 0 ? 0 : (score / total * 100).round();
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.emoji_events, color: Colors.amber, size: 64),
            const SizedBox(height: 12),
            Text(
              'Skor: $score / $total',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '$pct%',
              style: const TextStyle(color: Colors.white70, fontSize: 16),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: onRestart,
              icon: const Icon(Icons.refresh),
              label: const Text('Ulangi'),
            ),
          ],
        ),
      ),
    );
  }
}
