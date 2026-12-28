import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:app_usage/app_usage.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'roast_data.dart';
import 'roast_card.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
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
      home: const AuthGate(),
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  String? _username;
  String _selectedLang = 'en';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _checkUser();
  }

  Future<void> _checkUser() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _username = prefs.getString('username');
      _selectedLang = prefs.getString('lang') ?? 'en';
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator(color: Colors.deepOrangeAccent)));
    if (_username == null || _username!.isEmpty) {
      return LoginScreen(
        initialLang: _selectedLang,
        onLogin: (name, chosenLang) => setState(() {
          _username = name;
          _selectedLang = chosenLang;
        }),
      );
    }
    return HomeScreen(
      username: _username!,
      initialLang: _selectedLang,
      onLogout: () async {
        final prefs = await SharedPreferences.getInstance();
        await prefs.remove('username');
        setState(() => _username = null);
      },
    );
  }
}

class LoginScreen extends StatefulWidget {
  final String initialLang;
  final Function(String, String) onLogin;
  const LoginScreen({super.key, required this.initialLang, required this.onLogin});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  late String _lang;

  @override
  void initState() {
    super.initState();
    _lang = widget.initialLang;
  }

  Future<void> _submit(String name) async {
    final cleanName = name.trim().isEmpty ? 'Bestie' : name.trim();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('username', cleanName);
    await prefs.setString('lang', _lang);
    widget.onLogin(cleanName, _lang);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Icon(Icons.local_fire_department_rounded, size: 75, color: Colors.deepOrangeAccent),
                const SizedBox(height: 10),
                const Text('ScreenRoast', textAlign: TextAlign.center, style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                const Text('Choose your language & enter the Roast Zone 🔥', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey, fontSize: 13)),
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                  decoration: BoxDecoration(color: const Color(0xFF16161F), borderRadius: BorderRadius.circular(14)),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _lang,
                      isExpanded: true,
                      dropdownColor: const Color(0xFF1C1C26),
                      icon: const Icon(Icons.language_rounded, color: Colors.deepOrangeAccent),
                      items: appLanguages.entries
                          .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value, style: const TextStyle(fontWeight: FontWeight.bold))))
                          .toList(),
                      onChanged: (v) => setState(() => _lang = v!),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: 'Your Name / Nickname',
                    prefixIcon: const Icon(Icons.person_outline, color: Colors.deepOrangeAccent),
                    filled: true,
                    fillColor: const Color(0xFF16161F),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: InputDecoration(
                    labelText: 'Email (Optional)',
                    prefixIcon: const Icon(Icons.email_outlined, color: Colors.grey),
                    filled: true,
                    fillColor: const Color(0xFF16161F),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () => _submit(_nameController.text),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepOrangeAccent,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text('Enter the Roast Zone 🔥', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: () => _submit('Legend'),
                  child: const Text('Skip & Continue as Guest', style: TextStyle(color: Colors.grey)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
class HomeScreen extends StatefulWidget {
  final String username;
  final String initialLang;
  final VoidCallback onLogout;
  const HomeScreen({super.key, required this.username, required this.initialLang, required this.onLogout});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late String lang;
  double hours = 6.5;
  String app = 'TikTok';
  String level = 'Savage';
  int seed = 0;
  bool voiceEnabled = true;
  bool isRealDataSynced = false;
  bool isFriendMode = false;
  final TextEditingController _friendController = TextEditingController();
  BannerAd? _bannerAd;
  bool _isAdLoaded = false;
  final FlutterTts _tts = FlutterTts();

  final List<String> apps = ['TikTok', 'Instagram', 'YouTube', 'Games', 'X'];

  @override
  void initState() {
    super.initState();
    lang = widget.initialLang;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initAds();
      _syncRealScreenTime();
    });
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

  Future<void> _syncRealScreenTime() async {
    try {
      DateTime endDate = DateTime.now();
      DateTime startDate = DateTime(endDate.year, endDate.month, endDate.day);
      List<AppUsageInfo> infos = await AppUsage().getAppUsage(startDate, endDate);
      if (infos.isNotEmpty) {
        double totalSeconds = 0;
        AppUsageInfo? topApp;
        for (var info in infos) {
          if (info.packageName.contains('launcher') || info.packageName.contains('systemui')) continue;
          totalSeconds += info.usage.inSeconds;
          if (topApp == null || info.usage.inSeconds > topApp.usage.inSeconds) {
            topApp = info;
          }
        }
        double totalHours = (totalSeconds / 3600).clamp(0.5, 18.0);
        String topName = topApp?.appName ?? 'Phone';
        if (topName.length > 14) topName = topName.substring(0, 14);

        if (mounted) {
          setState(() {
            hours = double.parse(totalHours.toStringAsFixed(1));
            if (!apps.contains(topName)) {
              apps.insert(0, topName);
            }
            app = topName;
            isRealDataSynced = true;
          });
        }
      }
    } catch (_) {}
  }

  String get _activeTargetName {
    if (isFriendMode) {
      return _friendController.text.trim().isEmpty ? 'Bro' : _friendController.text.trim();
    }
    return widget.username;
  }

  Future<void> _speakRoast() async {
    if (!voiceEnabled) return;
    try {
      await _tts.stop();
      Map<String, String> ttsLangs = {
        'en': 'en-US',
        'si': 'si-LK',
        'es': 'es-ES',
        'pt': 'pt-BR',
        'hi': 'hi-IN',
        'fr': 'fr-FR',
        'ar': 'ar-SA',
      };
      await _tts.setLanguage(ttsLangs[lang] ?? 'en-US');
      await _tts.setPitch(0.95);
      await _tts.setSpeechRate(0.52);

      final data = localizedRoastData[lang]!;
      final levels = data['levels'] as List;
      int lvlIdx = levels.indexOf(level);
      if (lvlIdx == -1) lvlIdx = 1;
      List roasts = data['roasts'][lvlIdx];
      String roastLine = roasts[seed % roasts.length].toString().replaceAll('{app}', app).replaceAll('{hrs}', hours.toStringAsFixed(1));

      await _tts.speak('$_activeTargetName! $roastLine');
    } catch (_) {}
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    _friendController.dispose();
    _tts.stop();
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
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Yo, ${widget.username} 🔥', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis),
                        Text(data['subtitle'], style: const TextStyle(color: Colors.grey, fontSize: 12)),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(voiceEnabled ? Icons.volume_up_rounded : Icons.volume_off_rounded, color: voiceEnabled ? Colors.deepOrangeAccent : Colors.grey),
                    onPressed: () {
                      setState(() => voiceEnabled = !voiceEnabled);
                      if (!voiceEnabled) _tts.stop();
                    },
                  ),
                  DropdownButton<String>(
                    value: lang,
                    dropdownColor: const Color(0xFF1C1C26),
                    items: appLanguages.entries
                        .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value)))
                        .toList(),
                    onChanged: (v) async {
                      final prefs = await SharedPreferences.getInstance();
                      await prefs.setString('lang', v!);
                      setState(() {
                        lang = v;
                        level = (localizedRoastData[lang]!['levels'] as List)[1];
                      });
                    },
                  ),
                  IconButton(
                    icon: const Icon(Icons.logout_rounded, color: Colors.grey, size: 20),
                    onPressed: widget.onLogout,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => isFriendMode = false),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: !isFriendMode ? Colors.deepOrangeAccent : const Color(0xFF16161F),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.center,
                        child: const Text('🔥 Roast Myself', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => isFriendMode = true),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: isFriendMode ? Colors.purpleAccent : const Color(0xFF16161F),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        alignment: Alignment.center,
                        child: const Text('🎯 Roast a Friend', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (isFriendMode)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: TextField(
                    controller: _friendController,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(
                      labelText: "Friend's Name (e.g. Kasun)",
                      prefixIcon: const Icon(Icons.person_search_rounded, color: Colors.purpleAccent),
                      filled: true,
                      fillColor: const Color(0xFF16161F),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                  ),
                )
              else
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: InkWell(
                    onTap: _syncRealScreenTime,
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                      decoration: BoxDecoration(
                        color: isRealDataSynced ? Colors.green.withOpacity(0.15) : Colors.deepOrangeAccent.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: isRealDataSynced ? Colors.green : Colors.deepOrangeAccent),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(isRealDataSynced ? Icons.check_circle : Icons.phonelink_lock, size: 18, color: isRealDataSynced ? Colors.green : Colors.deepOrangeAccent),
                          const SizedBox(width: 8),
                          Text(
                            isRealDataSynced ? 'Real Phone Screen Time Synced! (Tap to refresh)' : 'Tap to Grant Phone Screen Time Access 📱',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: isRealDataSynced ? Colors.green : Colors.deepOrangeAccent),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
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
                      min: 0.5,
                      max: 18,
                      divisions: 35,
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
              ElevatedButton.icon(
                onPressed: () {
                  setState(() => seed++);
                  _speakRoast();
                },
                icon: const Icon(Icons.record_voice_over_rounded, color: Colors.white),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isFriendMode ? Colors.purpleAccent : Colors.deepOrangeAccent,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
                label: Text(
                  isFriendMode ? 'ROAST ${_activeTargetName.toUpperCase()} 🔥' : data['btnText'],
                  style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
              const SizedBox(height: 20),
              RoastResultCard(
                lang: lang,
                hours: hours,
                app: app,
                level: level,
                seed: seed,
                targetName: _activeTargetName,
                isFriendMode: isFriendMode,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
