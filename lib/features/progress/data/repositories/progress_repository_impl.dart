import 'package:orbite/core/error/app_failure.dart';
import 'package:orbite/core/services/planet_passport.dart';
import 'package:orbite/core/services/trivia_progress.dart';
import 'package:orbite/core/storage/token_storage.dart';
import 'package:orbite/features/progress/data/datasources/progress_remote_data_source.dart';
import 'package:orbite/features/progress/data/models/daily_fact_model.dart';
import 'package:orbite/features/progress/data/models/quiz_answer_result_model.dart';
import 'package:orbite/features/progress/data/models/quiz_pack_model.dart';
import 'package:orbite/features/progress/data/models/scope_progress_model.dart';
import 'package:orbite/features/progress/domain/entities/quiz_answer_result.dart';
import 'package:orbite/features/progress/domain/entities/quiz_pack.dart';
import 'package:orbite/features/progress/domain/entities/zodiac.dart';
import 'package:orbite/features/progress/domain/entities/daily_fact.dart';
import 'package:orbite/features/progress/domain/repositories/progress_repository.dart';

class ProgressRepositoryImpl implements ProgressRepository {
  const ProgressRepositoryImpl(this._remote, this._tokenStorage);

  final ProgressRemoteDataSource _remote;
  final TokenStorage _tokenStorage;

  static const _localZodiacs = {
    'mercury': Zodiac(planetId: 'mercury', sign: 'Kecil', element: 'Tanah', traits: ['Sensitif', 'Analitis']),
    'venus': Zodiac(planetId: 'venus', sign: 'Sangat', element: 'Air', traits: ['Romantis', 'Harmonis']),
    'earth': Zodiac(planetId: 'earth', sign: 'Bumi', element: 'Air', traits: ['Mandiri', 'Praktis']),
    'mars': Zodiac(planetId: 'mars', sign: 'Kuat', element: 'Api', traits: ['Aktif', 'Tekun']),
    'jupiter': Zodiac(planetId: 'jupiter', sign: 'Luas', element: 'Ruang', traits: ['Optimis', 'Melebar']),
    'saturn': Zodiac(planetId: 'saturn', sign: 'Tepat', element: 'Batu', traits: ['Tatib', 'Disipil']),
    'uranus': Zodiac(planetId: 'uranus', sign: 'Unik', element: 'Air', traits: ['Inovatif', 'Acak']),
    'neptune': Zodiac(planetId: 'neptune', sign: 'Dalam', element: 'Air', traits: ['Dewa', 'Intuitif']),
  };

  static const _localDailyFacts = [
    'Merkurius tidak memiliki atmosfer penyimpan panas, sehingga suhunya melonjak dari -180°C siang hingga -190°C malam.',
    'Satu hari di Venus lebih panjang dari satu tahunnya: rotasi 243 hari Bumi, orbit 225 hari Bumi.',
    'Olympus Mons di Mars setinggi hampir tiga kali Gunung Everest.',
    'Bintik Merah Besar Jupiter adalah badai yang sudah berlangsung ratusan tahun dan cukup lebar untuk menampung Bumi.',
    'Cincin Saturnus sebagian besar terbuat dari es dan batuan, dengan ketebalan ratusan meter saja.',
    'Uranus berotasi miring hampir 98 derajat, tampak seperti menggelinding mengelilingi Matahari.',
    'Angin di Neptunus bisa mencapai 2.100 km/jam, tercepat di tata surya.',
    'Matahari menyumbang sekitar 99,86% dari seluruh massa tata surya.',
    'Cahaya Matahari butuh sekitar 8 menit 20 detik untuk mencapai Bumi.',
    'Terdapat lebih dari 200 bulan yang diketahui mengorbit planet-planet di tata surya kita.',
    'Satu hari di Venus lebih panjang dari satu tahunnya.',
    'Bumi adalah planet terpadat di tata surya.',
  ];

  @override
  Future<QuizPack> getPlanetQuiz(String planetId) =>
      _remote.getPlanetQuiz(planetId);

  @override
  Future<QuizPack> getTrivia() async {
    final pack = await _remote.getTrivia();
    if (pack.progress != null) return pack;

    final localIds = await TriviaProgress.completedQuestionIds();
    final questionIds = pack.questions.map((question) => question.id).toSet();
    final completed = localIds
        .map(int.tryParse)
        .whereType<int>()
        .where(questionIds.contains)
        .toSet();

    return QuizPackModel(
      questions: pack.questions,
      progress: ScopeProgressModel(
        total: pack.questions.length,
        correct: completed.length,
        completed:
            pack.questions.isNotEmpty && completed.length == pack.questions.length,
        completedQuestionIds: completed,
      ),
    );
  }

  @override
  Future<QuizAnswerResult> submitAnswer({
    required int questionId,
    required int choiceIndex,
    int? totalQuestions,
  }) async {
    final result = await _remote.submitAnswer(
      questionId: questionId,
      choiceIndex: choiceIndex,
    );
    if (result.progress != null || result.scope != 'trivia') return result;

    final localIds = await TriviaProgress.markCorrect(questionId.toString());
    final completed = localIds.map(int.tryParse).whereType<int>().toSet();
    final total = totalQuestions ?? completed.length;
    final correct = completed.length > total ? total : completed.length;

    return QuizAnswerResultModel(
      questionId: result.questionId,
      correct: result.correct,
      correctIndex: result.correctIndex,
      explanation: result.explanation,
      scope: result.scope,
      planetId: result.planetId,
      progress: ScopeProgressModel(
        total: total,
        correct: correct,
        completed: total > 0 && correct >= total,
        completedQuestionIds: completed,
      ),
    );
  }

  @override
  Future<Set<String>> visitedPlanets() async {
    final local = await PlanetPassport.visitedPlanets();
    if (!await _hasToken()) return local;

    try {
      final server = await _remote.passport();
      await PlanetPassport.saveAll(server);
      return server;
    } on AppFailure {
      return local;
    }
  }

  @override
  Future<void> markExplored(String planetName) async {
    await PlanetPassport.markExplored(planetName);
    if (!await _hasToken()) return;

    try {
      await _remote.markPassport(planetName);
    } on AppFailure {
      // Offline atau token tidak valid: progress lokal tetap tersimpan.
    }
  }

  @override
  Future<Zodiac> getZodiac({String? planetId}) async {
    final id = planetId?.toLowerCase() ?? 'earth';
    if (_localZodiacs.containsKey(id)) {
      return _localZodiacs[id]!;
    }
    try {
      return await _remote.getZodiac(planetId: planetId);
    } on AppFailure catch (_) {
      return const Zodiac(planetId: 'earth', sign: 'Bumi', element: 'Air', traits: ['Praktis']);
    }
  }

  @override
  Future<DailyFact> getDailyFact({String? planetId}) async {
    final id = planetId?.toLowerCase() ?? 'earth';
    final fact = _localDailyFacts.firstWhere(
      (f) => f.toLowerCase().contains(id),
      orElse: () => _localDailyFacts.isNotEmpty ? _localDailyFacts.first : '',
    );
    return DailyFactModel(planetId: id, fact: fact);
  }

  Future<bool> _hasToken() async {
    try {
      final token = await _tokenStorage.read();
      return token != null && token.isNotEmpty;
    } catch (_) {
      return false;
    }
  }
}