import 'package:cross_file/cross_file.dart';

import '../models/room_analysis.dart';
import '../repositories/interfaces/ai_repository.dart';
import 'base_viewmodel.dart';

/// Analyse d'une photo de pièce : style détecté, conseils et meubles suggérés.
class RoomAnalysisViewModel extends BaseViewModel {
  final AiRepository _repo;

  RoomAnalysisViewModel(this._repo);

  XFile? photo;
  RoomAnalysis? result;

  bool get canAnalyze => photo != null && !isLoading;

  void setPhoto(XFile file) {
    photo = file;
    result = null;
    clearError();
    safeNotify();
  }

  Future<bool> analyze({String note = ''}) async {
    final file = photo;
    if (file == null) return false;
    result = null;
    final ok = await runBusy(() async => result = await _repo.analyzeRoom(file, note: note.trim()));
    return ok;
  }

  void reset() {
    photo = null;
    result = null;
    clearError();
    safeNotify();
  }
}
