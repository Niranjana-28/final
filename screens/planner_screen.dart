import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import '../models/demo_state.dart';
import '../widgets/coin_display.dart';
import '../constants.dart';
import 'timer_screen.dart';

class PlannerScreen extends StatefulWidget {
  const PlannerScreen({super.key});

  @override
  State<PlannerScreen> createState() => _PlannerScreenState();
}

class _PlannerScreenState extends State<PlannerScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabs;
  final _taskCtrl = TextEditingController();
  bool _aiLoading = false;
  String _selectedSubject = 'General';
  int _selectedMinutes = 25;

  final List<String> _subjects = [
    'Math', 'Biology', 'English',
    'Physics', 'History', 'Chemistry', 'General'
  ];

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabs.dispose();
    _taskCtrl.dispose();
    super.dispose();
  }

  Future<void> _aiBreakdown(String task) async {
    if (task.trim().isEmpty) return;
    setState(() => _aiLoading = true);

    try {
      final response = await http.post(
        Uri.parse(
          'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=$geminiApiKey',
        ),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'system_instruction': {
            'parts': [
              {
                'text':
                    '''You are a study planner AI for students with ADHD.
Break down the given task into 2-4 small focused sessions.
Respond ONLY with a valid JSON array no markdown no explanation:
[{"title": "specific subtask", "subject": "subject name", "minutes": 10}]
Valid minutes values: 10 25 or 45 only.
Keep titles short and specific.'''
              }
            ]
          },
          'contents': [
            {
              'role': 'user',
              'parts': [
                {'text': 'Break down this task: $task'}
              ]
            }
          ],
          'generationConfig': {
            'maxOutputTokens': 500,
            'temperature': 0.3,
          },
        }),
      );

      final data = jsonDecode(response.body);
      final text = data['candidates'][0]['content']['parts'][0]
          ['text'] as String;
      final clean = text
          .replaceAll('```json', '')
          .replaceAll('```', '')
          .trim();
      final List decoded = jsonDecode(clean);
      final tasks = decoded
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();

      if (mounted) {
        context.read<DemoState>().addAiTasks(tasks);
        _taskCtrl.clear();
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('${tasks.length} sessions added! 🌱'),
          backgroundColor: const Color(0xFF2D6A4F),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12)),
        ));
        _tabs.animateTo(0);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: const Text('Could not break down task. Try again!'),
          backgroundColor: Colors.red.shade400,
          behavior: SnackBarBehavior.floating,
        ));
      }
    }

    if (mounted) setState(() => _aiLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<DemoState>();
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FFF9),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2D6A4F),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Row(children: [
          Text('📋', style: TextStyle(fontSize: 22)),
          SizedBox(width: 8),
          Text('Focus Planner',
              style: TextStyle(
                  fontWeight: FontWeight.w800, fontSize: 20)),
        ]),
        actions: const [CoinDisplay()],
        bottom: TabBar(
          controller: _tabs,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          tabs: const [
            Tab(text: 'My Tasks'),
            Tab(text: '✨ AI Breakdown'),
          ],
        ),
      ),
      body: SafeArea(
        child: TabBarView(
          controller: _tabs,
          children: [
            // ── Tab 1: Task list ────────────────────────────────────
            Column(children: [
              // Add task
              Container(
                color: Colors.white,
                padding: EdgeInsets.all(size.width * 0.04),
                child: Column(children: [
                  Row(children: [
                    Expanded(
                      child: TextField(
                        controller: _taskCtrl,
                        decoration: InputDecoration(
                          hintText: 'Add a task...',
                          hintStyle: TextStyle(
                              color: Colors.grey.shade400,
                              fontSize: 14),
                          filled: true,
                          fillColor: const Color(0xFFF0FAF4),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding:
                              const EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 12),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    GestureDetector(
                      onTap: () {
                        if (_taskCtrl.text.trim().isNotEmpty) {
                          context.read<DemoState>().addTask(
                              _taskCtrl.text.trim(),
                              _selectedSubject,
                              _selectedMinutes);
                          _taskCtrl.clear();
                        }
                      },
                      child: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: const Color(0xFF2D6A4F),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.add,
                            color: Colors.white, size: 22),
                      ),
                    ),
                  ]),
                  const SizedBox(height: 10),
                  // Subject + duration row
                  Row(children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _selectedSubject,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: const Color(0xFFF0FAF4),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding:
                              const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                        ),
                        items: _subjects
                            .map((s) => DropdownMenuItem(
                                value: s,
                                child: Text(s,
                                    style: const TextStyle(
                                        fontSize: 13))))
                            .toList(),
                        onChanged: (v) =>
                            setState(() => _selectedSubject = v!),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<int>(
                        value: _selectedMinutes,
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: const Color(0xFFF0FAF4),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide.none,
                          ),
                          contentPadding:
                              const EdgeInsets.symmetric(
                                  horizontal: 12, vertical: 8),
                        ),
                        items: [10, 25, 45]
                            .map((m) => DropdownMenuItem(
                                value: m,
                                child: Text('$m min',
                                    style: const TextStyle(
                                        fontSize: 13))))
                            .toList(),
                        onChanged: (v) =>
                            setState(() => _selectedMinutes = v!),
                      ),
                    ),
                  ]),
                ]),
              ),

              // Summary bar
              Container(
                color: const Color(0xFFD8F3DC),
                padding: const EdgeInsets.symmetric(
                    horizontal: 20, vertical: 10),
                child: Row(children: [
                  Text(
                    '${state.pendingTasks.length} pending · ${state.completedTasks.length} done',
                    style: const TextStyle(
                        color: Color(0xFF2D6A4F),
                        fontWeight: FontWeight.w600,
                        fontSize: 13),
                  ),
                  const Spacer(),
                  if (state.completedTasks.isNotEmpty)
                    Text(
                      '+${state.completedTasks.fold(0, (s, t) => s + t.coinsEarned)} 🪙',
                      style: const TextStyle(
                          color: Color(0xFF7A5C00),
                          fontWeight: FontWeight.w800,
                          fontSize: 13),
                    ),
                ]),
              ),

              // Task list
              Expanded(
                child: state.tasks.isEmpty
                    ? Center(
                        child: Text(
                          'No tasks yet!\nAdd one above or use AI Breakdown 🤖',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: Colors.grey.shade500,
                              fontSize: 14),
                        ),
                      )
                    : ListView.separated(
                        padding: EdgeInsets.all(size.width * 0.04),
                        itemCount: state.tasks.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: 10),
                        itemBuilder: (ctx, i) {
                          final task = state.tasks[i];
                          return _TaskCard(
                            task: task,
                            onStart: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => TimerScreen(
                                    preselectedTask: task),
                              ),
                            ),
                            onComplete: () => context
                                .read<DemoState>()
                                .completeTask(task.id),
                          );
                        },
                      ),
              ),
            ]),

            // ── Tab 2: AI Breakdown ──────────────────────────────────
            SingleChildScrollView(
              padding: EdgeInsets.all(size.width * 0.05),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFF6C63FF),
                          Color(0xFF9C88FF)
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('✨ AI Task Breakdown',
                            style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w800)),
                        const SizedBox(height: 6),
                        Text(
                          'Type one big task and I\'ll break it into small sessions.',
                          style: TextStyle(
                              color: Colors.white.withOpacity(0.85),
                              fontSize: 13),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: _taskCtrl,
                          style:
                              const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            hintText:
                                'e.g. "Prepare for biology exam"',
                            hintStyle: TextStyle(
                                color: Colors.white.withOpacity(0.5),
                                fontSize: 13),
                            filled: true,
                            fillColor:
                                Colors.white.withOpacity(0.12),
                            border: OutlineInputBorder(
                              borderRadius:
                                  BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                            contentPadding:
                                const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 14),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor:
                                  const Color(0xFF6C63FF),
                              padding: const EdgeInsets.symmetric(
                                  vertical: 14),
                              shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(12)),
                            ),
                            onPressed: _aiLoading
                                ? null
                                : () =>
                                    _aiBreakdown(_taskCtrl.text),
                            child: _aiLoading
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child:
                                        CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color:
                                                Color(0xFF6C63FF)))
                                : const Text('Break it down! ✨',
                                    style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 15)),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  const Text('Quick examples:',
                      style: TextStyle(
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF1B4332),
                          fontSize: 15)),
                  const SizedBox(height: 12),
                  ...[
                    'Write my history essay',
                    'Study for math exam',
                    'Finish biology project',
                  ].map((example) => GestureDetector(
                        onTap: () {
                          _taskCtrl.text = example;
                          setState(() {});
                        },
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius:
                                BorderRadius.circular(12),
                            border: Border.all(
                                color: const Color(0xFF52B788)
                                    .withOpacity(0.3)),
                          ),
                          child: Row(children: [
                            const Text('💡',
                                style: TextStyle(fontSize: 16)),
                            const SizedBox(width: 10),
                            Text(example,
                                style: const TextStyle(
                                    color: Color(0xFF1B4332),
                                    fontSize: 14)),
                            const Spacer(),
                            const Icon(Icons.arrow_forward_ios,
                                size: 14, color: Colors.grey),
                          ]),
                        ),
                      )),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TaskCard extends StatelessWidget {
  final FocusTask task;
  final VoidCallback onStart;
  final VoidCallback onComplete;
  const _TaskCard(
      {required this.task,
      required this.onStart,
      required this.onComplete});

  Color get _subjectColor {
    switch (task.subject) {
      case 'Math':      return const Color(0xFF6C63FF);
      case 'Biology':   return const Color(0xFF52B788);
      case 'English':   return const Color(0xFFFF6B6B);
      case 'Physics':   return const Color(0xFF4ECDC4);
      case 'History':   return const Color(0xFFFFD166);
      case 'Chemistry': return const Color(0xFFFF9F43);
      default:          return const Color(0xFF95D5B2);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: task.completed
            ? const Color(0xFFF0FAF4)
            : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: task.completed
              ? const Color(0xFF52B788).withOpacity(0.4)
              : Colors.grey.shade200,
        ),
        boxShadow: [
          if (!task.completed)
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 6,
              offset: const Offset(0, 2),
            )
        ],
      ),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        leading: GestureDetector(
          onTap: task.completed ? null : onComplete,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: task.completed
                  ? const Color(0xFF52B788)
                  : Colors.transparent,
              shape: BoxShape.circle,
              border: Border.all(
                color: task.completed
                    ? const Color(0xFF52B788)
                    : Colors.grey.shade400,
                width: 2,
              ),
            ),
            child: task.completed
                ? const Icon(Icons.check,
                    color: Colors.white, size: 16)
                : null,
          ),
        ),
        title: Text(
          task.title,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 14,
            color: task.completed
                ? Colors.grey
                : const Color(0xFF1B4332),
            decoration: task.completed
                ? TextDecoration.lineThrough
                : null,
          ),
        ),
        subtitle: Row(children: [
          Container(
            margin: const EdgeInsets.only(top: 4),
            padding: const EdgeInsets.symmetric(
                horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: _subjectColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(task.subject,
                style: TextStyle(
                    fontSize: 11,
                    color: _subjectColor,
                    fontWeight: FontWeight.w700)),
          ),
          const SizedBox(width: 8),
          Text('${task.durationMinutes} min',
              style: TextStyle(
                  fontSize: 11, color: Colors.grey.shade500)),
          if (task.completed && task.coinsEarned > 0) ...[
            const SizedBox(width: 6),
            Text('+${task.coinsEarned} 🪙',
                style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF7A5C00),
                    fontWeight: FontWeight.w700)),
          ],
        ]),
        trailing: task.completed
            ? null
            : ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2D6A4F),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 6),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
                onPressed: onStart,
                child: const Text('Start',
                    style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 12)),
              ),
      ),
    );
  }
}