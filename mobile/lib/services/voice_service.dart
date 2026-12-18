import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// Dictée vocale (voix -> texte) et lecture à voix haute (texte -> voix).
class VoiceService {
  final SpeechToText _stt = SpeechToText();
  final FlutterTts _tts = FlutterTts();
  bool _sttReady = false;
  bool _ttsReady = false;

  bool get isListening => _stt.isListening;

  /// Démarre l'écoute. Retourne false si le micro est refusé ou indisponible.
  Future<bool> startListening({
    required void Function(String text, bool isFinal) onText,
    required void Function() onEnd,
  }) async {
    if (!_sttReady) {
      _sttReady = await _stt.initialize(
        onStatus: (status) {
          if (status == 'done' || status == 'notListening') onEnd();
        },
        onError: (_) => onEnd(),
      );
    }
    if (!_sttReady) return false;

    await _tts.stop();
    await _stt.listen(
      onResult: (r) => onText(r.recognizedWords, r.finalResult),
      listenOptions: SpeechListenOptions(
        partialResults: true,
        cancelOnError: true,
        localeId: 'fr_FR',
        pauseFor: const Duration(seconds: 3),
        listenFor: const Duration(seconds: 45),
      ),
    );
    return true;
  }

  Future<void> stopListening() => _stt.stop();

  /// Lit un texte à voix haute en retirant la mise en forme Markdown.
  Future<void> speak(String text, {required void Function() onDone}) async {
    if (!_ttsReady) {
      await _tts.setLanguage('fr-FR');
      await _tts.setSpeechRate(0.5);
      _tts.setCompletionHandler(onDone);
      _tts.setCancelHandler(onDone);
      _tts.setErrorHandler((_) => onDone());
      _ttsReady = true;
    } else {
      _tts.setCompletionHandler(onDone);
      _tts.setCancelHandler(onDone);
    }
    await _tts.stop();
    await _tts.speak(plainText(text));
  }

  Future<void> stopSpeaking() => _tts.stop();

  Future<void> dispose() async {
    await _stt.cancel();
    await _tts.stop();
  }

  /// Enlève les symboles Markdown pour que la voix ne les lise pas.
  static String plainText(String markdown) {
    return markdown
        .replaceAll(RegExp(r'[*_`#>]+'), '')
        .replaceAllMapped(RegExp(r'\[([^\]]+)\]\([^)]+\)'), (m) => m[1]!)
        .replaceAll(RegExp(r'^\s*[-•]\s+', multiLine: true), '')
        .replaceAll(RegExp(r'\n{2,}'), '. ')
        .trim();
  }
}
