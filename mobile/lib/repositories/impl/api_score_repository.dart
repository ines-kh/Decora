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
  Future<void> submit({required int level, required int score, required int stars, required int durationS}) =>
      _guard(() => _dio.post('/api/scores', data: {'level': level, 'score': score, 'stars': stars, 'durationS': durationS}));

  @override
  Future<GameProgress> myProgress() => _guard(() async {
        final res = await _dio.get<Map<String, dynamic>>('/api/scores/me');
        return GameProgress.fromJson(res.data ?? {});
      });

  @override
  Future<List<LeaderboardEntry>> leaderboard({int? level}) => _guard(() async {
        final res = await _dio.get<List<dynamic>>('/api/scores/leaderboard', queryParameters: {'level': ?level});
        return (res.data ?? []).map((e) => LeaderboardEntry.fromJson((e as Map).cast<String, dynamic>())).toList();
      });
}
