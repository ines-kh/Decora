import 'catalog_item.dart';

/// Résultat de l'analyse d'une photo de pièce par l'assistant.
class RoomAnalysis {
  final int id;
  final String imageUrl;
  final String roomType;
  final String style;
  final String mood;
  final List<String> colors; // codes #RRGGBB
  final List<String> strengths;
  final List<String> improvements;
  final List<String> tips;
  final double estimatedBudget;
  final List<CatalogItem> suggestions;

  const RoomAnalysis({
    required this.id,
    required this.imageUrl,
    required this.roomType,
    required this.style,
    required this.mood,
    required this.colors,
    required this.strengths,
    required this.improvements,
    required this.tips,
    required this.estimatedBudget,
    required this.suggestions,
  });

  static List<String> _strings(dynamic v) => (v is List) ? v.map((e) => e.toString()).toList() : <String>[];

  factory RoomAnalysis.fromJson(Map<String, dynamic> j) {
    final r = (j['result'] as Map?)?.cast<String, dynamic>() ?? {};
    return RoomAnalysis(
      id: (j['id'] as num?)?.toInt() ?? 0,
      imageUrl: j['imageUrl'] as String? ?? '',
      roomType: r['type_piece'] as String? ?? '',
      style: r['style'] as String? ?? '',
      mood: r['ambiance'] as String? ?? '',
      colors: _strings(r['couleurs']),
      strengths: _strings(r['points_forts']),
      improvements: _strings(r['a_ameliorer']),
      tips: _strings(r['conseils']),
      estimatedBudget: double.tryParse('${r['budget_estime_dt']}') ?? 0,
      suggestions: ((j['suggestions'] as List?) ?? [])
          .map((e) => CatalogItem.fromJson((e as Map).cast<String, dynamic>()))
          .toList(),
    );
  }
}
