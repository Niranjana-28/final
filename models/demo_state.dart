import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

// ── Plant definitions ─────────────────────────────────────────────────────────

class Plant {
  final String id;
  final String name;
  final String emoji;
  final int cost;
  final String description;
  final String imagePath;

  const Plant({
    required this.id,
    required this.name,
    required this.emoji,
    required this.cost,
    required this.description,
    required this.imagePath,
  });
}

const List<Plant> allPlants = [
  Plant(id: 'p1', name: 'Sprout',         emoji: '🌱', cost: 5,  description: 'A tiny hopeful sprout',  imagePath: 'assets/sprout.png'),
  Plant(id: 'p2', name: 'Sunflower',      emoji: '🌻', cost: 15, description: 'Bright & cheerful',       imagePath: 'assets/sunflower.png'),
  Plant(id: 'p3', name: 'Lavender',       emoji: '💜', cost: 20, description: 'Classic beauty',          imagePath: 'assets/lavender.png'),
  Plant(id: 'p4', name: 'Cactus',         emoji: '🌵', cost: 10, description: 'Low maintenance friend',  imagePath: 'assets/cactus.png'),
  Plant(id: 'p5', name: 'Cherry Blossom', emoji: '🌸', cost: 30, description: 'Rare & ephemeral',        imagePath: 'assets/cherry_blossom.png'),
  Plant(id: 'p6', name: 'Coconut Tree',   emoji: '🌴', cost: 25, description: 'Tropical vibes',          imagePath: 'assets/coco_tree.png'),
  Plant(id: 'p7', name: 'Maple Tree',     emoji: '🍁', cost: 35, description: 'Autumn legend',           imagePath: 'assets/maple_tree.png'),
  Plant(id: 'p9', name: 'Bamboo',         emoji: '🎋', cost: 18, description: 'Grows fast & tall',       imagePath: 'assets/bamboo.png'),
];

// ── Owned plant instance ──────────────────────────────────────────────────────

class OwnedPlant {
  final String plantId;
  final String instanceId;
  final double x;
  final double y;

  OwnedPlant({
    required this.plantId,
    required this.instanceId,
    required this.x,
    required this.y,
  });

  Map<String, dynamic> toMap() => {
    'plantId': plantId,
    'instanceId': instanceId,
    'x': x,
    'y': y,
  };

  factory OwnedPlant.fromMap(Map<String, dynamic> map) => OwnedPlant(
    plantId: map['plantId'] as String,
    instanceId: map['instanceId'] as String,
    x: (map['x'] as num).toDouble(),
    y: (map['y'] as num).toDouble(),
  );
}

// ── Task model ────────────────────────────────────────────────────────────────

class FocusTask {
  final String id;
  String title;
  String subject;
  int durationMinutes;
  bool completed;
  int coinsEarned;

  FocusTask({
    required this.id,
    required this.title,
    required this.subject,
    required this.durationMinutes,
    this.completed = false,
    this.coinsEarned = 0,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'title': title,
    'subject': subject,
    'durationMinutes': durationMinutes,
    'completed': completed,
    'coinsEarned': coinsEarned,
  };

  factory FocusTask.fromMap(Map<String, dynamic> map) => FocusTask(
    id: map['id'] as String,
    title: map['title'] as String,
    subject: map['subject'] as String,
    durationMinutes: map['durationMinutes'] as int,
    completed: map['completed'] as bool,
    coinsEarned: map['coinsEarned'] as int,
  );
}

// ── Session history ───────────────────────────────────────────────────────────

class FocusSession {
  final String taskTitle;
  final String subject;
  final int minutes;
  final int coinsEarned;
  final DateTime completedAt;

  FocusSession({
    required this.taskTitle,
    required this.subject,
    required this.minutes,
    required this.coinsEarned,
    required this.completedAt,
  });

  Map<String, dynamic> toMap() => {
    'taskTitle': taskTitle,
    'subject': subject,
    'minutes': minutes,
    'coinsEarned': coinsEarned,
    'completedAt': completedAt.toIso8601String(),
  };

  factory FocusSession.fromMap(Map<String, dynamic> map) => FocusSession(
    taskTitle: map['taskTitle'] as String,
    subject: map['subject'] as String,
    minutes: map['minutes'] as int,
    coinsEarned: map['coinsEarned'] as int,
    completedAt: DateTime.parse(map['completedAt'] as String),
  );
}

// ── Focus room user ───────────────────────────────────────────────────────────

class RoomUser {
  final String name;
  final String avatar;
  int secondsLeft;
  bool completed;

  RoomUser({
    required this.name,
    required this.avatar,
    required this.secondsLeft,
    this.completed = false,
  });
}

// ── Main app state ────────────────────────────────────────────────────────────

class DemoState extends ChangeNotifier {
  int _coins = 47;
  int _streak = 5;
  int _totalSessions = 12;
  int _totalFocusMinutes = 280;
  DateTime _lastSessionDate =
      DateTime.now().subtract(const Duration(hours: 3));
  bool _loaded = false;
  bool _isFirstLaunch = true;

  int get coins => _coins;
  int get streak => _streak;
  int get totalSessions => _totalSessions;
  int get totalFocusMinutes => _totalFocusMinutes;
  DateTime get lastSessionDate => _lastSessionDate;
  bool get loaded => _loaded;
  bool get streakAtRisk =>
      DateTime.now().difference(_lastSessionDate).inHours > 20;

  // ── Plants ────────────────────────────────────────────────────────────────
  final List<OwnedPlant> _ownedPlants = [];

  List<OwnedPlant> get ownedPlants => _ownedPlants;
  int countOwned(String plantId) =>
      _ownedPlants.where((p) => p.plantId == plantId).length;

  // ── Tasks ─────────────────────────────────────────────────────────────────
  final List<FocusTask> _tasks = [];

  List<FocusTask> get tasks => _tasks;
  List<FocusTask> get pendingTasks =>
      _tasks.where((t) => !t.completed).toList();
  List<FocusTask> get completedTasks =>
      _tasks.where((t) => t.completed).toList();

  // ── Sessions ──────────────────────────────────────────────────────────────
  final List<FocusSession> _sessions = [];

  List<FocusSession> get sessions => _sessions;

  // ── Weekly data ───────────────────────────────────────────────────────────
  List<double> get weeklyMinutes {
    final now = DateTime.now();
    return List.generate(7, (i) {
      final day = now.subtract(Duration(days: now.weekday - 1 - i));
      return _sessions
          .where((s) =>
              s.completedAt.day == day.day &&
              s.completedAt.month == day.month)
          .fold(0.0, (sum, s) => sum + s.minutes);
    });
  }

  List<String> get weekDays => ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  Map<String, double> get subjectBreakdown {
    final map = <String, double>{};
    for (final s in _sessions) {
      map[s.subject] = (map[s.subject] ?? 0) + s.minutes;
    }
    return map;
  }

  // ── Room users ────────────────────────────────────────────────────────────
  final List<RoomUser> _roomUsers = [
    RoomUser(name: 'Sarah K',  avatar: '👩‍💻', secondsLeft: 1080),
    RoomUser(name: 'Arjun M',  avatar: '👨‍🎓', secondsLeft: 240),
    RoomUser(name: 'Priya S',  avatar: '👩‍🎓', secondsLeft: 1500),
    RoomUser(name: 'Liam T',   avatar: '🧑‍💻', secondsLeft: 720),
  ];

  List<RoomUser> get roomUsers => _roomUsers;

  void tickRoomUsers() {
    for (final u in _roomUsers) {
      if (u.secondsLeft > 0) {
        u.secondsLeft -= 1;
        if (u.secondsLeft <= 0) u.completed = true;
      }
    }
    notifyListeners();
  }

  // ── Achievements ──────────────────────────────────────────────────────────
  List<Map<String, dynamic>> get achievements => [
    {'icon': '🌱', 'title': 'First Seed',    'desc': 'Complete your first session',  'unlocked': _totalSessions >= 1},
    {'icon': '🔥', 'title': '5 Day Streak',  'desc': 'Focus 5 days in a row',         'unlocked': _streak >= 5},
    {'icon': '🌻', 'title': 'Collector',     'desc': 'Own 5 plants',                  'unlocked': _ownedPlants.length >= 5},
    {'icon': '⏱️', 'title': 'Deep Focus',    'desc': 'Complete a 45 min session',     'unlocked': _sessions.any((s) => s.minutes >= 45)},
    {'icon': '🏆', 'title': 'Century',       'desc': 'Earn 100 coins total',          'unlocked': _coins >= 100},
    {'icon': '🌳', 'title': 'Forest Keeper', 'desc': 'Own 10 plants',                 'unlocked': _ownedPlants.length >= 10},
    {'icon': '💎', 'title': 'Elite Focuser', 'desc': 'Complete 50 sessions',          'unlocked': _totalSessions >= 50},
    {'icon': '🌍', 'title': 'Garden Master', 'desc': 'Unlock all plants',             'unlocked': _ownedPlants.map((p) => p.plantId).toSet().length >= allPlants.length},
  ];

  // ── Constructor ───────────────────────────────────────────────────────────
  DemoState() {
    _loadFromPrefs();
  }

  // ── Shared Preferences ────────────────────────────────────────────────────
  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    _isFirstLaunch = prefs.getBool('fg_launched') ?? true;

    if (_isFirstLaunch) {
      // First launch — load demo preloaded data
      _loadDemoData();
      await prefs.setBool('fg_launched', false);
      await _saveToPrefs();
    } else {
      // Returning user — load saved data
      _coins = prefs.getInt('fg_coins') ?? 47;
      _streak = prefs.getInt('fg_streak') ?? 5;
      _totalSessions = prefs.getInt('fg_totalSessions') ?? 12;
      _totalFocusMinutes = prefs.getInt('fg_totalFocusMinutes') ?? 280;
      final lastSession = prefs.getString('fg_lastSessionDate');
      if (lastSession != null) {
        _lastSessionDate = DateTime.parse(lastSession);
      }

      // Load owned plants
      final plantsJson = prefs.getString('fg_ownedPlants');
      if (plantsJson != null) {
        final List decoded = jsonDecode(plantsJson);
        _ownedPlants.addAll(
          decoded.map((e) => OwnedPlant.fromMap(Map<String, dynamic>.from(e))),
        );
      }

      // Load tasks
      final tasksJson = prefs.getString('fg_tasks');
      if (tasksJson != null) {
        final List decoded = jsonDecode(tasksJson);
        _tasks.addAll(
          decoded.map((e) => FocusTask.fromMap(Map<String, dynamic>.from(e))),
        );
      }

      // Load sessions
      final sessionsJson = prefs.getString('fg_sessions');
      if (sessionsJson != null) {
        final List decoded = jsonDecode(sessionsJson);
        _sessions.addAll(
          decoded.map((e) => FocusSession.fromMap(Map<String, dynamic>.from(e))),
        );
      }
    }

    _loaded = true;
    notifyListeners();
  }

  void _loadDemoData() {
    _coins = 47;
    _streak = 5;
    _totalSessions = 12;
    _totalFocusMinutes = 280;
    _lastSessionDate = DateTime.now().subtract(const Duration(hours: 3));

    _ownedPlants.addAll([
      OwnedPlant(plantId: 'p1', instanceId: 'i1', x: 0.2, y: 0.3),
      OwnedPlant(plantId: 'p1', instanceId: 'i2', x: 0.5, y: 0.2),
      OwnedPlant(plantId: 'p2', instanceId: 'i3', x: 0.7, y: 0.4),
      OwnedPlant(plantId: 'p4', instanceId: 'i4', x: 0.3, y: 0.6),
      OwnedPlant(plantId: 'p9', instanceId: 'i5', x: 0.6, y: 0.65),
    ]);

    _tasks.addAll([
      FocusTask(id: 't1', title: 'Revise algebra formulas', subject: 'Math',    durationMinutes: 25, completed: true,  coinsEarned: 5),
      FocusTask(id: 't2', title: 'Read chapter 4',          subject: 'Biology', durationMinutes: 10, completed: true,  coinsEarned: 2),
      FocusTask(id: 't3', title: 'Practice past papers',    subject: 'Math',    durationMinutes: 45, completed: false),
      FocusTask(id: 't4', title: 'Write essay introduction', subject: 'English', durationMinutes: 25, completed: false),
      FocusTask(id: 't5', title: 'Physics problem set',     subject: 'Physics', durationMinutes: 25, completed: false),
    ]);

    _sessions.addAll([
      FocusSession(taskTitle: 'Revise algebra',   subject: 'Math',    minutes: 25, coinsEarned: 5,  completedAt: DateTime.now().subtract(const Duration(hours: 3))),
      FocusSession(taskTitle: 'Read chapter 4',   subject: 'Biology', minutes: 10, coinsEarned: 2,  completedAt: DateTime.now().subtract(const Duration(hours: 5))),
      FocusSession(taskTitle: 'Essay draft',      subject: 'English', minutes: 25, coinsEarned: 5,  completedAt: DateTime.now().subtract(const Duration(days: 1, hours: 2))),
      FocusSession(taskTitle: 'Chemistry notes',  subject: 'Science', minutes: 45, coinsEarned: 10, completedAt: DateTime.now().subtract(const Duration(days: 1, hours: 4))),
      FocusSession(taskTitle: 'Math practice',    subject: 'Math',    minutes: 25, coinsEarned: 5,  completedAt: DateTime.now().subtract(const Duration(days: 2))),
      FocusSession(taskTitle: 'History reading',  subject: 'History', minutes: 25, coinsEarned: 5,  completedAt: DateTime.now().subtract(const Duration(days: 2, hours: 3))),
      FocusSession(taskTitle: 'Physics problems', subject: 'Physics', minutes: 45, coinsEarned: 10, completedAt: DateTime.now().subtract(const Duration(days: 3))),
    ]);
  }

  Future<void> _saveToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('fg_coins', _coins);
    await prefs.setInt('fg_streak', _streak);
    await prefs.setInt('fg_totalSessions', _totalSessions);
    await prefs.setInt('fg_totalFocusMinutes', _totalFocusMinutes);
    await prefs.setString('fg_lastSessionDate', _lastSessionDate.toIso8601String());
    await prefs.setString('fg_ownedPlants',
        jsonEncode(_ownedPlants.map((p) => p.toMap()).toList()));
    await prefs.setString('fg_tasks',
        jsonEncode(_tasks.map((t) => t.toMap()).toList()));
    await prefs.setString('fg_sessions',
        jsonEncode(_sessions.map((s) => s.toMap()).toList()));
  }

  // ── Actions ───────────────────────────────────────────────────────────────

  void addCoins(int n) {
    _coins += n;
    _saveToPrefs();
    notifyListeners();
  }

  bool buyPlant(Plant p) {
    if (_coins >= p.cost) {
      _coins -= p.cost;
      final rng = Random();
      _ownedPlants.add(OwnedPlant(
        plantId: p.id,
        instanceId: '${p.id}_${DateTime.now().millisecondsSinceEpoch}',
        x: (0.1 + rng.nextDouble() * 0.78).clamp(0.1, 0.88),
        y: (0.1 + rng.nextDouble() * 0.73).clamp(0.1, 0.85),
      ));
      _saveToPrefs();
      notifyListeners();
      return true;
    }
    return false;
  }

  void completeSession(int minutes, int coinsEarned,
      {String task = 'Focus session', String subject = 'General'}) {
    _coins += coinsEarned;
    _totalSessions++;
    _totalFocusMinutes += minutes;

    // Update streak
    final now = DateTime.now();
    final diff = now.difference(_lastSessionDate).inHours;
    if (diff >= 20 && diff < 48) {
      _streak++;
    } else if (diff >= 48) {
      _streak = 1;
    }
    _lastSessionDate = now;

    _sessions.insert(0, FocusSession(
      taskTitle: task,
      subject: subject,
      minutes: minutes,
      coinsEarned: coinsEarned,
      completedAt: now,
    ));

    _saveToPrefs();
    notifyListeners();
  }

  void completeTask(String taskId) {
    final task = _tasks.firstWhere((t) => t.id == taskId);
    task.completed = true;
    final coins = task.durationMinutes <= 10
        ? 2
        : task.durationMinutes <= 25
            ? 5
            : 10;
    task.coinsEarned = coins;
    completeSession(task.durationMinutes, coins,
        task: task.title, subject: task.subject);
  }

  void addTask(String title, String subject, int minutes) {
    _tasks.add(FocusTask(
      id: 't${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      subject: subject,
      durationMinutes: minutes,
    ));
    _saveToPrefs();
    notifyListeners();
  }

  void addAiTasks(List<Map<String, dynamic>> aiTasks) {
    for (final t in aiTasks) {
      _tasks.add(FocusTask(
        id: 't${DateTime.now().millisecondsSinceEpoch}_${_tasks.length}',
        title: t['title'] as String,
        subject: t['subject'] as String,
        durationMinutes: t['minutes'] as int,
      ));
    }
    _saveToPrefs();
    notifyListeners();
  }

  // Reset demo data (useful for testing)
  Future<void> resetDemo() async {
    _ownedPlants.clear();
    _tasks.clear();
    _sessions.clear();
    _loadDemoData();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('fg_launched', true);
    await _saveToPrefs();
    notifyListeners();
  }
}