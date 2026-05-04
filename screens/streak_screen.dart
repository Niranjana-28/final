import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/demo_state.dart';
import '../widgets/coin_display.dart';

class StreakScreen extends StatelessWidget {
  const StreakScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<DemoState>();
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFF1A0A00),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1A0A00),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Row(children: [
          Text('🔥', style: TextStyle(fontSize: 22)),
          SizedBox(width: 8),
          Text('Streaks & Achievements',
              style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 18,
                  color: Colors.white)),
        ]),
        actions: const [CoinDisplay()],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(size.width * 0.05),
          child: Column(children: [
            // Streak hero
            _StreakHero(
                streak: state.streak,
                atRisk: state.streakAtRisk),
            const SizedBox(height: 20),

            // Weekly calendar
            _WeekCalendar(sessions: state.sessions),
            const SizedBox(height: 20),

            // Stats row
            Row(children: [
              _MiniStat(
                  icon: '⏱️',
                  label: 'Sessions',
                  value: '${state.totalSessions}',
                  color: const Color(0xFFFF9F43)),
              const SizedBox(width: 10),
              _MiniStat(
                  icon: '🧠',
                  label: 'Mins',
                  value: '${state.totalFocusMinutes}',
                  color: const Color(0xFF6C63FF)),
              const SizedBox(width: 10),
              _MiniStat(
                  icon: '🌱',
                  label: 'Plants',
                  value: '${state.ownedPlants.length}',
                  color: const Color(0xFF52B788)),
            ]),
            const SizedBox(height: 20),

            // Achievements
            Align(
              alignment: Alignment.centerLeft,
              child: Text('Achievements',
                  style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 17,
                      fontWeight: FontWeight.w800)),
            ),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.7,
              children: state.achievements
                  .map((a) => _AchievementCard(achievement: a))
                  .toList(),
            ),
            const SizedBox(height: 20),

            // Motivational quote
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFFFF6B35),
                    Color(0xFFFF9F43)
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(children: [
                const Text('💬',
                    style: TextStyle(fontSize: 26)),
                const SizedBox(height: 10),
                const Text(
                  '"Small steps every day lead to extraordinary results."',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontStyle: FontStyle.italic,
                      height: 1.5),
                ),
                const SizedBox(height: 6),
                Text('Keep going — your garden proves it! 🌱',
                    style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 12)),
              ]),
            ),
          ]),
        ),
      ),
    );
  }
}

// ── Streak hero ───────────────────────────────────────────────────────────────

class _StreakHero extends StatefulWidget {
  final int streak;
  final bool atRisk;
  const _StreakHero(
      {required this.streak, required this.atRisk});

  @override
  State<_StreakHero> createState() => _StreakHeroState();
}

class _StreakHeroState extends State<_StreakHero>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 1200))
      ..repeat(reverse: true);
    _scale = Tween<double>(begin: 0.95, end: 1.05).animate(
        CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: widget.atRisk
              ? [
                  const Color(0xFF3D1A00),
                  const Color(0xFF5C2800)
                ]
              : [
                  const Color(0xFF3D1A00),
                  const Color(0xFFCC4400)
                ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: widget.atRisk
              ? Colors.orange.withOpacity(0.3)
              : const Color(0xFFFF6B35).withOpacity(0.5),
          width: 1.5,
        ),
      ),
      child: Column(children: [
        AnimatedBuilder(
          animation: _scale,
          builder: (_, c) =>
              Transform.scale(scale: _scale.value, child: c),
          child: Text(widget.atRisk ? '⚠️' : '🔥',
              style:
                  TextStyle(fontSize: size.width * 0.16)),
        ),
        const SizedBox(height: 10),
        Text(
          '${widget.streak} Day Streak',
          style: TextStyle(
              color: Colors.white,
              fontSize: size.width * 0.075,
              fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 6),
        Text(
          widget.atRisk
              ? 'Focus today to keep your streak alive!'
              : "You're unstoppable! Keep focusing 💪",
          textAlign: TextAlign.center,
          style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 13,
              fontStyle: FontStyle.italic),
        ),
        if (widget.atRisk) ...[
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: Colors.orange.withOpacity(0.4)),
            ),
            child: const Text(
              '⚡ Start a 10-min session to save your streak!',
              textAlign: TextAlign.center,
              style:
                  TextStyle(color: Colors.orange, fontSize: 12),
            ),
          ),
        ],
      ]),
    );
  }
}

// ── Week calendar ─────────────────────────────────────────────────────────────

class _WeekCalendar extends StatelessWidget {
  final List<FocusSession> sessions;
  const _WeekCalendar({required this.sessions});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(18),
        border:
            Border.all(color: Colors.white.withOpacity(0.08)),
      ),
      child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
        const Text('This Week',
            style: TextStyle(
                color: Colors.white70,
                fontWeight: FontWeight.w700,
                fontSize: 14)),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(7, (i) {
            final dayDate = now.subtract(
                Duration(days: now.weekday - 1 - i));
            final hasSesh = sessions.any((s) =>
                s.completedAt.day == dayDate.day &&
                s.completedAt.month == dayDate.month);
            final isToday = dayDate.day == now.day;

            return Column(children: [
              Text(days[i],
                  style: TextStyle(
                      color: Colors.white38,
                      fontSize: 11,
                      fontWeight: isToday
                          ? FontWeight.w800
                          : FontWeight.normal)),
              const SizedBox(height: 6),
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: hasSesh
                      ? const Color(0xFFFF6B35)
                      : Colors.white.withOpacity(0.05),
                  shape: BoxShape.circle,
                  border: isToday
                      ? Border.all(
                          color: Colors.white.withOpacity(0.4),
                          width: 1.5)
                      : null,
                ),
                child: Center(
                  child: hasSesh
                      ? const Text('🔥',
                          style: TextStyle(fontSize: 15))
                      : Text('${dayDate.day}',
                          style: TextStyle(
                              color:
                                  Colors.white.withOpacity(0.3),
                              fontSize: 11)),
                ),
              ),
            ]);
          }),
        ),
      ]),
    );
  }
}

// ── Mini stat ─────────────────────────────────────────────────────────────────

class _MiniStat extends StatelessWidget {
  final String icon, label, value;
  final Color color;
  const _MiniStat(
      {required this.icon,
      required this.label,
      required this.value,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: color.withOpacity(0.25)),
        ),
        child: Column(children: [
          Text(icon, style: const TextStyle(fontSize: 20)),
          const SizedBox(height: 4),
          Text(value,
              style: TextStyle(
                  color: color,
                  fontWeight: FontWeight.w800,
                  fontSize: 16)),
          Text(label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  color: Colors.white38, fontSize: 10)),
        ]),
      ),
    );
  }
}

// ── Achievement card ──────────────────────────────────────────────────────────

class _AchievementCard extends StatelessWidget {
  final Map<String, dynamic> achievement;
  const _AchievementCard({required this.achievement});

  @override
  Widget build(BuildContext context) {
    final unlocked = achievement['unlocked'] as bool;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: unlocked
            ? const Color(0xFF2D1A00)
            : Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: unlocked
              ? const Color(0xFFFF9F43).withOpacity(0.4)
              : Colors.white.withOpacity(0.06),
        ),
      ),
      child: Row(children: [
        Text(
          achievement['icon'] as String,
          style: TextStyle(
              fontSize: 26,
              color: unlocked ? null : const Color(0xFF555555)),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
            Text(
              achievement['title'] as String,
              style: TextStyle(
                  color: unlocked
                      ? Colors.white
                      : Colors.white24,
                  fontWeight: FontWeight.w800,
                  fontSize: 11),
            ),
            const SizedBox(height: 2),
            Text(
              achievement['desc'] as String,
              style: TextStyle(
                  color: unlocked
                      ? Colors.white38
                      : Colors.white12,
                  fontSize: 9),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ]),
        ),
        if (unlocked)
          const Icon(Icons.check_circle_rounded,
              color: Color(0xFFFF9F43), size: 16),
      ]),
    );
  }
}