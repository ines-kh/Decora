import 'dart:io';

import '../../models/chat_models.dart';
import '../../models/room_analysis.dart';

/// Contrat de l'assistant déco (implémenté par l'appel au backend).
abstract class AiRepository {
  /// Envoie un message (texte + fichier optionnel : image, PDF ou texte).
  Future<ChatReply> sendMessage({required String message, int? sessionId, File? file});

  Future<List<ChatSession>> listSessions();

  Future<List<ChatMessage>> getMessages(int sessionId);

  Future<void> deleteSession(int sessionId);

  /// Voix -> texte (le serveur utilise Whisper).
  Future<String> transcribe(File audio);

  Future<RoomAnalysis> analyzeRoom(File image, {String note = ''});
}
