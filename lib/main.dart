import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'roast_data.dart';
import 'roast_card.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  ErrorWidget.builder = (FlutterErrorDetails details) {
    return Material(
      color: Colors.black,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Text(details.exceptionAsString(), style: const TextStyle(color: Colors.redAccent)),
        ),
      ),
    );
  };
  runApp(const ScreenRoastApp());
}

class ScreenRoastApp extends StatelessWidget {
  const ScreenRoastApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ScreenRoast',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(scaffoldBackgroundColor: const Color(0xFF0D0D12)),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String lang = 'en';
  double hours = 6.5;
  String app = 'TikTok';
  String level = 'Savage';
  int seed = 0;
  BannerAd? _bannerAd;
  bool _isAdLoaded = false;

  final List<String> apps = ['TikTok', 'Instagram', 'YouTube', 'Games', 'X'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _initAds());
  }

  Future<void> _initAds() async {
    try {
      await MobileAds.instance.initialize();
      _bannerAd = BannerAd(
        adUnitId: 'ca-app-pub-1646581407966796/6463619223',
        size: AdSize.banner,
        request: const AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (_) {
            if (mounted) setState(() => _isAdLoaded = true);
          },
          onAdFailedToLoad: (ad, error) => ad.dispose(),
        ),
      )..load();
    } catch (_) {}
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = localizedRoastData[lang]!;
    final levels = data['levels'] as List;
    if (!levels.contains(level)) level = levels[1];

    return Scaffold(
      bottomNavigationBar: _isAdLoaded && _bannerAd != null
          ? SizedBox(height: _bannerAd!.size.height.toDouble(), child: AdWidget(ad: _bannerAd!))
          : null,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('ScreenRoast 🔥', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  DropdownButton<String>(
                    value: lang,
                    dropdownColor: const Color(0xFF1C1C26),
                    items: appLanguages.entries
                        .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
                        .toList(),
                    onChanged: (v) => setState(() {
                      lang = v!;
                      level = (localizedRoastData[lang]!['levels'] as List)[1];
                    }),
                  ),
                ],
              ),
              Text(data['subtitle'], style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: const Color(0xFF16161F), borderRadius: BorderRadius.circular(16)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${data['hoursLabel']} ${hours.toStringAsFixed(1)} ${data['hrs']}',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.deepOrangeAccent)),
                    Slider(
                      value: hours,
                      min: 1,
                      max: 18,
                      divisions: 34,
                      activeColor: Colors.deepOrangeAccent,
                      onChanged: (v) => setState(() => hours = v),
                    ),
                    Text(data['appLabel']),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: apps.map((a) => ChoiceChip(
                        label: Text(a),
                        selected: app == a,
                        selectedColor: Colors.deepOrangeAccent,
                        onSelected: (_) => setState(() => app = a),
                      )).toList(),
                    ),
                    const SizedBox(height: 14),
                    Text(data['levelLabel']),
                    const SizedBox(height: 8),
                    Row(
                      children: levels.map((l) => Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => level = l),
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: level == l ? Colors.redAccent : const Color(0xFF222230),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            alignment: Alignment.center,
                            child: Text(l, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                          ),
                        ),
                      )).toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => setState(() => seed++),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepOrangeAccent,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                child: Text(data['btnText'], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
              const SizedBox(height: 20),
              RoastResultCard(lang: lang, hours: hours, app: app, level: level, seed: seed),
            ],
          ),
        ),
      ),
    );
  }
}
