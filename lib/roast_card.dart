import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:screenshot/screenshot.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'roast_data.dart';

class RoastResultCard extends StatefulWidget {
  final String lang;
  final double hours;
  final String app;
  final String level;
  final int seed;
  final String targetName;
  final bool isFriendMode;

  const RoastResultCard({
    super.key,
    required this.lang,
    required this.hours,
    required this.app,
    required this.level,
    required this.seed,
    required this.targetName,
    required this.isFriendMode,
  });

  @override
  State<RoastResultCard> createState() => _RoastResultCardState();
}

class _RoastResultCardState extends State<RoastResultCard> {
  final ScreenshotController _screenshotController = ScreenshotController();
  bool _sharing = false;

  Map<String, dynamic> _getRankInfo(double hrs, String lang) {
    final Map<String, List<String>> localizedRanks = {
      'en': ['🌱 TOUCHING GRASS LEGEND', '📱 CASUAL SCROLLER', '🧟 CERTIFIED SCREEN ZOMBIE', '💀 FINAL BOSS OF BRAINROT'],
      'si': ['🌱 සුපිරි ජීවිතයක් ගෙවන කෙනෙක්', '📱 සාමාන්‍ය ෆෝන් පාවිච්චියක්', '🧟 සහතික ලත් ෆෝන් සොම්බියෙක්', '💀 මොළේ කුණු වෙච්ච අවසන් බොස්'],
      'es': ['🌱 LEYENDA TOCANDO PASTO', '📱 SCROLLER CASUAL', '🧟 ZOMBI DE PANTALLA CERTIFICADO', '💀 JEFE FINAL DEL BRAINROT'],
      'pt': ['🌱 LENDA TOCANDO GRAMA', '📱 SCROLLER CASUAL', '🧟 ZUMBI DE TELA CERTIFICADO', '💀 CHEFE FINAL DO BRAINROT'],
      'hi': ['🌱 असली ज़िंदगी जीने वाला लीजेंड', '📱 नॉर्मल स्क्रोलर', '🧟 पक्का स्क्रीन ज़ॉम्बी', '💀 ब्रेनरॉट का फाइनल बॉस'],
      'fr': ['🌱 LÉGENDE QUI TOUCHE L\'HERBE', '📱 SCROLLEUR OCCASIONNEL', '🧟 ZOMBIE D\'ÉCRAN CERTIFIÉ', '💀 BOSS FINAL DU BRAINROT'],
      'ar': ['🌱 أسطورة الحياة الواقعية', '📱 متصفح عادي', '🧟 زومبي الشاشة المعتمد', '💀 الزعيم الأخير لإدمان الشاشة'],
    };

    final titles = localizedRanks[lang] ?? localizedRanks['en']!;
    if (hrs <= 2.5) {
      return {'title': titles[0], 'color': const Color(0xFF4ADE80)};
    } else if (hrs <= 5.5) {
      return {'title': titles[1], 'color': const Color(0xFF38BDF8)};
    } else if (hrs <= 8.5) {
      return {'title': titles[2], 'color': const Color(0xFFFB923C)};
    } else {
      return {'title': titles[3], 'color': const Color(0xFFA78BFA)};
    }
  }

  Future<void> _shareCard(String roastText) async {
    if (_sharing) return;
    setState(() => _sharing = true);
    try {
      final Uint8List? image = await _screenshotController.capture(pixelRatio: 2.5);
      if (image != null) {
        final dir = await getTemporaryDirectory();
        final file = File('${dir.path}/screenroast_${DateTime.now().millisecondsSinceEpoch}.png');
        await file.writeAsBytes(image);
        await SharePlus.instance.share(
          ShareParams(
            files: [XFile(file.path)],
            text: '${widget.targetName}, $roastText 🔥 #ScreenRoast',
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Share error: $e')));
      }
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = localizedRoastData[widget.lang]!;
    final levels = data['levels'] as List;
    String activeLevel = levels.contains(widget.level) ? widget.level : levels[1];

    final roastsMap = data['roasts'] as Map;
    List roasts = (roastsMap[activeLevel] ?? roastsMap.values.first) as List;
    String hrsStr = widget.hours.toStringAsFixed(1);
    String roastText = roasts[widget.seed % roasts.length]
        .toString()
        .replaceAll('{app}', widget.app)
        .replaceAll('{hrs}', hrsStr)
        .replaceAll('{h}', hrsStr);

    int pages = (widget.hours * 32).round();
    double km = double.parse((widget.hours * 4.5).toStringAsFixed(1));
    final rank = _getRankInfo(widget.hours, widget.lang);
    final accentColor = widget.isFriendMode ? const Color(0xFF38BDF8) : Colors.deepOrangeAccent;

    String pagesLabel = (data['pagesText'] ?? data['pages'] ?? 'pages read').toString().replaceAll('{n}', '$pages');
    String walkLabel = (data['walkText'] ?? data['walk'] ?? 'km walked').toString().replaceAll('{n}', '$km');
    String displayPages = pagesLabel.contains('$pages') ? '📖 $pagesLabel' : '📖 $pages $pagesLabel';
    String displayWalk = walkLabel.contains('$km') ? '🏃 $walkLabel' : '🏃 $km $walkLabel';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Screenshot(
          controller: _screenshotController,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1A1A24), Color(0xFF12121A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: accentColor.withOpacity(0.45), width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.redAccent.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${activeLevel.toUpperCase()} 🔥',
                        style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 11),
                      ),
                    ),
                    Text(
                      '$hrsStr ${data['hrs']} • ${widget.app}',
                      style: const TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: (rank['color'] as Color).withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: (rank['color'] as Color).withOpacity(0.5)),
                  ),
                  child: Text(
                    rank['title'],
                    style: TextStyle(color: rank['color'], fontWeight: FontWeight.bold, fontSize: 11),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  '${widget.targetName},',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: accentColor),
                ),
                const SizedBox(height: 4),
                Text(
                  '"$roastText"',
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, height: 1.4, color: Colors.white),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.35),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(data['wastedTitle'], style: const TextStyle(color: Colors.orangeAccent, fontSize: 12, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 6),
                      Text(displayPages, style: const TextStyle(color: Colors.white70, fontSize: 13)),
                      Text(displayWalk, style: const TextStyle(color: Colors.white70, fontSize: 13)),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      widget.isFriendMode ? '🎯 Friend Roast Battle' : '📱 Official Roast',
                      style: const TextStyle(color: Colors.white38, fontSize: 11),
                    ),
                    const Text('ScreenRoast App 🔥', style: TextStyle(color: Colors.white38, fontSize: 11)),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          onPressed: _sharing ? null : () => _shareCard(roastText),
          icon: Icon(Icons.share_rounded, color: accentColor),
          style: OutlinedButton.styleFrom(
            side: BorderSide(color: accentColor),
            padding: const EdgeInsets.symmetric(vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          ),
          label: Text(
            _sharing ? 'Preparing Image...' : (widget.isFriendMode ? 'Send Roast to ${widget.targetName} 🚀' : data['shareBtn']),
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
          ),
        ),
      ],
    );
  }
}
