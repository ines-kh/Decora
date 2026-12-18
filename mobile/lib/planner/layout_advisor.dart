import 'package:dio/dio.dart';

import '../core/errors/app_exception.dart';
import '../core/network/api_client.dart';
import 'layout.dart';
import 'openings.dart';

/// Proposition d'agencement : où poser chaque meuble, avec des conseils.
class LayoutSuggestion {
  final String summary;
  final List<String> tips;
  final Map<String, Placement> placements;
  final Map<String, String> reasons;

  const LayoutSuggestion({
    this.summary = '',
    this.tips = const [],
    this.placements = const {},
    this.reasons = const {},
  });

  factory LayoutSuggestion.fromJson(Map<String, dynamic> json) {
    final placements = <String, Placement>{};
    final reasons = <String, String>{};
    for (final p in (json['placements'] as List? ?? const [])) {
      final m = p as Map<String, dynamic>;
      final id = m['id'] as String?;
      final x = (m['x'] as num?)?.toDouble();
      final z = (m['z'] as num?)?.toDouble();
      if (id == null || x == null || z == null) continue;
      placements[id] = Placement(x, z, (m['rotation'] as num?)?.toDouble() ?? 0);
      final reason = m['reason'] as String?;
      if (reason != null && reason.isNotEmpty) reasons[id] = reason;
    }
    return LayoutSuggestion(
      summary: json['summary'] as String? ?? '',
      tips: [for (final t in (json['tips'] as List? ?? const [])) t.toString()],
      placements: placements,
      reasons: reasons,
    );
  }

  /// Rend la proposition applicable : chaque meuble reste dans la pièce et n'en chevauche aucun autre.
  /// Un meuble qui ne tient pas à l'endroit proposé est posé sur la place libre la plus proche.
  LayoutSuggestion fitted(RoomSpace room, List<PlanItem> items) {
    final placed = <PlanItem>[];
    final fitted = <String, Placement>{};
    for (final item in items) {
      final wanted = placements[item.id];
      if (wanted == null) continue;
      var p = LayoutEngine.clamp(room, item, wanted);
      if (LayoutEngine.collides(item, p, placed)) {
        final moved = LayoutEngine.findFreeSpot(room, item.withPlacement(p), placed);
        if (moved == null) continue;
        p = moved;
      }
      placed.add(item.withPlacement(p));
      fitted[item.id] = p;
    }
    return LayoutSuggestion(summary: summary, tips: tips, placements: fitted, reasons: reasons);
  }
}

/// Source d'idées d'agencement (l'IA du serveur, ou un faux dans les tests).
abstract class LayoutAdvisor {
  Future<LayoutSuggestion> suggest({
    required RoomSpace room,
    required String style,
    required String type,
    required List<PlanItem> items,
    List<RoomOpening> openings = const [],
  });
}

class ApiLayoutAdvisor implements LayoutAdvisor {
  final Dio _dio;
  ApiLayoutAdvisor(ApiClient client) : _dio = client.dio;

  static const _wallNames = {
    WallSide.north: 'nord',
    WallSide.south: 'sud',
    WallSide.west: 'ouest',
    WallSide.east: 'est',
  };

  @override
  Future<LayoutSuggestion> suggest({
    required RoomSpace room,
    required String style,
    required String type,
    required List<PlanItem> items,
    List<RoomOpening> openings = const [],
  }) async {
    try {
      final res = await _dio.post<Map<String, dynamic>>(
        '/api/ai/layout',
        data: {
          'room': {'width': room.width, 'length': room.length, 'style': style, 'type': type},
          'items': [
            for (final i in items)
              {'id': i.id, 'name': i.name, 'category': i.category, 'width': i.width, 'depth': i.depth},
          ],
          'openings': [
            for (final o in openings)
              {'type': o.isDoor ? 'door' : 'window', 'wall': _wallNames[o.wall], 'center': o.center},
          ],
        },
        options: Options(receiveTimeout: const Duration(seconds: 70)),
      );
      return LayoutSuggestion.fromJson(res.data!);
    } catch (e) {
      throw AppException.from(e);
    }
  }
}
