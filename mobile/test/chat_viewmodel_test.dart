import 'package:cross_file/cross_file.dart';

import 'package:decora/models/chat_models.dart';
import 'package:decora/models/room_analysis.dart';
import 'package:decora/repositories/interfaces/ai_repository.dart';
import 'package:decora/viewmodels/chat_viewmodel.dart';
import 'package:flutter_test/flutter_test.dart';

/// Faux repository : permet de tester le ViewModel sans réseau.
class FakeAiRepository implements AiRepository {
  bool fail = false;
  final List<String> received = [];

  @override
  Future<ChatReply> sendMessage({required String message, int? sessionId, XFile? file}) async {
    received.add(message);
    if (fail) throw Exception('boom');
    return ChatReply(sessionId: sessionId ?? 7, reply: 'Réponse à : $message');
  }

  @override
  Future<List<ChatSession>> listSessions() async => [
        ChatSession(id: 7, title: 'Test', messages: 2, updatedAt: DateTime(2026, 12, 18)),
      ];

  @override
  Future<List<ChatMessage>> getMessages(int sessionId) async => [
        ChatMessage(fromUser: true, content: 'Salut', createdAt: DateTime(2026)),
        ChatMessage(fromUser: false, content: 'Bonjour !', createdAt: DateTime(2026)),
      ];

  @override
  Future<void> deleteSession(int sessionId) async {}

  @override
  Future<String> transcribe(XFile audio) async => 'texte transcrit';

  @override
  Future<RoomAnalysis> analyzeRoom(XFile image, {String note = ''}) => throw UnimplementedError();
}

void main() {
  late FakeAiRepository repo;
  late ChatViewModel vm;

  setUp(() {
    repo = FakeAiRepository();
    vm = ChatViewModel(repo);
  });

  test('envoie un message et ajoute la réponse de l\'assistant', () async {
    await vm.send('Quelle couleur ?');
    expect(vm.messages.length, 2);
    expect(vm.messages[0].fromUser, isTrue);
    expect(vm.messages[1].content, 'Réponse à : Quelle couleur ?');
    expect(vm.sessionId, 7);
    expect(vm.isSending, isFalse);
  });

  test('ignore un message vide', () async {
    await vm.send('   ');
    expect(vm.messages, isEmpty);
    expect(repo.received, isEmpty);
  });

  test('affiche un message d\'erreur lisible quand le serveur échoue', () async {
    repo.fail = true;
    await vm.send('Bonjour');
    expect(vm.messages.last.isError, isTrue);
    expect(vm.messages.last.content, isNotEmpty);
    expect(vm.isSending, isFalse);
  });

  test('la deuxième question reste dans la même conversation', () async {
    await vm.send('Question 1');
    await vm.send('Question 2');
    expect(vm.messages.length, 4);
    expect(vm.sessionId, 7);
  });

  test('nouvelle conversation vide l\'écran', () async {
    await vm.send('Question 1');
    vm.newChat();
    expect(vm.messages, isEmpty);
    expect(vm.sessionId, isNull);
  });

  test('ouvre une conversation de l\'historique', () async {
    await vm.loadSessions();
    expect(vm.sessions.length, 1);
    final ok = await vm.openSession(7);
    expect(ok, isTrue);
    expect(vm.messages.map((m) => m.content), ['Salut', 'Bonjour !']);
  });

  test('supprime la conversation ouverte', () async {
    await vm.loadSessions();
    await vm.openSession(7);
    await vm.deleteSession(7);
    expect(vm.sessions, isEmpty);
    expect(vm.messages, isEmpty);
  });
}
