import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/demo_state.dart';
import '../widgets/coin_display.dart';

class TimerScreen extends StatefulWidget {
  final FocusTask? preselectedTask;
  const TimerScreen({super.key, this.preselectedTask});

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen>
    with SingleTickerProviderStateMixin, WidgetsBindingObserver {
  int _sel = 25;
  int _rem = 25;
  bool _running = false;
  bool _paused = false;
  bool _done = false;
  Timer? _timer;
  late AnimationController _pulse;

  final List<Map<String, dynamic>> _opts = [
    {'label': '10s', 'val': 10, 'coins': 2, 'emoji': '🌱'},
    {'label': '25s', 'val': 25, 'coins': 5, 'emoji': '🌿'},
    {'label': '45s', 'val': 45, 'coins': 10, 'emoji': '🌳'},
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);

    if (widget.preselectedTask != null) {
      final mins = widget.preselectedTask!.durationMinutes;
      _sel = mins <= 10 ? 10 : mins <= 25 ? 25 : 45;
      _rem = _sel;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _pulse.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached ||
        state == AppLifecycleState.hidden) {
      if (_running) _hardReset();
    }
  }

  void _hardReset() {
    _timer?.cancel();
    setState(() {
      _running = false;
      _paused = false;
      _rem = _sel;
      _done = false;
    });
  }

  void _pick(int v) {
    if (_running) return;
    setState(() {
      _sel = v;
      _rem = v;
      _done = false;
    });
  }

  void _start() {
    setState(() {
      _running = true;
      _paused = false;
      _done = false;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_rem <= 1) {
        t.cancel();
        _finish();
      } else {
        setState(() => _rem--);
      }
    });
  }

  void _pause() {
    _timer?.cancel();
    setState(() => _paused = true);
  }

  void _resume() {
    setState(() => _paused = false);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_rem <= 1) {
        t.cancel();
        _finish();
      } else {
        setState(() => _rem--);
      }
    });
  }

  void _stop() {
    _timer?.cancel();
    setState(() {
      _running = false;
      _paused = false;
      _rem = _sel;
      _done = false;
    });
  }

  void _finish() {
    final coins =
        _opts.firstWhere((o) => o['val'] == _sel)['coins'] as int;
    final taskTitle = widget.preselectedTask?.title ?? 'Focus session';
    final subject = widget.preselectedTask?.subject ?? 'General';
    context.read<DemoState>().completeSession(_sel, coins,
        task: taskTitle, subject: subject);
    if (widget.preselectedTask != null) {
      context.read<DemoState>().completeTask(widget.preselectedTask!.id);
    }
    setState(() {
      _running = false;
      _done = true;
      _rem = 0;
    });
    _showCompletionDialog(coins);
  }

  void _showCompletionDialog(int coins) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        backgroundColor: const Color(0xFFF0FAF4),
        title: const Text('🎉 Session Complete!',
            style:
                TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text('Great focus session!',
              style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 20, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFFFF3CD),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFFFD700)),
            ),
            child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
              Image.asset('assets/icons/coin.png',
                  width: 26,
                  height: 26,
                  filterQuality: FilterQuality.high,
                  errorBuilder: (_, __, ___) => const Icon(
                      Icons.monetization_on_rounded,
                      color: Color(0xFFFFD700),
                      size: 26)),
              const SizedBox(width: 8),
              Text('+$coins coins earned!',
                  style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF7A5C00))),
            ]),
          ),
        ]),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _rem = _sel;
                _done = false;
              });
            },
            child: const Text('Go Again'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2D6A4F),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('Back Home'),
          ),
        ],
      ),
    );
  }

  String get _disp {
    final m = _rem ~/ 60;
    final s = _rem % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  double get _prog => _sel > 0 ? _rem / _sel : 1.0;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final opt = _opts.firstWhere((o) => o['val'] == _sel);

    return Scaffold(
      backgroundColor: const Color(0xFF1B4332),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1B4332),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text('Focus Timer',
            style: TextStyle(
                fontWeight: FontWeight.w800, color: Colors.white)),
        actions: const [CoinDisplay()],
      ),
      body: SafeArea(
        child: Column(children: [
          // Duration picker
          Padding(
            padding: EdgeInsets.symmetric(
                horizontal: size.width * 0.05,
                vertical: size.height * 0.02),
            child: Row(
              children: _opts.map((o) {
                final sel = o['val'] == _sel;
                return Expanded(
                  child: GestureDetector(
                    onTap: () => _pick(o['val'] as int),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      margin: const EdgeInsets.symmetric(horizontal: 5),
                      padding: EdgeInsets.symmetric(
                          vertical: size.height * 0.015),
                      decoration: BoxDecoration(
                        color: sel
                            ? const Color(0xFF52B788)
                            : Colors.white.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: sel
                              ? const Color(0xFF95D5B2)
                              : Colors.transparent,
                          width: 1.5,
                        ),
                      ),
                      child: Column(children: [
                        Text(o['emoji'] as String,
                            style: const TextStyle(fontSize: 22)),
                        const SizedBox(height: 4),
                        Text(o['label'] as String,
                            style: TextStyle(
                                color: sel
                                    ? Colors.white
                                    : Colors.white.withOpacity(0.55),
                                fontWeight: FontWeight.w700,
                                fontSize: 14)),
                        Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                          Image.asset('assets/icons/coin.png',
                              width: 11,
                              height: 11,
                              filterQuality: FilterQuality.high,
                              errorBuilder: (_, __, ___) => Icon(
                                  Icons.monetization_on_rounded,
                                  color: sel
                                      ? const Color(0xFFFFD700)
                                      : Colors.white.withOpacity(0.35),
                                  size: 11)),
                          const SizedBox(width: 3),
                          Text('+${o['coins']}',
                              style: TextStyle(
                                  color: sel
                                      ? const Color(0xFFFFD700)
                                      : Colors.white.withOpacity(0.35),
                                  fontSize: 10)),
                        ]),
                      ]),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          // Task name if from planner
          if (widget.preselectedTask != null)
            Padding(
              padding: EdgeInsets.symmetric(
                  horizontal: size.width * 0.05),
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(children: [
                  const Text('📋',
                      style: TextStyle(fontSize: 14)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      widget.preselectedTask!.title,
                      style: TextStyle(
                          color: Colors.white.withOpacity(0.8),
                          fontSize: 13),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ]),
              ),
            ),

          // Timer circle
          Expanded(
            child: Center(
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                Text(opt['emoji'] as String,
                    style: const TextStyle(fontSize: 44)),
                SizedBox(height: size.height * 0.025),
                Stack(alignment: Alignment.center, children: [
                  SizedBox(
                    width: size.width * 0.55,
                    height: size.width * 0.55,
                    child: CircularProgressIndicator(
                      value: _prog,
                      strokeWidth: 10,
                      backgroundColor:
                          Colors.white.withOpacity(0.1),
                      valueColor: AlwaysStoppedAnimation<Color>(
                        _done
                            ? const Color(0xFFFFD700)
                            : const Color(0xFF52B788),
                      ),
                    ),
                  ),
                  AnimatedBuilder(
                    animation: _pulse,
                    builder: (_, c) => Transform.scale(
                      scale: _running && !_paused
                          ? 1.0 + _pulse.value * 0.03
                          : 1.0,
                      child: c,
                    ),
                    child: Text(
                      _disp,
                      style: TextStyle(
                        fontSize: size.width * 0.14,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        letterSpacing: 2,
                      ),
                    ),
                  ),
                ]),
                SizedBox(height: size.height * 0.02),
                Text(
                  _running
                      ? (_paused ? 'Paused ⏸' : 'Stay focused...')
                      : (_done ? 'Done! 🎉' : 'Ready?'),
                  style: TextStyle(
                      color: Colors.white.withOpacity(0.6),
                      fontSize: 15,
                      fontStyle: FontStyle.italic),
                ),
              ]),
            ),
          ),

          // Controls
          Padding(
            padding: EdgeInsets.all(size.width * 0.07),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (!_running)
                  _Btn(
                      icon: Icons.play_arrow_rounded,
                      color: const Color(0xFF52B788),
                      size: size.width * 0.18,
                      onTap: _start)
                else ...[
                  _Btn(
                      icon: Icons.stop_rounded,
                      color: Colors.red.shade400,
                      size: size.width * 0.14,
                      onTap: _stop),
                  SizedBox(width: size.width * 0.06),
                  _Btn(
                      icon: _paused
                          ? Icons.play_arrow_rounded
                          : Icons.pause_rounded,
                      color: const Color(0xFFFFD166),
                      size: size.width * 0.18,
                      onTap: _paused ? _resume : _pause),
                ],
              ],
            ),
          ),
        ]),
      ),
    );
  }
}

class _Btn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final double size;
  final VoidCallback onTap;
  const _Btn(
      {required this.icon,
      required this.color,
      required this.size,
      required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.4),
              blurRadius: 14,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Icon(icon, color: Colors.white, size: size * 0.5),
      ),
    );
  }
}