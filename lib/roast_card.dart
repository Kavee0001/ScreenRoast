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

  Map<String, dynamic> _getRankInfo(double hrs) {
    if (hrs <= 2.5) {
      return {'title': '🌱 TOUCHING GRASS LEGEND', 'color': Colors.greenAccent};
    } else if (hrs <= 5.5) {
      return {'title': '📱 CASUAL SCROLLER', 'color': Colors.lightBlueAccent};
    } else if (hrs <= 8.5) {
      return {'title': '🧟 CERTIFIED SCREEN ZOMBIE', 'color': Colors.orangeAccent};
    } else {
      return {'title': '💀 FINAL BOSS OF BRAINROT', 'color': Colors.purpleAccent};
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Share error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = localizedRoastData[widget.lang]!;
    final levels = data['levels'] as List;
    int lvlIdx = levels.indexOf(widget.level);
    if (lvlIdx == -1) lvlIdx = 1;

    List roasts = data['roasts'][lvlIdx];
    String roastText = roasts[widget.seed % roasts.length]
        .toString()
        .replaceAll('{app}', widget.app)
        .replaceAll('{hrs}', widget.hours.toStringAsFixed(1));

    int pages = (widget.hours * 32).round();
    double km = double.parse((widget.hours * 4.5).toStringAsFixed(1));
    final rank = _getRankInfo(widget.hours);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Screenshot(
          controller: _screenshotController,
          child: Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1F1218), Color(0xFF12121A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.deepOrangeAccent.withOpacity(0.5), width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.redAccent.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '${widget.level.toUpperCase()} 🔥',
                        style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 11),
                      ),
                    ),
                    Text(
                      '${widget.hours.toStringAsFixed(1)} ${data['hrs']} • ${widget.app}',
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
                    border: Border.all(color: (rank['color'] as Color).withOpacity(0.6)),
                  ),
                  child: Text(
                    rank['title'],
                    style: TextStyle(color: rank['color'], fontWeight: FontWeight.bold, fontSize: 11, letterSpacing: 0.5),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  '${widget.targetName},',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.deepOrangeAccent),
                ),
                const SizedBox(height: 4),
                Text(
                  '"$roastText"',
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, height: 1.4, color: Colors.white),
                ),
                const SizedBox(height: 18),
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
                      Text('📖 $pages ${data['pages']}', style: const TextStyle(color: Colors.white70, fontSize: 13)),
                      Text('🏃 $km ${data['walk']}', style: const TextStyle(color: Colors.white70, fontSize: 13)),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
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
          icon: const Icon(Icons.share_rounded, color: Colors.deepOrangeAccent),
          style: OutlinedButton.styleFrom(
            side: const BorderSide(color: Colors.deepOrangeAccent),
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
