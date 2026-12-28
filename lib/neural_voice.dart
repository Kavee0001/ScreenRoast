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

  static String _pickVoiceName(String lang, String style) {
    if (lang == 'si') {
      return style == 'bro' ? 'si-LK-SameeraNeural' : 'si-LK-ThiliniNeural';
    } else if (lang == 'hi') {
      return style == 'bro' ? 'hi-IN-MadhurNeural' : 'hi-IN-SwaraNeural';
    } else if (lang == 'es') {
      return style == 'bro' ? 'es-ES-AlvaroNeural' : 'es-ES-ElviraNeural';
    } else if (lang == 'pt') {
      return style == 'bro' ? 'pt-BR-AntonioNeural' : 'pt-BR-FranciscaNeural';
    } else if (lang == 'fr') {
      return style == 'bro' ? 'fr-FR-HenriNeural' : 'fr-FR-DeniseNeural';
    } else if (lang == 'ar') {
      return style == 'bro' ? 'ar-SA-HamedNeural' : 'ar-SA-ZariyahNeural';
    }
    if (style == 'kid') return 'en-US-AnaNeural';
    if (style == 'bro') return 'en-US-ChristopherNeural';
    return 'en-US-AriaNeural';
  }

  static Future<void> speak(String text, String lang, String style) async {
    await stop();
    String cleanText = text
        .replaceAll(RegExp(r'[^\w\s\u0D80-\u0DFF\u0900-\u097F\u0600-\u06FF.,!?-]'), '')
        .trim();
    if (cleanText.isEmpty) return;

    try {
      String voiceName = _pickVoiceName(lang, style);
      String pitch = (style == 'kid' && lang != 'en') ? '+22Hz' : '+0Hz';

      final res = await http.post(
        Uri.parse('https://travisvn.com'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'input': cleanText,
          'voice': voiceName,
          'pitch': pitch,
        }),
      ).timeout(const Duration(seconds: 6));

      if (res.statusCode == 200 && res.bodyBytes.length > 500) {
        final dir = await getTemporaryDirectory();
        final file = File('${dir.path}/roast_voice_${DateTime.now().millisecondsSinceEpoch}.mp3');
        await file.writeAsBytes(res.bodyBytes);
        await _player.play(DeviceFileSource(file.path));
        return;
      }

      if (lang == 'en') {
        String seVoice = style == 'kid' ? 'Ivy' : (style == 'bro' ? 'Brian' : 'Amy');
        final seRes = await http.get(
          Uri.parse('https://streamelements.com{Uri.encodeComponent(cleanText)}'),
        ).timeout(const Duration(seconds: 5));
        if (seRes.statusCode == 200 && seRes.bodyBytes.length > 500) {
          final dir = await getTemporaryDirectory();
          final file = File('${dir.path}/roast_se_${DateTime.now().millisecondsSinceEpoch}.mp3');
          await file.writeAsBytes(seRes.bodyBytes);
          await _player.play(DeviceFileSource(file.path));
          return;
        }
      }
    } catch (_) {}

    try {
      Map<String, String> ttsLangs = {
        'en': 'en-US', 'si': 'si-LK', 'es': 'es-ES',
        'pt': 'pt-BR', 'hi': 'hi-IN', 'fr': 'fr-FR', 'ar': 'ar-SA',
      };
      await _fallbackTts.setLanguage(ttsLangs[lang] ?? 'en-US');
      await _fallbackTts.setPitch(style == 'kid' ? 1.30 : (style == 'bro' ? 0.88 : 1.08));
      await _fallbackTts.setSpeechRate(0.48);
      await _fallbackTts.speak(cleanText);
    } catch (_) {}
  }
}
