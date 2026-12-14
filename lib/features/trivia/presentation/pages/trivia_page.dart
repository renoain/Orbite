import 'dart:async';

import 'package:flutter/material.dart';
import 'package:orbite/core/services/trivia_progress.dart';

class Question {
  Question({
    required this.id,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    this.isMatch = false,
  });

  final String id;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final bool isMatch;
}

class TriviaPage extends StatefulWidget {
  const TriviaPage({super.key, this.questions});

  final List<Question>? questions;

  @override
  State<TriviaPage> createState() => _TriviaPageState();
}

class _TriviaPageState extends State<TriviaPage> {
  static const _sessionSize = 10;

  List<Question> _questions = [];
  int _index = 0;
  int? _selected;
  bool _answered = false;
  int _score = 0;
  bool _finished = false;
  Set<String> _completedIds = <String>{};

  @override
  void initState() {
    super.initState();
    _loadProgress();
    _startNewSession();
  }

  Future<void> _loadProgress() async {
    final completed = await TriviaProgress.completedQuestionIds();
    if (!mounted) return;
    setState(() => _completedIds = completed);
  }

  Future<void> _markCompleted(String questionId) async {
    final completed = await TriviaProgress.markCorrect(questionId);
    if (!mounted) return;
    setState(() => _completedIds = completed);
  }

  int get _totalQuestions => _questions.isEmpty ? _sessionSize : _questions.length;

  void _startNewSession() {
    final provided = widget.questions;
    if (provided != null && provided.isNotEmpty) {
      setState(() {
        _questions = List<Question>.of(provided);
        _index = 0;
        _selected = null;
        _answered = false;
        _score = 0;
        _finished = false;
      });
      return;
    }

    var questions = <Question>[];

    final List<Question> mcQuestions = [
      Question(
        id: 'largest_planet',
        question: 'Planet terbesar di tata surya adalah?',
        options: ['Mars', 'Jupiter', 'Saturnus', 'Neptunus'],
        correctIndex: 1,
        explanation: 'Jupiter adalah planet terbesar dengan diameter sekitar 143.000 km.',
      ),
      Question(
        id: 'red_planet',
        question: 'Planet merah dikenal sebagai?',
        options: ['Venus', 'Mars', 'Merkurius', 'Jupiter'],
        correctIndex: 1,
        explanation:
            'Mars disebut planet merah karena oksida besi di permukaannya.',
      ),
      Question(
        id: 'famous_rings',
        question: 'Planet dengan cincin paling terkenal?',
        options: ['Uranus', 'Neptunus', 'Saturnus', 'Jupiter'],
        correctIndex: 2,
        explanation: 'Saturnus memiliki cincin paling mencolok dan terang.',
      ),
      Question(
        id: 'closest_sun',
        question: 'Planet terdekat dengan Matahari?',
        options: ['Venus', 'Merkurius', 'Bumi', 'Mars'],
        correctIndex: 1,
        explanation: 'Merkurius adalah planet terdekat dengan Matahari.',
      ),
      Question(
        id: 'thick_atmosphere',
        question: 'Planet yang memiliki atmosfer tebal?',
        options: ['Merkurius', 'Venus', 'Bumi', 'Mars'],
        correctIndex: 1,
        explanation: 'Venus memiliki atmosfer tebal dari karbon dioksida.',
      ),
      Question(
        id: 'smallest_planet',
        question: 'Planet terkecil di tata surya?',
        options: ['Pluto', 'Merkurius', 'Mars', 'Venus'],
        correctIndex: 1,
        explanation: 'Merkurius adalah planet terkecil setelah Pluto (dulu).',
      ),
      Question(
        id: 'blue_planet',
        question: 'Apa yang disebut "Planet Biru"?',
        options: ['Venus', 'Uranus', 'Neptunus', 'Saturnus'],
        correctIndex: 2,
        explanation: 'Uranus disebut planet biru karena metana di atmosfernya.',
      ),
      Question(
        id: 'jupiter_moons',
        question: 'Berapa bulan yang memiliki Jupiter?',
        options: ['16', '79', '128', '23'],
        correctIndex: 1,
        explanation: 'Jupiter memiliki 79 bulan yang tercatat.',
      ),
    ];

    // 5 pertanyaan pilihan ganda acak
    questions.addAll(mcQuestions.sublist(0, 5));

    // 3 pertanyaan match gambar (Planet Match)
    final matchQuestions = [
      Question(
        id: 'match_thick_atmosphere',
        question: 'Pada planet apa atmosfer tebal?',
        options: ['Mars', 'Jupiter', 'Saturnus', 'Uranus'],
        correctIndex: 1,
        explanation:
            'Jupiter memiliki atmosfer tebal dari hidrogen dan helium.',
        isMatch: true,
      ),
      Question(
        id: 'match_red_surface',
        question: 'Pada planet apa surface merah?',
        options: ['Venus', 'Mars', 'Merkurius', 'Jupiter'],
        correctIndex: 1,
        explanation:
            'Mars disebut planet merah karena oksida besi di permukaannya.',
        isMatch: true,
      ),
      Question(
        id: 'match_rings',
        question: 'Pada planet apa terdapat cincin?',
        options: ['Uranus', 'Neptunus', 'Saturnus', 'Jupiter'],
        correctIndex: 2,
        explanation: 'Saturnus memiliki cincin paling mencolok dan terang.',
        isMatch: true,
      ),
    ];

    questions.addAll(matchQuestions);

    // 2 pertanyaan benar/salah (statement about planet)
    final bsQuestions = [
      Question(
        id: 'true_jupiter_moons',
        question: 'Benar: Jupiter memiliki 79 bulan yang tercatat.',
        options: ['Benar', 'Salah'],
        correctIndex: 0,
        explanation: 'Benar, Jupiter memiliki 79 bulan yang tercatat.',
      ),
      Question(
        id: 'true_venus_distance',
        question:
            'Benar: Venus adalah planet terdekat dari Bumi setelah Merkurius.',
        options: ['Benar', 'Salah'],
        correctIndex: 0,
        explanation:
            'Benar, Venus adalah planet terdekat dari Bumi setelah Merkurius.',
      ),
    ];

    questions.addAll(bsQuestions);

    // Pastikan total 10 pertanyaan (ambil maksimal dari setiap kategori)
    if (questions.length > _sessionSize) {
      questions = questions.sublist(0, _sessionSize);
    } else if (questions.length < _sessionSize) {
      // Tambahkan pertanyaan filler jika kurang dari 10
      while (questions.length < _sessionSize) {
        questions.add(
          Question(
            id: 'filler_${questions.length}',
            question: 'Pertanyaan filler',
            options: ['A', 'B', 'C', 'D'],
            correctIndex: 0,
            explanation: 'Pertanyaan tambahan untuk memenuhi kuota 10.',
          ),
        );
      }
    }

    // Acak urutan keselurangan
    questions.shuffle();

    setState(() {
      _questions = questions;
      _index = 0;
      _selected = null;
      _answered = false;
      _score = 0;
      _finished = false;
    });
  }

  String get progressText => '${_index + 1}/$_totalQuestions';

  bool get isLast => _index == _questions.length - 1;

  double get progress => (_index + (_answered ? 1 : 0)) / _questions.length;

  void _answer(int index) {
    if (_answered) return;
    final question = _questions[_index];
    final correct = index == question.correctIndex;
    setState(() {
      _selected = index;
      _answered = true;
      if (correct) _score++;
    });
    if (correct) {
      unawaited(_markCompleted(question.id));
    }
  }

  void _next() {
    setState(() {
      _index++;
      _selected = null;
      _answered = false;
    });
    if (_index >= _questions.length) {
      setState(() => _finished = true);
    }
  }

  void _restart() {
    setState(() {
      _index = 0;
      _selected = null;
      _answered = false;
      _score = 0;
      _finished = false;
      _startNewSession();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = theme.colorScheme.secondary;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Uji Pengetahuan Tata Surya'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: Colors.white,
      ),
      body: Material(
        type: MaterialType.transparency,
        child: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                children: [
                  _ProgressText(
                    progressText: progressText,
                    accent: accent,
                    totalQuestions: _totalQuestions,
                    completed: _completedIds.length.clamp(0, _totalQuestions),
                  ),
                  const SizedBox(height: 16),
                  Expanded(
                    child: _finished
                        ? _ResultView(
                            score: _score,
                            total: _totalQuestions,
                            onRestart: _restart,
                          )
                        : _QuestionView(
                            question: _questions[_index],
                            index: _index,
                            total: _totalQuestions,
                            selected: _selected,
                            answered: _answered,
                            progress: progress,
                            completed: _completedIds.contains(
                              _questions[_index].id,
                            ),
                            onAnswer: _answer,
                            onNext: _next,
                          ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProgressText extends StatelessWidget {
  final String progressText;
  final Color accent;
  final int totalQuestions;
  final int completed;

  const _ProgressText({
    required this.progressText,
    required this.accent,
    required this.totalQuestions,
    required this.completed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final ratio = totalQuestions == 0 ? 0.0 : completed / totalQuestions;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                'Pertanyaan ',
                style:
                    theme.textTheme.bodySmall?.copyWith(color: Colors.white54),
              ),
              Text(
                progressText,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: accent,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                ' dari $totalQuestions',
                style:
                    theme.textTheme.bodySmall?.copyWith(color: Colors.white54),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(Icons.verified_outlined, size: 14, color: accent),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Progres trivia: $completed/$totalQuestions pertanyaan '
                  'sudah dijawab benar',
                  style:
                      theme.textTheme.bodySmall?.copyWith(color: Colors.white70),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: ratio.clamp(0.0, 1.0),
              minHeight: 3,
              backgroundColor: Colors.white12,
              color: accent,
            ),
          ),
        ],
      ),
    );
  }
}

class _QuestionView extends StatelessWidget {
  const _QuestionView({
    required this.question,
    required this.index,
    required this.total,
    required this.selected,
    required this.answered,
    required this.progress,
    required this.completed,
    required this.onAnswer,
    required this.onNext,
  });

  final Question question;
  final int index;
  final int total;
  final int? selected;
  final bool answered;
  final double progress;
  final bool completed;
  final ValueChanged<int> onAnswer;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = theme.colorScheme.secondary;

    return ListView(
      padding: EdgeInsets.fromLTRB(16, 12, 16, 0),
      children: [
        const SizedBox(height: 16),
        Row(
          children: [
            Text(
              'Pertanyaan ${index + 1} dari $total',
              style: theme.textTheme.bodySmall?.copyWith(color: Colors.white54),
            ),
            const Spacer(),
            Text(
              '${(progress * 100).round()}%',
              style: theme.textTheme.bodySmall?.copyWith(
                color: accent,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 6,
            backgroundColor: Colors.white12,
            color: accent,
          ),
        ),
        const SizedBox(height: 16),
        Material(
          color: const Color(0xFF1A1A1A),
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (completed) ...[
                  Row(
                    children: [
                      Icon(Icons.check_circle, size: 16, color: accent),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Sudah pernah kamu jawab benar',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: accent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                ],
                Text(
                  question.question,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    height: 1.35,
                  ),
                ),
                const SizedBox(height: 16),
                for (var i = 0; i < question.options.length; i++)
                  Padding(
                    padding: EdgeInsets.fromLTRB(16, 0, 16, i == question.options.length - 1 ? 0 : 10),
                    child: _ChoiceTile(
                      letter: String.fromCharCode(65 + i),
                      text: question.options[i],
                      selected: selected == i,
                      correct: i == question.correctIndex,
                      answered: answered,
                      onTap: answered ? null : () => onAnswer(i),
                    ),
                  ),
                if (answered) ...[
                  const SizedBox(height: 16),
                  _FeedbackPanel(
                    correct: selected == question.correctIndex,
                    explanation: question.explanation,
                    actionLabel: index + 1 == total ? 'Lihat Skor' : 'Lanjut',
                    onAction: onNext,
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ChoiceTile extends StatelessWidget {
  const _ChoiceTile({
    required this.letter,
    required this.text,
    required this.selected,
    required this.correct,
    required this.answered,
    required this.onTap,
  });

  final String letter;
  final String text;
  final bool selected;
  final bool correct;
  final bool answered;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isCorrect = answered && correct;
    final isWrong = answered && selected && !correct;
    final dimmed = answered && !isCorrect && !isWrong;

    final Color background;
    final Color border;
    final Color letterColor;
    if (isCorrect) {
      background = Colors.green.withValues(alpha: 0.18);
      border = Colors.greenAccent.withValues(alpha: 0.8);
      letterColor = Colors.greenAccent;
    } else if (isWrong) {
      background = Colors.red.withValues(alpha: 0.16);
      border = Colors.redAccent.withValues(alpha: 0.8);
      letterColor = Colors.redAccent;
    } else if (dimmed) {
      background = Colors.white.withValues(alpha: 0.03);
      border = Colors.white24;
      letterColor = Colors.white54;
    } else {
      background = const Color(0xFF202124);
      border = Colors.white54;
      letterColor = theme.colorScheme.secondary;
    }

    return Semantics(
      button: true,
      enabled: !answered,
      selected: selected,
      label: '$letter. $text',
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            constraints: const BoxConstraints(minHeight: 52),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: border),
            ),
            child: Row(
              children: [
                Container(
                  width: 28,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: letterColor.withValues(alpha: 0.14),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    letter,
                    style: TextStyle(
                      color: letterColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    text,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: dimmed ? Colors.white54 : Colors.white,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                if (isCorrect)
                  const Icon(
                    Icons.check_circle,
                    color: Colors.greenAccent,
                    size: 20,
                  ),
                if (isWrong)
                  const Icon(Icons.cancel, color: Colors.redAccent, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FeedbackPanel extends StatelessWidget {
  const _FeedbackPanel({
    required this.correct,
    required this.explanation,
    required this.actionLabel,
    required this.onAction,
  });

  final bool correct;
  final String explanation;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final color = correct ? Colors.greenAccent : Colors.redAccent;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(
              correct ? Icons.check_circle : Icons.info,
              color: color,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              correct ? 'Benar!' : 'Belum tepat',
              style: TextStyle(color: color, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          explanation,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: Colors.white70,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 14),
        FilledButton(
          onPressed: onAction,
          style: FilledButton.styleFrom(
            backgroundColor: Theme.of(context).colorScheme.secondary,
            foregroundColor: Colors.black,
            minimumSize: const Size.fromHeight(48),
          ),
          child: Text(actionLabel),
        ),
      ],
    );
  }
}

class _ResultView extends StatelessWidget {
  const _ResultView({
    required this.score,
    required this.total,
    required this.onRestart,
  });

  final int score;
  final int total;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = theme.colorScheme.secondary;
    final pct = total == 0 ? 0 : (score / total * 100).round();
    final message = pct >= 80
        ? 'Luar biasa, penguasaanmu tinggi.'
        : pct >= 50
        ? 'Bagus, terus asah rasa penasaranmu.'
        : 'Belum apa-apa, coba lagi sebentar lagi.';
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return ListView(
      padding: EdgeInsets.fromLTRB(24, 24, 24, bottomInset + 104),
      children: [
        Center(
          child: Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.emoji_events, color: accent, size: 48),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Trivia selesai',
          textAlign: TextAlign.center,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          message,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: Colors.white70,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF1A1A1A),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.white12),
          ),
          child: Column(
            children: [
              Text(
                'Skor akhir',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: Colors.white54,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$score / $total',
                style: TextStyle(
                  color: accent,
                  fontSize: 36,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '$pct% benar',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        FilledButton.icon(
          onPressed: onRestart,
          icon: const Icon(Icons.refresh),
          label: const Text('Main Lagi'),
          style: FilledButton.styleFrom(
            backgroundColor: accent,
            foregroundColor: Colors.black,
            minimumSize: const Size.fromHeight(52),
          ),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () => Navigator.pushNamed(context, '/planets'),
          icon: const Icon(Icons.public),
          label: const Text('Jelajahi Planet'),
          style: OutlinedButton.styleFrom(
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(52),
            side: const BorderSide(color: Colors.white54),
          ),
        ),
      ],
    );
  }
}
