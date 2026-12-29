import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';
import 'package:flutter_tts/flutter_tts.dart';

class NeuralVoiceService {
  static final AudioPlayer _player = AudioPlayer();
  static final FlutterTts _fallbackTts = FlutterTts();

  static Future<void> stop() async {
    try {
      await _player.stop();
      await _fallbackTts.stop();
    } catch (_) {}
  }

  static Future<void> speak(String text, String lang, String style) async {
    await stop();
    String cleanText = text
        .replaceAll(RegExp(r'[^\w\s\u0D80-\u0DFF\u0900-\u097F\u0600-\u06FF.,!?-]'), '')
        .trim();
    if (cleanText.isEmpty) return;

    // 1. TikTok Viral AI Voice (Cute Girl / Kid / Bro)
    if (lang == 'en') {
      try {
        String tiktokVoice = style == 'kid'
            ? 'en_us_002'
            : (style == 'bro' ? 'en_us_006' : 'en_us_001');

        final tiktokUri = Uri.https('tiktok-tts.weilnet.workers.dev', '/api/generation');
        final res = await http.post(
          tiktokUri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'text': cleanText,
            'voice': tiktokVoice,
          }),
        ).timeout(const Duration(seconds: 6));

        if (res.statusCode == 200) {
          final data = jsonDecode(res.body);
          if (data['data'] != null) {
            final bytes = base64Decode(data['data']);
            final dir = await getTemporaryDirectory();
            final file = File('${dir.path}/tiktok_${DateTime.now().millisecondsSinceEpoch}.mp3');
            await file.writeAsBytes(bytes);
            await _player.setPlaybackRate(1.0);
            await _player.play(DeviceFileSource(file.path));
            return;
          }
        }
      } catch (_) {}

      // 2. Backup Cute Kid / Neural Stream (Ivy = Kid, Amy = Girl, Brian = Bro)
      try {
        String seVoice = style == 'kid' ? 'Ivy' : (style == 'bro' ? 'Brian' : 'Amy');
        final seUri = Uri.https('https://streamelements.com', '/kappa/v2/speech', {
          'voice': seVoice,
          'text': cleanText,
        });
        final seRes = await http.get(seUri).timeout(const Duration(seconds: 5));

        if (seRes.statusCode == 200 && seRes.bodyBytes.length > 500) {
          final dir = await getTemporaryDirectory();
          final file = File('${dir.path}/neural_${DateTime.now().millisecondsSinceEpoch}.mp3');
          await file.writeAsBytes(seRes.bodyBytes);
          await _player.setPlaybackRate(1.0);
          await _player.play(DeviceFileSource(file.path));
          return;
        }
      } catch (_) {}
    }

    // 3. Google Natural Cloud Voice for Sinhala & All Other Languages
    try {
      Map<String, String> gLangs = {
        'en': 'en', 'si': 'si', 'es': 'es',
        'pt': 'pt', 'hi': 'hi', 'fr': 'fr', 'ar': 'ar',
      };
      final gUri = Uri.https('https://google.com', '/translate_tts', {
        'ie': 'UTF-8',
        'q': cleanText,
        'tl': gLangs[lang] ?? 'en',
        'client': 'tw-ob',
      });
      final gRes = await http.get(gUri, headers: {
        'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36',
      }).timeout(const Duration(seconds: 5));

      if (gRes.statusCode == 200 && gRes.bodyBytes.length > 500) {
        final dir = await getTemporaryDirectory();
        final file = File('${dir.path}/gvoice_${DateTime.now().millisecondsSinceEpoch}.mp3');
        await file.writeAsBytes(gRes.bodyBytes);
        await _player.setPlaybackRate(style == 'kid' ? 1.12 : 1.0);
        await _player.play(DeviceFileSource(file.path));
        return;
      }
    } catch (_) {}

    // 4. Offline Device Fallback
    try {
      Map<String, String> ttsLangs = {
        'en': 'en-US', 'si': 'si-LK', 'es': 'es-ES',
        'pt': 'pt-BR', 'hi': 'hi-IN', 'fr': 'fr-FR', 'ar': 'ar-SA',
      };
      await _fallbackTts.setLanguage(ttsLangs[lang] ?? 'en-US');
      await _fallbackTts.setPitch(style == 'kid' ? 1.25 : (style == 'bro' ? 0.90 : 1.05));
      await _fallbackTts.setSpeechRate(0.48);
      await _fallbackTts.speak(cleanText);
    } catch (_) {}
  }
}
