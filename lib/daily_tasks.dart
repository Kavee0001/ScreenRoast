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
  int _secondsLeft = 300; // 5-minute Touch Grass Challenge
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
    // If user leaves the app while Touch Grass Challenge is active -> Fail & Roast!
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
              backgroundColor: Colors.green,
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

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF14141E),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.amberAccent.withOpacity(0.25)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.35), blurRadius: 14, offset: const Offset(0, 6)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Streak & XP Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.deepOrange.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.deepOrangeAccent),
                    ),
                    child: Text(
                      '🔥 $_streak ${isSi ? "දින Streak" : "Day Streak"}',
                      style: const TextStyle(color: Colors.orangeAccent, fontWeight: FontWeight.w900, fontSize: 12),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: Colors.amber.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.amberAccent.withOpacity(0.6)),
                    ),
                    child: Text(
                      '⚡ $_xp XP',
                      style: const TextStyle(color: Colors.amberAccent, fontWeight: FontWeight.w900, fontSize: 12),
                    ),
                  ),
                ],
              ),
              Text(
                isSi ? 'දෛනික අභියෝග' : 'DAILY MISSIONS',
                style: const TextStyle(color: Colors.white54, fontSize: 10.5, fontWeight: FontWeight.w800, letterSpacing: 0.6),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Mission 1
          _buildMissionTile(
            title: isSi ? 'අද Screen Time පැය 4ට අඩුවෙන් තියාගන්න' : 'Keep Screen Time under 4.0 hrs today',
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
          const SizedBox(height: 8),

          // Mission 2
          _buildMissionTile(
            title: isSi ? 'යාළුවෙක්ව Roast කරලා Card එක Share කරන්න' : 'Roast a friend & share their card',
            xp: '+100 XP',
            done: _task2Done,
            onTap: () {
              if (!_task2Done) _completeTask('t2', 100);
            },
          ),
          const SizedBox(height: 14),

          // Live Touch Grass Focus Challenge Box
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: _timerRunning
                    ? [const Color(0xFF065F46), const Color(0xFF047857)]
                    : [const Color(0xFF1E293B), const Color(0xFF0F172A)],
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _timerRunning ? Colors.emeraldAccent : Colors.white12),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isSi ? '🌿 විනාඩි 5ක ෆෝන් විවේක අභියෝගය' : '🌿 5-Min "Touch Grass" Challenge',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _timerRunning
                            ? (isSi ? 'ඇප් එකෙන් පිටවුණොත් අභියෝගය පරාදයි! (${_formatTime(_secondsLeft)})' : 'Stay on this screen! Leaving fails the challenge (${_formatTime(_secondsLeft)})')
                            : (isSi ? 'විනාඩි 5ක් වෙන ඇප් වලට නොයා ඉඳලා +150 XP දිනන්න' : 'Stay off social media for 5 mins to win +150 XP'),
                        style: const TextStyle(color: Colors.white70, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: _toggleTouchGrassTimer,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _timerRunning ? Colors.redAccent : const Color(0xFF10B981),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(
                    _timerRunning ? _formatTime(_secondsLeft) : (isSi ? 'Start' : 'Start'),
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMissionTile({
    required String title,
    required String xp,
    required bool done,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: done ? Colors.green.withOpacity(0.12) : Colors.white.withOpacity(0.04),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: done ? Colors.greenAccent.withOpacity(0.5) : Colors.white10),
        ),
        child: Row(
          children: [
            Icon(
              done ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
              color: done ? Colors.greenAccent : Colors.white38,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: done ? Colors.white60 : Colors.white,
                  fontSize: 12.5,
                  decoration: done ? TextDecoration.lineThrough : null,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: done ? Colors.green.withOpacity(0.25) : Colors.amber.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                done ? 'DONE' : xp,
                style: TextStyle(
                  color: done ? Colors.greenAccent : Colors.amberAccent,
                  fontWeight: FontWeight.w800,
                  fontSize: 10.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
