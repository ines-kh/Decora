import 'package:cross_file/cross_file.dart';

import 'package:dio/dio.dart';
import 'package:http_parser/http_parser.dart';

import '../../core/errors/app_exception.dart';
import '../../core/network/api_client.dart';
import '../../models/chat_models.dart';
import '../../models/room_analysis.dart';
import '../interfaces/ai_repository.dart';

class ApiAiRepository implements AiRepository {
  final Dio _dio;

  ApiAiRepository(ApiClient client) : _dio = client.dio;

  static MediaType _mediaType(String path) {
    final ext = path.split('.').last.toLowerCase();
    switch (ext) {
      case 'png':
        return MediaType('image', 'png');
      case 'webp':
        return MediaType('image', 'webp');
      case 'pdf':
        return MediaType('application', 'pdf');
      case 'txt':
        return MediaType('text', 'plain');
      case 'm4a':
      case 'mp4':
        return MediaType('audio', 'mp4');
      case 'wav':
        return MediaType('audio', 'wav');
      case 'aac':
        return MediaType('audio', 'aac');
      default:
        return MediaType('image', 'jpeg');
    }
  }

  Future<MultipartFile> _file(XFile f) async =>
      MultipartFile.fromBytes(await f.readAsBytes(), filename: f.name, contentType: _mediaType(f.name));

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } catch (e) {
      throw AppException.from(e);
    }
  }

  @override
  Future<ChatReply> sendMessage({required String message, int? sessionId, XFile? file}) => _guard(() async {
        final form = FormData.fromMap({
          'message': message,
          'sessionId': ?sessionId,
          'file': ?(file == null ? null : await _file(file)),
        });
        final res = await _dio.post<Map<String, dynamic>>('/api/ai/chat', data: form);
        return ChatReply(
          sessionId: (res.data!['sessionId'] as num).toInt(),
          reply: res.data!['reply'] as String? ?? '',
        );
      });

  @override
  Future<List<ChatSession>> listSessions() => _guard(() async {
        final res = await _dio.get<List<dynamic>>('/api/chat/sessions');
        return (res.data ?? []).map((e) => ChatSession.fromJson((e as Map).cast<String, dynamic>())).toList();
      });

  @override
  Future<List<ChatMessage>> getMessages(int sessionId) => _guard(() async {
        final res = await _dio.get<Map<String, dynamic>>('/api/chat/sessions/$sessionId');
        return ((res.data?['messages'] as List?) ?? [])
            .map((e) => ChatMessage.fromJson((e as Map).cast<String, dynamic>()))
            .toList();
      });

  @override
  Future<void> deleteSession(int sessionId) => _guard(() => _dio.delete('/api/chat/sessions/$sessionId'));

  @override
  Future<String> transcribe(XFile audio) => _guard(() async {
        final form = FormData.fromMap({'audio': await _file(audio)});
        final res = await _dio.post<Map<String, dynamic>>('/api/ai/transcribe', data: form);
        return res.data?['text'] as String? ?? '';
      });

  @override
  Future<RoomAnalysis> analyzeRoom(XFile image, {String note = ''}) => _guard(() async {
        final form = FormData.fromMap({'image': await _file(image), if (note.isNotEmpty) 'note': note});
        final res = await _dio.post<Map<String, dynamic>>('/api/ai/analyze-room', data: form);
        return RoomAnalysis.fromJson(res.data!);
      });
}
