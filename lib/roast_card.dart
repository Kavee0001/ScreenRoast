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
      'si': ['🌱 සුපිරි ජීවිතයක් ගෙවන පොරක්', '📱 ශේප් එකේ ෆෝන් එක ඔබන කෙනෙක්', '🧟 ෆෝන් එකටම ඇබ්බැහි වුණු සොම්බියෙක්', '💀 ෆෝන් ඇබ්බැහියේ උපරිම ලෙවල් එක'],
      'es': ['🌱 LEYENDA TOCANDO PASTO', '📱 SCROLLER CASUAL', '🧟 ZOMBI DE PANTALLA CERTIFICADO', '💀 JEFE FINAL DEL BRAINROT'],
      'pt': ['🌱 LENDA TOCANDO GRAMA', '📱 SCROLLER CASUAL', '🧟 ZUMBI DE TELA CERTIFICADO', '💀 CHEFE FINAL DO BRAINROT'],
      'hi': ['🌱 असली ज़िंदगी जीने वाला लीजेंड', '📱 नॉर्मल स्क्रोलर', '🧟 पक्का स्क्रीन ज़ॉम्बी', '💀 ब्रेनरॉट का फाइनल बॉस'],
      'fr': ['🌱 LÉGENDE QUI TOUCHE L\'HERBE', '📱 SCROLLEUR OCCASIONNEL', '🧟 ZOMBIE D\'ÉCRAN CERTIFIÉ', '💀 BOSS FINAL DU BRAINROT'],
      'ar': ['🌱 أسطورة الحياة الواقعية', '📱 متصفح عادي', '🧟 زومبي الشاشة المعتمد', '💀 الزعيم الأخير لإدمان الشاشة'],
    };

    final titles = localizedRanks[lang] ?? localizedRanks['en']!;
    if (hrs <= 2.5) {
      return {'title': titles[0], 'color': const Color(0xFF34D399), 'mascot': '🦊', 'subMascot': '🌿'};
    } else if (hrs <= 5.5) {
      return {'title': titles[1], 'color': const Color(0xFF38BDF8), 'mascot': '👀', 'subMascot': '📱'};
    } else if (hrs <= 8.5) {
      return {'title': titles[2], 'color': const Color(0xFFFB923C), 'mascot': '🧟', 'subMascot': '⚡'};
    } else {
      return {'title': titles[3], 'color': const Color(0xFFF43F5E), 'mascot': '💀', 'subMascot': '👑'};
    }
  }

  Future<void> _shareCard(String roastText) async {
    if (_sharing) return;
    setState(() => _sharing = true);
    try {
      final Uint8List? image = await _screenshotController.capture(pixelRatio: 3.0);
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
    final Color rankColor = rank['color'] as Color;
    final Color primaryGlow = widget.isFriendMode ? const Color(0xFF0EA5E9) : const Color(0xFFFF5722);
    final Color secondaryGlow = widget.isFriendMode ? const Color(0xFF6366F1) : const Color(0xFFF43F5E);

    String cleanPages = widget.lang == 'si'
        ? 'පොත් පිටු කියවන්න තිබුණා'
        : (data['pagesText'] ?? data['pages'] ?? 'pages read').toString().replaceAll('{n}', '').trim();
    String cleanWalk = widget.lang == 'si'
        ? 'කි.මී. ඇවිදින්න තිබුණා'
        : (data['walkText'] ?? data['walk'] ?? 'km walked').toString().replaceAll('{n}', '').trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Screenshot(
          controller: _screenshotController,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(26),
              gradient: LinearGradient(
                colors: [primaryGlow.withOpacity(0.65), secondaryGlow.withOpacity(0.25), const Color(0xFF1E1E2C)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: primaryGlow.withOpacity(0.22),
                  blurRadius: 24,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            padding: const EdgeInsets.all(1.8),
            child: Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24.5),
                gradient: RadialGradient(
                  center: const Alignment(-0.85, -0.9),
                  radius: 1.4,
                  colors: [
                    primaryGlow.withOpacity(0.22),
                    const Color(0xFF13131D),
                    const Color(0xFF0B0B10),
                  ],
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(colors: [primaryGlow, secondaryGlow]),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${activeLevel.toUpperCase()} 🔥',
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 10.5, letterSpacing: 0.6),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.07),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: Colors.white12),
                        ),
                        child: Text(
                          '📱 ${widget.app}',
                          style: const TextStyle(color: Colors.white70, fontSize: 11.5, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.baseline,
                              textBaseline: TextBaseline.alphabetic,
                              children: [
                                Text(
                                  hrsStr,
                                  style: TextStyle(
                                    fontSize: 44,
                                    fontWeight: FontWeight.w900,
                                    color: Colors.white,
                                    height: 1.0,
                                    shadows: [Shadow(color: primaryGlow.withOpacity(0.6), blurRadius: 18)],
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  data['hrs'].toString().toUpperCase(),
                                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: primaryGlow, letterSpacing: 1.0),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                              decoration: BoxDecoration(
                                color: rankColor.withOpacity(0.14),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: rankColor.withOpacity(0.55)),
                              ),
                              child: Text(
                                rank['title'],
                                style: TextStyle(color: rankColor, fontWeight: FontWeight.w800, fontSize: 10.5, letterSpacing: 0.3),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 10),
                      // Glowing 3D Mascot Avatar Badge
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Container(
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: RadialGradient(
                                colors: [rankColor.withOpacity(0.35), rankColor.withOpacity(0.08)],
                              ),
                              border: Border.all(color: rankColor.withOpacity(0.75), width: 2),
                              boxShadow: [
                                BoxShadow(color: rankColor.withOpacity(0.35), blurRadius: 18, spreadRadius: 1),
                              ],
                            ),
                            alignment: Alignment.center,
                            child: Text(rank['mascot'], style: const TextStyle(fontSize: 36)),
                          ),
                          Positioned(
                            right: -4,
                            top: -4,
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: const Color(0xFF161622),
                                shape: BoxShape.circle,
                                border: Border.all(color: rankColor.withOpacity(0.6)),
                              ),
                              child: Text(rank['subMascot'], style: const TextStyle(fontSize: 14)),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.045),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.white.withOpacity(0.08)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${widget.targetName},',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: primaryGlow),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '“$roastText”',
                          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, height: 1.45, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    data['wastedTitle'].toString().toUpperCase(),
                    style: const TextStyle(color: Colors.white54, fontSize: 10.5, fontWeight: FontWeight.w800, letterSpacing: 0.8),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.4),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Colors.white10),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('📖 $pages', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: Colors.white)),
                              const SizedBox(height: 2),
                              Text(cleanPages, style: const TextStyle(fontSize: 11, color: Colors.white60), maxLines: 2, overflow: TextOverflow.ellipsis),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.4),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Colors.white10),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('🏃 $km', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: Colors.white)),
                              const SizedBox(height: 2),
                              Text(cleanWalk, style: const TextStyle(fontSize: 11, color: Colors.white60), maxLines: 2, overflow: TextOverflow.ellipsis),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        widget.isFriendMode ? '🎯 FRIEND ROAST BATTLE' : '⚡ DAILY SCREEN REPORT',
                        style: const TextStyle(color: Colors.white38, fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.6),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.06),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text('🔥 ScreenRoast', style: TextStyle(color: Colors.white70, fontSize: 10.5, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        ElevatedButton.icon(
          onPressed: _sharing ? null : () => _shareCard(roastText),
          icon: const Icon(Icons.ios_share_rounded, color: Colors.white, size: 20),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1E1E2A),
            side: BorderSide(color: primaryGlow.withOpacity(0.7), width: 1.2),
            padding: const EdgeInsets.symmetric(vertical: 15),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
          label: Text(
            _sharing ? 'Preparing HD Card...' : (widget.isFriendMode ? 'Send Roast Card to ${widget.targetName} 🚀' : data['shareBtn']),
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15),
          ),
        ),
      ],
    );
  }
}
