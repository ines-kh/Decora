import 'package:dio/dio.dart';

import '../../core/errors/app_exception.dart';
import '../../core/network/api_client.dart';
import '../../models/score_models.dart';
import '../interfaces/score_repository.dart';

class ApiScoreRepository implements ScoreRepository {
  final Dio _dio;

  ApiScoreRepository(ApiClient client) : _dio = client.dio;

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  Future<void> submit({required int level, required int score, required int durationS}) =>
      _guard(() => _dio.post('/api/scores', data: {'level': level, 'score': score, 'durationS': durationS}));

  @override
  Future<Map<int, int>> myBest() => _guard(() async {
        final res = await _dio.get<List<dynamic>>('/api/scores/me');
        return {
          for (final row in res.data ?? [])
            (row['level'] as num).toInt(): (row['best_score'] as num).toInt(),
        };
      });

  @override
  Future<List<LeaderboardEntry>> leaderboard({int? level}) => _guard(() async {
        final res = await _dio.get<List<dynamic>>('/api/scores/leaderboard', queryParameters: {'level': ?level});
        return (res.data ?? []).map((e) => LeaderboardEntry.fromJson((e as Map).cast<String, dynamic>())).toList();
      });
}
