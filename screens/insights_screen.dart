import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/demo_state.dart';
import '../widgets/coin_display.dart';

class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key});

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<DemoState>();

    return Scaffold(
      backgroundColor: const Color(0xFF0D1117),
      appBar: AppBar(
        backgroundColor: const Color(0xFF161B22),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Row(children: [
          Text('📊', style: TextStyle(fontSize: 22)),
          SizedBox(width: 8),
          Text('Insights',
              style: TextStyle(
                  fontWeight: FontWeight.w800, fontSize: 20)),
        ]),
        actions: const [CoinDisplay()],
        bottom: TabBar(
          controller: _tabs,
          indicatorColor: const Color(0xFF52B788),
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white38,
          tabs: const [
            Tab(text: 'This Week'),
            Tab(text: 'History'),
          ],
        ),
      ),
      body: SafeArea(
        child: TabBarView(
          controller: _tabs,
          children: [
            _buildWeekView(state),
            _buildHistory(state),
          ],
        ),
      ),
    );
  }

  Widget _buildWeekView(DemoState state) {
    final size = MediaQuery.of(context).size;
    final weekly = state.weeklyMinutes;
    final maxY = weekly.isEmpty
        ? 60.0
        : (weekly.reduce((a, b) => a > b ? a : b) + 20)
            .clamp(60.0, 200.0);

    return SingleChildScrollView(
      padding: EdgeInsets.all(size.width * 0.05),
      child: Column(children: [
        // Summary cards
        Row(children: [
          _StatCard(
              label: 'Total Focus',
              value: '${state.totalFocusMinutes}m',
              icon: '🧠',
              color: const Color(0xFF6C63FF)),
          const SizedBox(width: 12),
          _StatCard(
              label: 'Sessions',
              value: '${state.totalSessions}',
              icon: '⏱️',
              color: const Color(0xFF52B788)),
          const SizedBox(width: 12),
          _StatCard(
              label: 'Streak',
              value: '${state.streak}🔥',
              icon: '⭐',
              color: const Color(0xFFFFD166)),
        ]),
        const SizedBox(height: 24),

        // Bar chart
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF161B22),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
                color: Colors.white.withOpacity(0.06)),
          ),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
            const Text('Daily Focus (minutes)',
                style: TextStyle(
                    color: Colors.white70,
                    fontWeight: FontWeight.w700,
                    fontSize: 14)),
            const SizedBox(height: 20),
            SizedBox(
              height: size.height * 0.22,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: maxY,
                  barTouchData: BarTouchData(
                    enabled: true,
                    touchTooltipData: BarTouchTooltipData(
                      getTooltipColor: (_) =>
                          const Color(0xFF2D6A4F),
                      getTooltipItem: (group, _, rod, __) =>
                          BarTooltipItem(
                        '${rod.toY.toInt()} min',
                        const TextStyle(
                            color: Colors.white,
                            fontSize: 11),
                      ),
                    ),
                  ),
                  titlesData: FlTitlesData(
                    leftTitles: const AxisTitles(
                        sideTitles:
                            SideTitles(showTitles: false)),
                    rightTitles: const AxisTitles(
                        sideTitles:
                            SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(
                        sideTitles:
                            SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (v, _) {
                          final days = state.weekDays;
                          final idx = v.toInt();
                          if (idx < 0 || idx >= days.length) {
                            return const SizedBox();
                          }
                          return Padding(
                            padding: const EdgeInsets.only(
                                top: 6),
                            child: Text(days[idx],
                                style: const TextStyle(
                                    color: Colors.white38,
                                    fontSize: 11)),
                          );
                        },
                      ),
                    ),
                  ),
                  gridData: FlGridData(
                    show: true,
                    drawHorizontalLine: true,
                    horizontalInterval: 30,
                    getDrawingHorizontalLine: (_) => FlLine(
                      color: Colors.white.withOpacity(0.05),
                      strokeWidth: 1,
                    ),
                    drawVerticalLine: false,
                  ),
                  borderData: FlBorderData(show: false),
                  barGroups: List.generate(
                    weekly.length,
                    (i) => BarChartGroupData(
                      x: i,
                      barRods: [
                        BarChartRodData(
                          toY: weekly[i],
                          width: size.width * 0.055,
                          borderRadius:
                              const BorderRadius.vertical(
                                  top: Radius.circular(6)),
                          gradient: LinearGradient(
                            colors: weekly[i] >= 80
                                ? [
                                    const Color(0xFFFFD700),
                                    const Color(0xFFFF9F43)
                                  ]
                                : [
                                    const Color(0xFF52B788),
                                    const Color(0xFF2D6A4F)
                                  ],
                            begin: Alignment.bottomCenter,
                            end: Alignment.topCenter,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 20),

        // Subject breakdown
        if (state.subjectBreakdown.isNotEmpty)
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF161B22),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                  color: Colors.white.withOpacity(0.06)),
            ),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              const Text('By Subject',
                  style: TextStyle(
                      color: Colors.white70,
                      fontWeight: FontWeight.w700,
                      fontSize: 14)),
              const SizedBox(height: 16),
              ...state.subjectBreakdown.entries.map((e) {
                final total = state.subjectBreakdown.values
                    .fold(0.0, (s, v) => s + v);
                final pct = total > 0 ? e.value / total : 0.0;
                return _SubjectBar(
                    subject: e.key,
                    minutes: e.value.toInt(),
                    pct: pct);
              }),
            ]),
          ),
        const SizedBox(height: 20),

        // Most productive time
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: const Color(0xFF161B22),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
                color: Colors.white.withOpacity(0.06)),
          ),
          child: Row(children: [
            const Text('⏰', style: TextStyle(fontSize: 34)),
            const SizedBox(width: 16),
            Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
              const Text('Most Productive Time',
                  style: TextStyle(
                      color: Colors.white70, fontSize: 13)),
              const SizedBox(height: 4),
              const Text('4:00 PM – 6:00 PM',
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 17,
                      fontWeight: FontWeight.w800)),
              Text('Based on your last 7 sessions',
                  style: TextStyle(
                      color: Colors.white38, fontSize: 11)),
            ]),
          ]),
        ),
      ]),
    );
  }

  Widget _buildHistory(DemoState state) {
    final size = MediaQuery.of(context).size;
    if (state.sessions.isEmpty) {
      return const Center(
        child: Text('No sessions yet!\nComplete a focus session to see history.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white38, fontSize: 14)),
      );
    }
    return ListView.separated(
      padding: EdgeInsets.all(size.width * 0.04),
      itemCount: state.sessions.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (_, i) {
        final s = state.sessions[i];
        final isToday =
            DateTime.now().difference(s.completedAt).inHours < 24;
        return Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF161B22),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
                color: Colors.white.withOpacity(0.06)),
          ),
          child: Row(children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: const Color(0xFF52B788).withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: const Center(
                  child:
                      Text('⏱️', style: TextStyle(fontSize: 18))),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Text(s.taskTitle,
                    style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 13)),
                const SizedBox(height: 3),
                Row(children: [
                  _SubjectPill(subject: s.subject),
                  const SizedBox(width: 8),
                  Text('${s.minutes} min',
                      style: const TextStyle(
                          color: Colors.white38,
                          fontSize: 11)),
                  const SizedBox(width: 8),
                  Text(
                      isToday ? 'Today' : 'Yesterday',
                      style: const TextStyle(
                          color: Colors.white38,
                          fontSize: 11)),
                ]),
              ]),
            ),
            Text('+${s.coinsEarned} 🪙',
                style: const TextStyle(
                    color: Color(0xFFFFD700),
                    fontWeight: FontWeight.w800,
                    fontSize: 13)),
          ]),
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label, value, icon;
  final Color color;
  const _StatCard(
      {required this.label,
      required this.value,
      required this.icon,
      required this.color});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: color.withOpacity(0.12),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(children: [
          Text(icon, style: const TextStyle(fontSize: 22)),
          const SizedBox(height: 5),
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

class _SubjectBar extends StatelessWidget {
  final String subject;
  final int minutes;
  final double pct;
  const _SubjectBar(
      {required this.subject,
      required this.minutes,
      required this.pct});

  Color get _color {
    switch (subject) {
      case 'Math':      return const Color(0xFF6C63FF);
      case 'Biology':   return const Color(0xFF52B788);
      case 'English':   return const Color(0xFFFF6B6B);
      case 'Physics':   return const Color(0xFF4ECDC4);
      case 'History':   return const Color(0xFFFFD166);
      case 'Science':   return const Color(0xFF52B788);
      default:          return const Color(0xFF95D5B2);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(children: [
        SizedBox(
          width: 72,
          child: Text(subject,
              style: const TextStyle(
                  color: Colors.white60, fontSize: 12)),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: pct,
              backgroundColor: Colors.white.withOpacity(0.06),
              valueColor:
                  AlwaysStoppedAnimation<Color>(_color),
              minHeight: 8,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Text('${minutes}m',
            style: TextStyle(
                color: _color,
                fontWeight: FontWeight.w700,
                fontSize: 12)),
      ]),
    );
  }
}

class _SubjectPill extends StatelessWidget {
  final String subject;
  const _SubjectPill({required this.subject});

  Color get _color {
    switch (subject) {
      case 'Math':      return const Color(0xFF6C63FF);
      case 'Biology':   return const Color(0xFF52B788);
      case 'English':   return const Color(0xFFFF6B6B);
      case 'Physics':   return const Color(0xFF4ECDC4);
      case 'History':   return const Color(0xFFFFD166);
      case 'Science':   return const Color(0xFF52B788);
      default:          return const Color(0xFF95D5B2);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: _color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(subject,
          style: TextStyle(
              color: _color,
              fontSize: 11,
              fontWeight: FontWeight.w700)),
    );
  }
}