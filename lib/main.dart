import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:app_usage/app_usage.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'roast_data.dart';
import 'roast_card.dart';
import 'neural_voice.dart';
import 'daily_tasks.dart';
import 'gamification_card.dart';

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
    return MainNavigationScreen(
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
                TextButton(
                  onPressed: () => showDialog(
                    context: context,
                    builder: (_) => AlertDialog(
                      backgroundColor: const Color(0xFF16161F),
                      title: const Text('Privacy Policy'),
                      content: const Text(
                        'ScreenRoast processes your screen time locally on your device. We never upload your personal app usage data to any external server.',
                        style: TextStyle(fontSize: 13, color: Colors.white70),
                      ),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK', style: TextStyle(color: Colors.deepOrangeAccent))),
                      ],
                    ),
                  ),
                  child: const Text('Privacy Policy', style: TextStyle(color: Colors.white38, fontSize: 12)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  final String username;
  final String initialLang;
  final VoidCallback onLogout;
  const MainNavigationScreen({super.key, required this.username, required this.initialLang, required this.onLogout});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _tabIndex = 0;
  late String lang;
  bool voiceEnabled = true;
  String voiceStyle = 'kid';
  BannerAd? _bannerAd;
  AppOpenAd? _appOpenAd;
  bool _isAdLoaded = false;
  final FlutterTts _tts = FlutterTts();

  @override
  void initState() {
    super.initState();
    lang = widget.initialLang;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initAds();
      _setupTts();
    });
  }

  Future<void> _setupTts() async {
    try {
      await _tts.setEngine('com.google.android.tts');
      await _tts.awaitSpeakCompletion(true);
    } catch (_) {}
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

      AppOpenAd.load(
        adUnitId: 'ca-app-pub-1646581407966796/6385662408',
        request: const AdRequest(),
        adLoadCallback: AppOpenAdLoadCallback(
          onAdLoaded: (ad) {
            _appOpenAd = ad;
            _appOpenAd?.show();
          },
          onAdFailedToLoad: (_) {},
        ),
      );
    } catch (_) {}
  }

  Future<void> _speakText(String target, String app, double hours, String level, int seed) async {
    if (!voiceEnabled) return;
    try {
      await _tts.stop();
      final data = localizedRoastData[lang]!;
      final levels = data['levels'] as List;
      String activeLevel = levels.contains(level) ? level : levels[1];
      final roastsMap = data['roasts'] as Map;
      List roasts = (roastsMap[activeLevel] ?? roastsMap.values.first) as List;
      String hrsStr = hours.toStringAsFixed(1);
      String roastLine = roasts[seed % roasts.length]
          .toString()
          .replaceAll('{app}', app)
          .replaceAll('{hrs}', hrsStr)
          .replaceAll('{h}', hrsStr);

      await NeuralVoiceService.speak('$target... $roastLine', lang, voiceStyle);
    } catch (_) {}
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    _appOpenAd?.dispose();
    _tts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = localizedRoastData[lang]!;
    const softBlue = Color(0xFF38BDF8);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D0D12),
        elevation: 0,
        toolbarHeight: 68,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hey, ${widget.username} 🔥',
              style: const TextStyle(fontSize: 25, fontWeight: FontWeight.w900, letterSpacing: 0.3),
              overflow: TextOverflow.ellipsis,
            ),
            Text(data['subtitle'], style: const TextStyle(color: Colors.grey, fontSize: 11.5)),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(voiceEnabled ? Icons.volume_up_rounded : Icons.volume_off_rounded, color: voiceEnabled ? Colors.deepOrangeAccent : Colors.grey),
            onPressed: () {
              setState(() => voiceEnabled = !voiceEnabled);
              if (!voiceEnabled) _tts.stop();
            },
          ),
          PopupMenuButton<String>(
            initialValue: voiceStyle,
            color: const Color(0xFF1C1C26),
            icon: Text(
              voiceStyle == 'kid' ? '👧' : (voiceStyle == 'bro' ? '🎙️' : '😏'),
              style: const TextStyle(fontSize: 18),
            ),
            onSelected: (val) => setState(() => voiceStyle = val),
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'kid', child: Text('👧 Cute Kid AI')),
              PopupMenuItem(value: 'girl', child: Text('😏 Sarcastic AI')),
              PopupMenuItem(value: 'bro', child: Text('🎙️ Podcast Bro AI')),
            ],
          ),
          DropdownButton<String>(
            value: lang,
            underline: const SizedBox(),
            dropdownColor: const Color(0xFF1C1C26),
            items: appLanguages.entries
                .map((e) => DropdownMenuItem(value: e.key, child: Text(e.value, style: const TextStyle(fontSize: 13))))
                .toList(),
            onChanged: (v) async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.setString('lang', v!);
              setState(() => lang = v);
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Colors.grey, size: 20),
            onPressed: widget.onLogout,
          ),
        ],
      ),
      body: IndexedStack(
        index: _tabIndex,
        children: [
          MyRoastPage(username: widget.username, lang: lang, onSpeak: _speakText),
          FriendRoastPage(lang: lang, onSpeak: _speakText),
          SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                GamificationSection(
                  liveHours: 4.5,
                  onSecretRoast: () {
                    _speakText(widget.username, 'Phone', 4.5, 'Savage', DateTime.now().second);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('🔥 +250 XP & Secret Ultra-Savage Roast Unlocked!'), backgroundColor: Colors.green),
                    );
                  },
                ),
                const SizedBox(height: 16),
                DailyTasksWidget(
                  lang: lang,
                  currentHours: 4.5,
                  onChallengeFailRoast: () {
                    _speakText(widget.username, 'Phone', 4.5, 'Savage', DateTime.now().second);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('💀 You left the app! Touch Grass Challenge FAILED!'),
                        backgroundColor: Colors.redAccent,
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_isAdLoaded && _bannerAd != null)
            SizedBox(height: _bannerAd!.size.height.toDouble(), child: AdWidget(ad: _bannerAd!)),
          BottomNavigationBar(
            currentIndex: _tabIndex,
            onTap: (idx) => setState(() => _tabIndex = idx),
            backgroundColor: const Color(0xFF16161F),
            selectedItemColor: _tabIndex == 0 ? Colors.deepOrangeAccent : (_tabIndex == 1 ? softBlue : const Color(0xFF6EE7B7)),
            unselectedItemColor: Colors.grey,
            items: const [
              BottomNavigationBarItem(icon: Icon(Icons.local_fire_department_rounded), label: 'Roast Myself'),
              BottomNavigationBarItem(icon: Icon(Icons.people_alt_rounded), label: 'Roast a Friend'),
              BottomNavigationBarItem(icon: Icon(Icons.emoji_events_rounded), label: 'Missions'),
            ],
          ),
        ],
      ),
    );
  }
}

class MyRoastPage extends StatefulWidget {
  final String username;
  final String lang;
  final Function(String, String, double, String, int) onSpeak;
  const MyRoastPage({super.key, required this.username, required this.lang, required this.onSpeak});

  @override
  State<MyRoastPage> createState() => _MyRoastPageState();
}

class _MyRoastPageState extends State<MyRoastPage> {
  double hours = 6.5;
  String app = 'TikTok';
  String level = 'Savage';
  int seed = 0;
  bool isRealDataSynced = false;
  final List<String> apps = ['TikTok', 'Instagram', 'YouTube', 'Games', 'X'];

  @override
  void initState() {
    super.initState();
    _syncRealScreenTime();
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
          if (topApp == null || info.usage.inSeconds > topApp.usage.inSeconds) topApp = info;
        }
        double totalHours = (totalSeconds / 3600).clamp(0.5, 18.0);
        String topName = topApp?.appName ?? 'Phone';
        if (topName.toLowerCase().contains('googlequick')) topName = 'Google';
        if (topName.toLowerCase().contains('whatsapp')) topName = 'WhatsApp';
        if (topName.toLowerCase().contains('facebook') || topName.toLowerCase().contains('katana')) topName = 'Facebook';
        if (topName.length > 14) topName = topName.substring(0, 14);
        if (mounted) {
          setState(() {
            hours = double.parse(totalHours.toStringAsFixed(1));
            if (!apps.contains(topName)) apps.insert(0, topName);
            app = topName;
            isRealDataSynced = true;
          });
        }
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    final data = localizedRoastData[widget.lang]!;
    final levels = data['levels'] as List;
    if (!levels.contains(level)) level = levels[1];

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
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
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: const Color(0xFF16161F), borderRadius: BorderRadius.circular(16)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${data['hoursLabel']} ${hours.toStringAsFixed(1)} ${data['hrs']}',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.deepOrangeAccent)),
                Slider(value: hours, min: 0.5, max: 18, divisions: 35, activeColor: Colors.deepOrangeAccent, onChanged: (v) => setState(() => hours = v)),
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
                        decoration: BoxDecoration(color: level == l ? Colors.redAccent : const Color(0xFF222230), borderRadius: BorderRadius.circular(10)),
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
              widget.onSpeak(widget.username, app, hours, level, seed);
            },
            icon: const Icon(Icons.record_voice_over_rounded, color: Colors.white),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.deepOrangeAccent, padding: const EdgeInsets.symmetric(vertical: 15)),
            label: Text(data['btnText'], style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.white)),
          ),
          const SizedBox(height: 20),
          RoastResultCard(lang: widget.lang, hours: hours, app: app, level: level, seed: seed, targetName: widget.username, isFriendMode: false),
        ],
      ),
    );
  }
}

class FriendRoastPage extends StatefulWidget {
  final String lang;
  final Function(String, String, double, String, int) onSpeak;
  const FriendRoastPage({super.key, required this.lang, required this.onSpeak});

  @override
  State<FriendRoastPage> createState() => _FriendRoastPageState();
}

class _FriendRoastPageState extends State<FriendRoastPage> {
  final TextEditingController _friendController = TextEditingController();
  double hours = 8.5;
  String app = 'TikTok';
  String level = 'Savage';
  int seed = 0;
  final List<String> apps = ['TikTok', 'Instagram', 'YouTube', 'Games', 'X'];

  String get _friendName => _friendController.text.trim().isEmpty ? 'Bro' : _friendController.text.trim();

  @override
  void dispose() {
    _friendController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = localizedRoastData[widget.lang]!;
    final levels = data['levels'] as List;
    if (!levels.contains(level)) level = levels[1];
    const softBlue = Color(0xFF38BDF8);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: softBlue.withOpacity(0.12),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: softBlue.withOpacity(0.4)),
            ),
            child: const Row(
              children: [
                Icon(Icons.sports_mma_rounded, color: softBlue),
                SizedBox(width: 10),
                Expanded(
                  child: Text("Friend Roast Battle 🎯 — Enter your friend's name & send them a roast card!",
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Colors.white70)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _friendController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              labelText: "Friend's Name (e.g. Kasun)",
              prefixIcon: const Icon(Icons.person_search_rounded, color: softBlue),
              filled: true,
              fillColor: const Color(0xFF16161F),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: const Color(0xFF16161F), borderRadius: BorderRadius.circular(16)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${data['hoursLabel']} ${hours.toStringAsFixed(1)} ${data['hrs']}',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: softBlue)),
                Slider(value: hours, min: 0.5, max: 18, divisions: 35, activeColor: softBlue, onChanged: (v) => setState(() => hours = v)),
                Text(data['appLabel']),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: apps.map((a) => ChoiceChip(
                    label: Text(a, style: TextStyle(color: app == a ? Colors.black : Colors.white, fontWeight: FontWeight.bold)),
                    selected: app == a,
                    selectedColor: softBlue,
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
                        decoration: BoxDecoration(color: level == l ? const Color(0xFF0284C7) : const Color(0xFF222230), borderRadius: BorderRadius.circular(10)),
                        alignment: Alignment.center,
                        child: Text(l, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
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
              widget.onSpeak(_friendName, app, hours, level, seed);
            },
            icon: const Icon(Icons.record_voice_over_rounded, color: Colors.black),
            style: ElevatedButton.styleFrom(backgroundColor: softBlue, padding: const EdgeInsets.symmetric(vertical: 15)),
            label: Text('ROAST ${_friendName.toUpperCase()} 🔥', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.black)),
          ),
          const SizedBox(height: 20),
          RoastResultCard(lang: widget.lang, hours: hours, app: app, level: level, seed: seed, targetName: _friendName, isFriendMode: true),
        ],
      ),
    );
  }
}
