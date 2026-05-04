import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/demo_state.dart';
import '../widgets/coin_display.dart';

class FocusRoomScreen extends StatefulWidget {
  const FocusRoomScreen({super.key});

  @override
  State<FocusRoomScreen> createState() => _FocusRoomScreenState();
}

class _FocusRoomScreenState extends State<FocusRoomScreen>
    with SingleTickerProviderStateMixin {
  bool _inRoom = false;
  bool _timerRunning = false;
  int _mySeconds = 25 * 60;
  int _selectedSeconds = 25 * 60;
  Timer? _timer;
  Timer? _roomTicker;
  late AnimationController _pulseCtrl;

  final List<Map<String, dynamic>> _rooms = [
    {
      'name': 'Deep Study',
      'emoji': '📚',
      'users': 4,
      'vibe': 'Silent',
      'color': const Color(0xFF6C63FF)
    },
    {
      'name': 'Chill Focus',
      'emoji': '🎵',
      'users': 7,
      'vibe': 'Lo-fi',
      'color': const Color(0xFF4ECDC4)
    },
    {
      'name': 'Exam Prep',
      'emoji': '🎯',
      'users': 2,
      'vibe': 'Intense',
      'color': const Color(0xFFFF6B6B)
    },
    {
      'name': 'Morning Grind',
      'emoji': '☀️',
      'users': 5,
      'vibe': 'Energetic',
      'color': const Color(0xFFFFD166)
    },
  ];

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _roomTicker?.cancel();
    _pulseCtrl.dispose();
    super.dispose();
  }

  void _joinRoom() {
    setState(() => _inRoom = true);
    _roomTicker = Timer.periodic(const Duration(seconds: 1), (_) {
      context.read<DemoState>().tickRoomUsers();
    });
  }

  void _leaveRoom() {
    _timer?.cancel();
    _roomTicker?.cancel();
    setState(() {
      _inRoom = false;
      _timerRunning = false;
      _mySeconds = _selectedSeconds;
    });
  }

  void _startTimer() {
    setState(() => _timerRunning = true);
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (_mySeconds <= 1) {
        t.cancel();
        _onComplete();
      } else {
        setState(() => _mySeconds--);
      }
    });
  }

  void _onComplete() {
    final mins = _selectedSeconds ~/ 60;
    final coins = mins <= 10 ? 2 : mins <= 25 ? 5 : 10;
    context.read<DemoState>().completeSession(
          mins,
          coins,
          task: 'Focus Room session',
          subject: 'General',
        );
    setState(() => _timerRunning = false);
    if (!mounted) return;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24)),
        backgroundColor: const Color(0xFF0F3460),
        title: const Text(
          '🎉 Session Complete!',
          style: TextStyle(
              color: Colors.white, fontWeight: FontWeight.w800),
        ),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          const Text(
            'Amazing focus session with the room! 🌿',
            style: TextStyle(color: Colors.white70),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.08),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/icons/coin.png',
                  width: 26,
                  height: 26,
                  filterQuality: FilterQuality.high,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.monetization_on_rounded,
                    color: Color(0xFFFFD700),
                    size: 26,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '+$coins coins earned!',
                  style: const TextStyle(
                    color: Color(0xFFFFD700),
                    fontWeight: FontWeight.w800,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ]),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4ECDC4),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
            ),
            onPressed: () {
              Navigator.pop(context);
              setState(() => _mySeconds = _selectedSeconds);
            },
            child: const Text('Focus Again'),
          ),
        ],
      ),
    );
  }

  String _fmt(int s) {
    final m = s ~/ 60;
    final sec = s % 60;
    return '${m.toString().padLeft(2, '0')}:${sec.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F3460),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F3460),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Row(children: [
          Text('👥', style: TextStyle(fontSize: 22)),
          SizedBox(width: 8),
          Text(
            'Focus Rooms',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 20,
              color: Colors.white,
            ),
          ),
        ]),
        actions: const [CoinDisplay()],
      ),
      body: SafeArea(
        child: _inRoom ? _buildRoom() : _buildLobby(),
      ),
    );
  }

  // ── Lobby ─────────────────────────────────────────────────────

  Widget _buildLobby() {
    final size = MediaQuery.of(context).size;
    return SingleChildScrollView(
      padding: EdgeInsets.all(size.width * 0.05),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header banner
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF6C63FF), Color(0xFF4ECDC4)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(children: [
              const Text('🌍', style: TextStyle(fontSize: 38)),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Focus with others',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '18 people focusing right now',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.8),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ]),
          ),
          const SizedBox(height: 24),

          const Text(
            'Available Rooms',
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 14),

          ..._rooms.map((room) =>
              _RoomCard(room: room, onJoin: _joinRoom)),
        ],
      ),
    );
  }

  // ── In Room ───────────────────────────────────────────────────

  Widget _buildRoom() {
    final state = context.watch<DemoState>();
    final size = MediaQuery.of(context).size;
    final progress = _mySeconds / _selectedSeconds;

    return Column(children: [
      // Room header
      Container(
        padding: const EdgeInsets.symmetric(
            horizontal: 20, vertical: 12),
        color: Colors.white.withOpacity(0.05),
        child: Row(children: [
          const Text('🎵', style: TextStyle(fontSize: 20)),
          const SizedBox(width: 10),
          const Expanded(
            child: Text(
              'Chill Focus Room',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 16,
              ),
            ),
          ),
          TextButton(
            onPressed: _leaveRoom,
            child: const Text(
              'Leave',
              style: TextStyle(color: Color(0xFFFF6B6B)),
            ),
          ),
        ]),
      ),

      Expanded(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(size.width * 0.05),
          child: Column(children: [
            // My timer
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.06),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: const Color(0xFF4ECDC4).withOpacity(0.3),
                ),
              ),
              child: Column(children: [
                const Text(
                  'You',
                  style: TextStyle(
                      color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 16),

                // Circular timer
                Stack(alignment: Alignment.center, children: [
                  SizedBox(
                    width: size.width * 0.42,
                    height: size.width * 0.42,
                    child: CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 10,
                      backgroundColor:
                          Colors.white.withOpacity(0.1),
                      valueColor:
                          const AlwaysStoppedAnimation<Color>(
                              Color(0xFF4ECDC4)),
                    ),
                  ),
                  AnimatedBuilder(
                    animation: _pulseCtrl,
                    builder: (_, c) => Transform.scale(
                      scale: _timerRunning
                          ? 1.0 + _pulseCtrl.value * 0.03
                          : 1.0,
                      child: c,
                    ),
                    child: Text(
                      _fmt(_mySeconds),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: size.width * 0.1,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ]),
                const SizedBox(height: 18),

                // Duration selector
                if (!_timerRunning)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [10, 25, 45].map((min) {
                      final sel = _selectedSeconds == min * 60;
                      return GestureDetector(
                        onTap: () => setState(() {
                          _selectedSeconds = min * 60;
                          _mySeconds = min * 60;
                        }),
                        child: AnimatedContainer(
                          duration:
                              const Duration(milliseconds: 180),
                          margin: const EdgeInsets.symmetric(
                              horizontal: 6),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: sel
                                ? const Color(0xFF4ECDC4)
                                : Colors.white.withOpacity(0.08),
                            borderRadius:
                                BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${min}m',
                            style: TextStyle(
                              color: sel
                                  ? Colors.white
                                  : Colors.white60,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                const SizedBox(height: 16),
                if (!_timerRunning)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4ECDC4),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                            vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: const Text(
                        'Focus with Room',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                      onPressed: _startTimer,
                    ),
                  ),
              ]),
            ),
            const SizedBox(height: 20),

            // Room members header
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Room Members (${state.roomUsers.length + 1})',
                style: const TextStyle(
                  color: Colors.white70,
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Fake room members
            ...state.roomUsers
                .map((u) => _RoomMemberTile(user: u)),

            // You
            _SelfTile(
              timerRunning: _timerRunning,
              secondsLeft: _mySeconds,
              total: _selectedSeconds,
            ),
          ]),
        ),
      ),
    ]);
  }
}

// ── Room card ─────────────────────────────────────────────────────

class _RoomCard extends StatelessWidget {
  final Map<String, dynamic> room;
  final VoidCallback onJoin;
  const _RoomCard({required this.room, required this.onJoin});

  @override
  Widget build(BuildContext context) {
    final color = room['color'] as Color;
    return GestureDetector(
      onTap: onJoin,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.06),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
              color: color.withOpacity(0.25), width: 1.5),
        ),
        child: Row(children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                room['emoji'] as String,
                style: const TextStyle(fontSize: 22),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  room['name'] as String,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 4),
                Row(children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      room['vibe'] as String,
                      style: TextStyle(
                        color: color,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${room['users']} focusing',
                    style: const TextStyle(
                        color: Colors.white54, fontSize: 12),
                  ),
                ]),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Text(
              'Join',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

// ── Room member tile ──────────────────────────────────────────────

class _RoomMemberTile extends StatelessWidget {
  final RoomUser user;
  const _RoomMemberTile({required this.user});

  @override
  Widget build(BuildContext context) {
    final progress = (user.secondsLeft / (25 * 60)).clamp(0.0, 1.0);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(
          horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
            color: Colors.white.withOpacity(0.08)),
      ),
      child: Row(children: [
        Text(user.avatar, style: const TextStyle(fontSize: 24)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                Text(
                  user.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                const Spacer(),
                Text(
                  user.completed
                      ? '✅ Done'
                      : '${user.secondsLeft ~/ 60}m left',
                  style: TextStyle(
                    color: user.completed
                        ? const Color(0xFF52B788)
                        : Colors.white54,
                    fontSize: 12,
                  ),
                ),
              ]),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: user.completed ? 1.0 : progress,
                  backgroundColor:
                      Colors.white.withOpacity(0.1),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    user.completed
                        ? const Color(0xFF52B788)
                        : const Color(0xFF4ECDC4),
                  ),
                  minHeight: 5,
                ),
              ),
            ],
          ),
        ),
      ]),
    );
  }
}

// ── Self tile ─────────────────────────────────────────────────────

class _SelfTile extends StatelessWidget {
  final bool timerRunning;
  final int secondsLeft;
  final int total;
  const _SelfTile({
    required this.timerRunning,
    required this.secondsLeft,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    final progress = (secondsLeft / total).clamp(0.0, 1.0);
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(
          horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF4ECDC4).withOpacity(0.1),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFF4ECDC4).withOpacity(0.4),
        ),
      ),
      child: Row(children: [
        const Text('🧑‍💻', style: TextStyle(fontSize: 24)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                const Text(
                  'You',
                  style: TextStyle(
                    color: Color(0xFF4ECDC4),
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 6, vertical: 1),
                  decoration: BoxDecoration(
                    color: const Color(0xFF4ECDC4)
                        .withOpacity(0.2),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: const Text(
                    'You',
                    style: TextStyle(
                        color: Color(0xFF4ECDC4), fontSize: 10),
                  ),
                ),
                const Spacer(),
                Text(
                  timerRunning
                      ? '${secondsLeft ~/ 60}m left'
                      : 'Not started',
                  style: const TextStyle(
                      color: Colors.white54, fontSize: 12),
                ),
              ]),
              const SizedBox(height: 6),
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: timerRunning ? progress : 0.0,
                  backgroundColor:
                      Colors.white.withOpacity(0.1),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                      Color(0xFF4ECDC4)),
                  minHeight: 5,
                ),
              ),
            ],
          ),
        ),
      ]),
    );
  }
}