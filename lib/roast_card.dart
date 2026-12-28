import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'roast_data.dart';

class RoastResultCard extends StatelessWidget {
  final String lang;
  final double hours;
  final String app;
  final String level;
  final int seed;

  RoastResultCard({
    super.key,
    required this.lang,
    required this.hours,
    required this.app,
    required this.level,
    required this.seed,
  });

  final ScreenshotController _controller = ScreenshotController();

  Future<void> _share() async {
    final img = await _controller.capture();
    if (img == null) return;
    final dir = await getTemporaryDirectory();
    final file = await File('${dir.path}/roast.png').create();
    await file.writeAsBytes(img);
    await Share.shareXFiles([XFile(file.path)], text: 'Roasted by ScreenRoast App 🔥');
  }

  @override
  Widget build(BuildContext context) {
    final data = localizedRoastData[lang]!;
    final roasts = data['roasts'][level] as List;
    final wasted = data['wasted'] as List;
    final rng = Random(seed + hours.round() + app.length);

    final roastText = (roasts[rng.nextInt(roasts.length)] as String)
        .replaceAll('{h}', hours.toStringAsFixed(1))
        .replaceAll('{app}', app);

    final wastedText = (wasted[rng.nextInt(wasted.length)] as String)
        .replaceAll('{pages}', (hours * 35).round().toString())
        .replaceAll('{words}', (hours * 15).round().toString())
        .replaceAll('{km}', (hours * 4.5).toStringAsFixed(1));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Screenshot(
          controller: _controller,
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [Color(0xFF2A1215), Color(0xFF14141D)]),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.deepOrangeAccent, width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${hours.toStringAsFixed(1)} ${data['hrs']} • $app',
                    style: const TextStyle(color: Colors.deepOrangeAccent, fontWeight: FontWeight.bold)),
                const SizedBox(height: 12),
                Text(roastText, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 14),
                Text(data['wastedTitle'], style: const TextStyle(color: Colors.amber, fontWeight: FontWeight.bold, fontSize: 13)),
                Text(wastedText, style: const TextStyle(color: Colors.grey, fontSize: 13)),
                const SizedBox(height: 12),
                const Align(
                  alignment: Alignment.centerRight,
                  child: Text('Get roasted on ScreenRoast App 🔥', style: TextStyle(color: Colors.grey, fontSize: 11)),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: _share,
          icon: const Icon(Icons.share, color: Colors.white),
          label: Text(data['shareBtn'], style: const TextStyle(color: Colors.white)),
          style: OutlinedButton.styleFrom(side: const BorderSide(color: Colors.deepOrangeAccent)),
        ),
      ],
    );
  }
}
