import 'package:cross_file/cross_file.dart';

import 'package:decora/models/chat_models.dart';
import 'package:decora/models/room_analysis.dart';
import 'package:decora/repositories/interfaces/ai_repository.dart';
import 'package:decora/viewmodels/room_analysis_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

const _json = {
  'id': 3,
  'imageUrl': '',
  'result': {
    'type_piece': 'Chambre',
    'style': 'Moderne',
    'ambiance': 'Calme',
    'couleurs': ['#FFFFFF', '#8A9A5B'],
    'points_forts': ['Bonne lumière'],
    'a_ameliorer': ['Trop vide'],
    'conseils': ['Ajouter un tapis'],
    'budget_estime_dt': 1200,
  },
  'suggestions': [
    {
      'id': 1,
      'name': 'Canapé Velvet',
      'price': '899.00',
      'width_cm': 200,
      'depth_cm': 90,
      'height_cm': 80,
      'category_id': 1,
      'reason': 'Style assorti',
    },
  ],
};

class _Repo implements AiRepository {
  bool fail = false;

  @override
  Future<RoomAnalysis> analyzeRoom(XFile image, {String note = ''}) async {
    if (fail) throw Exception('réseau');
    return RoomAnalysis.fromJson(_json);
  }

  @override
  Future<ChatReply> sendMessage({required String message, int? sessionId, XFile? file}) => throw UnimplementedError();
  @override
  Future<List<ChatSession>> listSessions() => throw UnimplementedError();
  @override
  Future<List<ChatMessage>> getMessages(int sessionId) => throw UnimplementedError();
  @override
  Future<void> deleteSession(int sessionId) => throw UnimplementedError();
  @override
  Future<String> transcribe(XFile audio) => throw UnimplementedError();
}

void main() {
  test('lit la réponse du serveur', () {
    final a = RoomAnalysis.fromJson(_json);
    expect(a.style, 'Moderne');
    expect(a.colors, ['#FFFFFF', '#8A9A5B']);
    expect(a.estimatedBudget, 1200);
    expect(a.suggestions.single.name, 'Canapé Velvet');
    expect(a.suggestions.single.price, 899.0);
    expect(a.suggestions.single.reason, 'Style assorti');
  });

  test('ne lance pas l\'analyse sans photo', () async {
    final vm = RoomAnalysisViewModel(_Repo());
    expect(vm.canAnalyze, isFalse);
    expect(await vm.analyze(), isFalse);
  });

  test('analyse la photo choisie', () async {
    final vm = RoomAnalysisViewModel(_Repo())..setPhoto(XFile('photo.jpg'));
    expect(vm.canAnalyze, isTrue);
    expect(await vm.analyze(note: 'petite pièce'), isTrue);
    expect(vm.result?.roomType, 'Chambre');
  });

  test('garde un message d\'erreur si l\'analyse échoue', () async {
    final vm = RoomAnalysisViewModel(_Repo()..fail = true)..setPhoto(XFile('photo.jpg'));
    expect(await vm.analyze(), isFalse);
    expect(vm.errorMessage, isNotNull);
    expect(vm.result, isNull);
  });
}
