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
    // English Neural Voices (TikTok Viral Voices!)
    if (style == 'kid') return 'en-US-AnaNeural'; // Cute Kid Voice
    if (style == 'bro') return 'en-US-ChristopherNeural'; // Deep Podcast Bro
    return 'en-US-AriaNeural'; // Sarcastic Girl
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

      // Free Edge Neural TTS Stream Endpoint
      final url = Uri.parse('https://streamelements.com{Uri.encodeComponent(cleanText)}');
      final edgeUrl = Uri.parse('https://travisvn.com');

      final res = await http.post(
        edgeUrl,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'text': cleanText,
          'voice': voiceName,
          'pitch': pitch,
          'rate': '+2%',
        }),
      ).timeout(const Duration(seconds: 6));

      if (res.statusCode == 200 && res.bodyBytes.length > 500) {
        final dir = await getTemporaryDirectory();
        final file = File('${dir.path}/roast_voice_${DateTime.now().millisecondsSinceEpoch}.mp3');
        await file.writeAsBytes(res.bodyBytes);
        await _player.play(DeviceFileSource(file.path));
        return;
      }

      // Secondary Free Neural Fallback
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

    // Offline Device TTS Fallback
    try {
      Map<String, String> ttsLangs = {
        'en': 'en-US', 'si': 'si-LK', 'es': 'es-ES',
        'pt': 'pt-BR', 'hi': 'hi-IN', 'fr': 'fr-FR', 'ar': 'ar-SA',
      };
      await _fallbackTts.setLanguage(ttsLangs[lang] ?? 'en-US');
      await _fallbackTts.setPitch(style == 'kid' ? 1.32 : (style == 'bro' ? 0.88 : 1.08));
      await _fallbackTts.setSpeechRate(0.48);
      await _fallbackTts.speak(cleanText);
    } catch (_) {}
  }
}
