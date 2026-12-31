import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';

class GamificationSection extends StatefulWidget {
  final double liveHours;
  final VoidCallback onSecretRoast;
  const GamificationSection({super.key, required this.liveHours, required this.onSecretRoast});

  @override
  State<GamificationSection> createState() => _GamificationSectionState();
}

class _GamificationSectionState extends State<GamificationSection> {
  static const String _rewardedAdId = 'ca-app-pub-1646581407966796/3973396688';
  RewardedAd? _rewardedAd;
  int streakDays = 1;
  int totalXp = 50;
  bool didRoast = false;
  bool didFriend = false;
  bool didBonus = false;

  @override
  void initState() {
    super.initState();
    _loadStats();
    _loadRewarded();
  }

  Future<void> _loadStats() async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final last = prefs.getString('last_date') ?? '';
    int streak = prefs.getInt('streak_days') ?? 1;
    int xp = prefs.getInt('total_xp') ?? 50;
    if (last != today) {
      if (last.isNotEmpty) {
        final yest = DateTime.now().subtract(const Duration(days: 1)).toIso8601String().substring(0, 10);
        streak = (last == yest) ? streak + 1 : 1;
      }
      xp += 25;
      await prefs.setString('last_date', today);
      await prefs.setInt('streak_days', streak);
      await prefs.setInt('total_xp', xp);
    }
    if (mounted) {
      setState(() {
        streakDays = streak;
        totalXp = xp;
        didRoast = prefs.getBool('roast_$today') ?? false;
        didFriend = prefs.getBool('friend_$today') ?? false;
        didBonus = prefs.getBool('bonus_$today') ?? false;
      });
    }
  }

  void _loadRewarded() {
    RewardedAd.load(
      adUnitId: _rewardedAdId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) => _rewardedAd = ad,
        onAdFailedToLoad: (_) => _rewardedAd = null,
      ),
    );
  }

  Future<void> _claimXp(int pts, String key) async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now().toIso8601String().substring(0, 10);
    if (prefs.getBool('${key}_$today') == true && key != 'bonus') return;
    await prefs.setBool('${key}_$today', true);
    final nextXp = totalXp + pts;
    await prefs.setInt('total_xp', nextXp);
    if (mounted) {
      setState(() {
        totalXp = nextXp;
        if (key == 'roast') didRoast = true;
        if (key == 'friend') didFriend = true;
        if (key == 'bonus') didBonus = true;
      });
    }
  }

  void _watchRewarded() {
    if (_rewardedAd != null) {
      _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
        onAdDismissedFullScreenContent: (ad) {
          ad.dispose();
          _loadRewarded();
        },
      );
      _rewardedAd!.show(onUserEarnedReward: (_, __) async {
        await _claimXp(250, 'bonus');
        widget.onSecretRoast();
      });
      _rewardedAd = null;
    } else {
      _claimXp(100, 'bonus');
      _loadRewarded();
      widget.onSecretRoast();
    }
  }

  String _rank() {
    if (totalXp >= 1500) return 'Digital Monk 🧘‍♂️';
    if (totalXp >= 900) return 'Focus Warrior ⚔️';
    if (totalXp >= 450) return 'Grass Toucher 🌱';
    if (totalXp >= 150) return 'Scroll Addict 📱';
    return 'Phone Zombie 🧟';
  }

  @override
  void dispose() {
    _rewardedAd?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF1E1B2E), Color(0xFF16161F)]),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.amberAccent.withOpacity(0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('🏆 ${_rank()}', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Colors.amberAccent)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: Colors.deepOrangeAccent, borderRadius: BorderRadius.circular(12)),
                child: Text('🔥 $streakDays Day Streak', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          LinearProgressIndicator(value: (totalXp % 450) / 450.0, minHeight: 7, backgroundColor: Colors.white12, color: Colors.amberAccent),
          const SizedBox(height: 6),
          Text('$totalXp XP • Tap quests below to claim daily XP!', style: const TextStyle(fontSize: 11.5, color: Colors.white60)),
          const Divider(height: 20, color: Colors.white12),
          _questTile('1. Daily Check-in & Roast (+50 XP)', didRoast, () => _claimXp(50, 'roast')),
          _questTile('2. Friend Battle Challenge (+75 XP)', didFriend, () => _claimXp(75, 'friend')),
          _questTile('3. Screen Time Under 4.0h (+100 XP)', widget.liveHours <= 4.0, () {}),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _watchRewarded,
              icon: const Icon(Icons.play_circle_fill_rounded, color: Colors.black),
              style: ElevatedButton.styleFrom(backgroundColor: Colors.amberAccent, padding: const EdgeInsets.symmetric(vertical: 12)),
              label: Text(
                didBonus ? 'Watch Ad for +250 XP Boost 🔥' : 'Unlock +250 XP & Secret Roast (Watch Ad) 🎁',
                style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 12.5),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _questTile(String label, bool done, VoidCallback onTap) {
    return InkWell(
      onTap: done ? null : onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Row(
          children: [
            Icon(done ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded, size: 18, color: done ? const Color(0xFF6EE7B7) : Colors.amberAccent),
            const SizedBox(width: 8),
            Expanded(child: Text(label, style: TextStyle(fontSize: 12.5, color: done ? Colors.white54 : Colors.white))),
          ],
        ),
      ),
    );
  }
}
