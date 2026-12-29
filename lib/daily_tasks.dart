import 'dart:async';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DailyTasksWidget extends StatefulWidget {
  final String lang;
  final double currentHours;
  final VoidCallback onChallengeFailRoast;

  const DailyTasksWidget({
    super.key,
    required this.lang,
    required this.currentHours,
    required this.onChallengeFailRoast,
  });

  @override
  State<DailyTasksWidget> createState() => _DailyTasksWidgetState();
}

class _DailyTasksWidgetState extends State<DailyTasksWidget> with WidgetsBindingObserver {
  int _streak = 1;
  int _xp = 50;
  bool _task1Done = false;
  bool _task2Done = false;
  bool _task3Done = false;

  bool _timerRunning = false;
  int _secondsLeft = 300;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadProgress();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (_timerRunning && state == AppLifecycleState.paused) {
      _timer?.cancel();
      setState(() {
        _timerRunning = false;
        _secondsLeft = 300;
      });
      widget.onChallengeFailRoast();
    }
  }

  Future<void> _loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final savedDate = prefs.getString('tasks_date') ?? '';

    if (savedDate != today) {
      await prefs.setString('tasks_date', today);
      await prefs.setBool('t1', false);
      await prefs.setBool('t2', false);
      await prefs.setBool('t3', false);
      int prevStreak = prefs.getInt('detox_streak') ?? 0;
      await prefs.setInt('detox_streak', prevStreak + 1);
    }

    if (mounted) {
      setState(() {
        _streak = prefs.getInt('detox_streak') ?? 1;
        _xp = prefs.getInt('user_xp') ?? 50;
        _task1Done = prefs.getBool('t1') ?? (widget.currentHours <= 4.0);
        _task2Done = prefs.getBool('t2') ?? false;
        _task3Done = prefs.getBool('t3') ?? false;
      });
    }
  }

  Future<void> _completeTask(String key, int rewardXp) async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      if (key == 't1') _task1Done = true;
      if (key == 't2') _task2Done = true;
      if (key == 't3') _task3Done = true;
      _xp += rewardXp;
    });
    await prefs.setBool(key, true);
    await prefs.setInt('user_xp', _xp);
  }

  void _toggleTouchGrassTimer() {
    if (_timerRunning) {
      _timer?.cancel();
      setState(() {
        _timerRunning = false;
        _secondsLeft = 300;
      });
      widget.onChallengeFailRoast();
      return;
    }

    setState(() {
      _timerRunning = true;
      _secondsLeft = 300;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_secondsLeft <= 1) {
        t.cancel();
        setState(() {
          _timerRunning = false;
          _secondsLeft = 300;
        });
        _completeTask('t3', 150);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('🎉 Touch Grass Challenge Complete! +150 XP Earned!'),
              backgroundColor: Color(0xFF059669),
            ),
          );
        }
      } else {
        setState(() => _secondsLeft--);
      }
    });
  }

  String _formatTime(int totalSec) {
    int m = totalSec ~/ 60;
    int s = totalSec % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    bool isSi = widget.lang == 'si';
    const Color softMint = Color(0xFF6EE7B7);
    const Color softGold = Color(0xFFFCD34D);
    const Color cardSurface = Color(0xFF151923);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Top Stats Row (Eye-friendly soft cards)
        Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cardSurface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isSi ? 'දින ගණන (STREAK)' : 'CURRENT STREAK',
                      style: const TextStyle(color: Colors.white54, fontSize: 10.5, fontWeight: FontWeight.w700, letterSpacing: 0.6),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '🔥 $_streak ${isSi ? "දිනයි" : "Days"}',
                      style: const TextStyle(color: Color(0xFFFDBA74), fontSize: 22, fontWeight: FontWeight.w900),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cardSurface,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.white10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isSi ? 'ඔබේ ලකුණු (XP)' : 'TOTAL XP',
                      style: const TextStyle(color: Colors.white54, fontSize: 10.5, fontWeight: FontWeight.w700, letterSpacing: 0.6),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '⚡ $_xp XP',
                      style: const TextStyle(color: softGold, fontSize: 22, fontWeight: FontWeight.w900),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Calm Focus Challenge Banner
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: _timerRunning ? const Color(0xFF0F2922) : cardSurface,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: _timerRunning ? softMint.withOpacity(0.5) : Colors.white10,
              width: 1.2,
            ),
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
                      color: softMint.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      isSi ? '🌿 ෆෝන් විවේක අභියෝගය' : '🌿 FOCUS CHALLENGE',
                      style: const TextStyle(color: softMint, fontSize: 11, fontWeight: FontWeight.w800),
                    ),
                  ),
                  const Text('+150 XP', style: TextStyle(color: softGold, fontWeight: FontWeight.w800, fontSize: 12)),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                isSi ? 'විනාඩි 5ක් ෆෝන් එකෙන් ඈත් වෙලා ඉමුද?' : '5-Minute "Touch Grass" Detox',
                style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Text(
                _timerRunning
                    ? (isSi
                        ? 'ඇප් එකෙන් පිටවුණොත් අභියෝගය පරාද වෙලා Roast වෙනවා! (${_formatTime(_secondsLeft)})'
                        : 'Keep this screen open! Leaving fails the challenge and triggers a roast.')
                    : (isSi
                        ? 'Start ඔබලා විනාඩි 5ක් වෙන ඇප් වලට නොයා ඉඳලා ලකුණු 150ක් දිනාගන්න.'
                        : 'Stay off social media for 5 minutes without leaving this screen to earn +150 XP.'),
                style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13, height: 1.4),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _toggleTouchGrassTimer,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _timerRunning ? const Color(0xFF991B1B) : const Color(0xFF059669),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                  child: Text(
                    _timerRunning
                        ? '${isSi ? "නවත්වන්න (පරාදයි)" : "Give Up"} • ${_formatTime(_secondsLeft)}'
                        : (isSi ? 'Start 5-Min Challenge 🌿' : 'Start 5-Min Challenge 🌿'),
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 14.5),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Daily Missions Section
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 10),
          child: Text(
            isSi ? 'අද දවසේ ඉලක්ක (DAILY MISSIONS)' : 'TODAY\'S MISSIONS',
            style: const TextStyle(color: Colors.white60, fontSize: 11.5, fontWeight: FontWeight.w800, letterSpacing: 0.8),
          ),
        ),
        _buildMissionTile(
          title: isSi ? 'අද Screen Time පැය 4ට අඩුවෙන් තියාගන්න' : 'Keep daily screen time under 4.0 hours',
          xp: '+50 XP',
          done: _task1Done,
          onTap: () {
            if (!_task1Done && widget.currentHours <= 4.0) {
              _completeTask('t1', 50);
            } else if (!_task1Done) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(isSi ? 'ඔයාගේ Screen Time එක පැය 4ට වඩා වැඩියි!' : 'Your screen time is over 4.0 hrs!')),
              );
            }
          },
        ),
        const SizedBox(height: 10),
        _buildMissionTile(
          title: isSi ? 'යාළුවෙක්ව Roast කරලා Card එක Share කරන්න' : 'Roast a friend and share their card',
          xp: '+100 XP',
          done: _task2Done,
          onTap: () {
            if (!_task2Done) _completeTask('t2', 100);
          },
        ),
      ],
    );
  }

  Widget _buildMissionTile({
    required String title,
    required String xp,
    required bool done,
    required VoidCallback onTap,
  }) {
    const Color softMint = Color(0xFF6EE7B7);
    const Color softGold = Color(0xFFFCD34D);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        decoration: BoxDecoration(
          color: done ? const Color(0xFF11221E) : const Color(0xFF151923),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: done ? softMint.withOpacity(0.35) : Colors.white10),
        ),
        child: Row(
          children: [
            Icon(
              done ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
              color: done ? softMint : Colors.white38,
              size: 22,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: done ? Colors.white60 : const Color(0xFFE2E8F0),
                  fontSize: 13.5,
                  height: 1.35,
                  decoration: done ? TextDecoration.lineThrough : null,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              decoration: BoxDecoration(
                color: done ? softMint.withOpacity(0.15) : softGold.withOpacity(0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                done ? 'DONE' : xp,
                style: TextStyle(
                  color: done ? softMint : softGold,
                  fontWeight: FontWeight.w800,
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
