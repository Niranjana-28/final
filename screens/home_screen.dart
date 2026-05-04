import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/demo_state.dart';
import '../widgets/coin_display.dart';
import 'timer_screen.dart';
import 'shop_screen.dart';
import 'garden_screen.dart';
import 'coach_screen.dart';
import 'planner_screen.dart';
import 'focus_room_screen.dart';
import 'insights_screen.dart';
import 'streak_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<DemoState>();
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFFF0FAF4),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2D6A4F),
        elevation: 0,
        title: const Row(children: [
          Text('🌿', style: TextStyle(fontSize: 22)),
          SizedBox(width: 8),
          Text('Focus Grove',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 20)),
        ]),
        actions: const [CoinDisplay()],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFD8F3DC), Color(0xFFF0FAF4)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: size.width * 0.05,
              vertical: size.height * 0.025,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _StreakBanner(streak: state.streak, atRisk: state.streakAtRisk),
                SizedBox(height: size.height * 0.02),
                _BigCard(
                  emoji: '⏱️',
                  title: 'Start Timer',
                  subtitle: 'Focus & earn coins',
                  gradient: const LinearGradient(
                    colors: [Color(0xFF2D6A4F), Color(0xFF52B788)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const TimerScreen())),
                ),
                SizedBox(height: size.height * 0.015),
                _BigCard(
                  emoji: '🤖',
                  title: 'AI Focus Coach',
                  subtitle: 'Get personalised help',
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6C63FF), Color(0xFF9C88FF)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const CoachScreen())),
                ),
                SizedBox(height: size.height * 0.015),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: size.width * 0.03,
                  mainAxisSpacing: size.width * 0.03,
                  childAspectRatio: 1.5,
                  children: [
                    _GridCard(emoji: '📋', title: 'Planner',    color: const Color(0xFF52B788), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PlannerScreen()))),
                    _GridCard(emoji: '👥', title: 'Focus Room', color: const Color(0xFF4ECDC4), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FocusRoomScreen()))),
                    _GridCard(emoji: '📊', title: 'Insights',   color: const Color(0xFFFF6B6B), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const InsightsScreen()))),
                    _GridCard(emoji: '🔥', title: 'Streaks',    color: const Color(0xFFFFD166), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const StreakScreen()))),
                  ],
                ),
                SizedBox(height: size.height * 0.015),
                Row(children: [
                  Expanded(child: _GridCard(emoji: '🌻', title: 'My Garden', color: const Color(0xFF95D5B2), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GardenScreen())))),
                  SizedBox(width: size.width * 0.03),
                  Expanded(child: _GridCard(emoji: '🛒', title: 'Shop',      color: const Color(0xFFFFD166), onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ShopScreen())))),
                ]),
                SizedBox(height: size.height * 0.025),
                _QuickStats(state: state),
                SizedBox(height: size.height * 0.02),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StreakBanner extends StatelessWidget {
  final int streak;
  final bool atRisk;
  const _StreakBanner({required this.streak, required this.atRisk});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: atRisk ? const Color(0xFFFFEDD5) : const Color(0xFFD8F3DC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: atRisk ? const Color(0xFFFF9F43) : const Color(0xFF52B788),
          width: 1.5,
        ),
      ),
      child: Row(children: [
        Text(atRisk ? '⚠️' : '🔥', style: const TextStyle(fontSize: 26)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
              atRisk ? 'Streak at risk!' : '$streak day streak! Keep it up!',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 14,
                color: atRisk ? const Color(0xFFCC6600) : const Color(0xFF1B4332),
              ),
            ),
            Text(
              atRisk ? 'Focus today to save your streak 🌱' : 'Your garden is thriving!',
              style: TextStyle(
                fontSize: 12,
                color: atRisk
                    ? const Color(0xFFCC6600).withOpacity(0.8)
                    : const Color(0xFF2D6A4F).withOpacity(0.7),
              ),
            ),
          ]),
        ),
      ]),
    );
  }
}

class _QuickStats extends StatelessWidget {
  final DemoState state;
  const _QuickStats({required this.state});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 3))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('This Week', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: Color(0xFF1B4332))),
        const SizedBox(height: 12),
        Row(children: [
          _StatChip(label: 'Sessions', value: '${state.totalSessions}',      emoji: '⏱️'),
          _StatChip(label: 'Mins',     value: '${state.totalFocusMinutes}',   emoji: '🧠'),
          _StatChip(label: 'Plants',   value: '${state.ownedPlants.length}',  emoji: '🌱'),
          _StatChip(label: 'Coins',    value: '${state.coins}',               emoji: '🪙'),
        ]),
      ]),
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label, value, emoji;
  const _StatChip({required this.label, required this.value, required this.emoji});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(children: [
        Text(emoji, style: const TextStyle(fontSize: 20)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: Color(0xFF1B4332))),
        Text(label, style: TextStyle(fontSize: 10, color: Colors.grey.shade500)),
      ]),
    );
  }
}

class _BigCard extends StatelessWidget {
  final String emoji, title, subtitle;
  final LinearGradient gradient;
  final VoidCallback onTap;
  const _BigCard({required this.emoji, required this.title, required this.subtitle, required this.gradient, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          gradient: gradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.12), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        padding: const EdgeInsets.all(20),
        child: Row(children: [
          Text(emoji, style: const TextStyle(fontSize: 40)),
          const SizedBox(width: 16),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w800)),
            const SizedBox(height: 3),
            Text(subtitle, style: TextStyle(color: Colors.white.withOpacity(0.8), fontSize: 13)),
          ]),
          const Spacer(),
          Icon(Icons.arrow_forward_ios, color: Colors.white.withOpacity(0.7), size: 16),
        ]),
      ),
    );
  }
}

class _GridCard extends StatelessWidget {
  final String emoji, title;
  final Color color;
  final VoidCallback onTap;
  const _GridCard({required this.emoji, required this.title, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [BoxShadow(color: color.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 3))],
        ),
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 14),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(emoji, style: const TextStyle(fontSize: 28)),
            const SizedBox(height: 8),
            Text(title, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w800)),
          ],
        ),
      ),
    );
  }
}