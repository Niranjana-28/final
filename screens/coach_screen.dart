import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:http/http.dart' as http;
import '../models/demo_state.dart';
import '../widgets/coin_display.dart';
import '../constants.dart';

class CoachScreen extends StatefulWidget {
  const CoachScreen({super.key});

  @override
  State<CoachScreen> createState() => _CoachScreenState();
}

class _CoachScreenState extends State<CoachScreen> {
  final _msgCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  final List<_ChatMsg> _messages = [];
  bool _loading = false;

  final List<String> _suggestions = [
    "I can't get started today 😔",
    "Break down my biology exam prep",
    "I keep getting distracted",
    "How am I doing this week?",
    "Give me a study plan for tomorrow",
  ];

  @override
  void initState() {
    super.initState();
    final state = context.read<DemoState>();
    _messages.add(_ChatMsg(
      role: 'assistant',
      text:
          "Hey! 🌿 I'm your Focus Coach.\n\nI can see your garden is growing — you're on a ${state.streak} day streak and have earned ${state.coins} coins!\n\nWhat's on your mind today? I can help you break down tasks, plan your sessions, or just give you a nudge to get started. 💪",
    ));
  }

  @override
  void dispose() {
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _send(String text) async {
    if (text.trim().isEmpty) return;
    final state = context.read<DemoState>();

    setState(() {
      _messages.add(_ChatMsg(role: 'user', text: text));
      _loading = true;
      _msgCtrl.clear();
    });

    _scrollToBottom();

    final contextStr = '''
User Focus Grove stats:
- Coins: ${state.coins}
- Streak: ${state.streak} days
- Total sessions: ${state.totalSessions}
- Total focus minutes: ${state.totalFocusMinutes}
- Plants owned: ${state.ownedPlants.length}
- Pending tasks: ${state.pendingTasks.map((t) => "${t.title} (${t.durationMinutes} min, ${t.subject})").join(", ")}
- Completed today: ${state.completedTasks.map((t) => t.title).join(", ")}
- Recent sessions: ${state.sessions.take(3).map((s) => "${s.taskTitle} - ${s.minutes} min").join(", ")}
''';

    final systemPrompt = '''You are a warm encouraging AI focus coach inside Focus Grove — a gamified productivity app for people with ADHD.

Your personality:
- Warm supportive never judgmental
- Short responses 3-5 sentences max unless breaking down tasks
- Use emojis naturally but not excessively
- Reference the user actual stats to make it personal
- When breaking down tasks format them clearly with duration and subject
- For task breakdowns output JSON at the end wrapped in <tasks></tasks> tags like:
  <tasks>[{"title": "task name", "subject": "Math", "minutes": 25}]</tasks>
- Always end with something encouraging

User context:
$contextStr''';

    try {
      final response = await http.post(
        Uri.parse(
          'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=$geminiApiKey',
        ),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'system_instruction': {
            'parts': [
              {'text': systemPrompt}
            ]
          },
          'contents': [
            ..._messages
                .where((m) => m.role == 'user')
                .map((m) => {
                      'role': 'user',
                      'parts': [
                        {'text': m.text}
                      ]
                    }),
            {
              'role': 'user',
              'parts': [
                {'text': text}
              ]
            }
          ],
          'generationConfig': {
            'maxOutputTokens': 1000,
            'temperature': 0.7,
          },
        }),
      );

      final data = jsonDecode(response.body);
      final fullText = data['candidates'][0]['content']['parts'][0]
              ['text'] as String? ??
          'Sorry try again!';

      String displayText = fullText;
      List<Map<String, dynamic>> extractedTasks = [];

      if (fullText.contains('<tasks>')) {
        final taskJson = fullText
            .split('<tasks>')[1]
            .split('</tasks>')[0]
            .trim();
        displayText = fullText
            .replaceAll(
                RegExp(r'<tasks>.*?</tasks>', dotAll: true), '')
            .trim();
        try {
          final decoded = jsonDecode(taskJson) as List;
          extractedTasks = decoded
              .map((e) => Map<String, dynamic>.from(e as Map))
              .toList();
        } catch (_) {}
      }

      setState(() {
        _messages.add(_ChatMsg(
          role: 'assistant',
          text: displayText,
          tasks: extractedTasks,
        ));
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _messages.add(_ChatMsg(
          role: 'assistant',
          text:
              "I'm having trouble connecting right now. But I believe in you — pick one small task and just start! 🌱",
        ));
        _loading = false;
      });
    }

    _scrollToBottom();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _addTasksToPlanner(List<Map<String, dynamic>> tasks) {
    context.read<DemoState>().addAiTasks(tasks);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text('${tasks.length} tasks added to planner! 📋'),
      backgroundColor: const Color(0xFF2D6A4F),
      behavior: SnackBarBehavior.floating,
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF6C63FF),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Row(children: [
          Text('🤖', style: TextStyle(fontSize: 22)),
          SizedBox(width: 8),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('AI Focus Coach',
                style: TextStyle(
                    fontWeight: FontWeight.w800, fontSize: 18)),
            Text('Powered by Gemini',
                style:
                    TextStyle(fontSize: 11, color: Colors.white70)),
          ]),
        ]),
        actions: const [CoinDisplay()],
      ),
      body: SafeArea(
        child: Column(children: [
          // Messages
          Expanded(
            child: ListView.builder(
              controller: _scrollCtrl,
              padding: EdgeInsets.all(size.width * 0.04),
              itemCount: _messages.length + (_loading ? 1 : 0),
              itemBuilder: (ctx, i) {
                if (i == _messages.length) {
                  return _TypingIndicator();
                }
                return _MessageBubble(
                  msg: _messages[i],
                  onAddTasks: _addTasksToPlanner,
                );
              },
            ),
          ),

          // Suggestions
          if (_messages.length <= 2)
            SizedBox(
              height: 46,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.symmetric(
                    horizontal: size.width * 0.04),
                itemCount: _suggestions.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(width: 8),
                itemBuilder: (_, i) => GestureDetector(
                  onTap: () => _send(_suggestions[i]),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF6C63FF).withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                          color: const Color(0xFF6C63FF)
                              .withOpacity(0.4)),
                    ),
                    child: Text(
                      _suggestions[i],
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 12),
                    ),
                  ),
                ),
              ),
            ),

          const SizedBox(height: 8),

          // Input bar
          Container(
            color: const Color(0xFF16213E),
            padding: EdgeInsets.fromLTRB(
                size.width * 0.04,
                10,
                size.width * 0.04,
                size.width * 0.04),
            child: Row(children: [
              Expanded(
                child: TextField(
                  controller: _msgCtrl,
                  style: const TextStyle(color: Colors.white),
                  decoration: InputDecoration(
                    hintText: 'Ask your coach anything...',
                    hintStyle: TextStyle(
                        color: Colors.white.withOpacity(0.4),
                        fontSize: 14),
                    filled: true,
                    fillColor: Colors.white.withOpacity(0.08),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 12),
                  ),
                  onSubmitted: _send,
                  textInputAction: TextInputAction.send,
                ),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: () => _send(_msgCtrl.text),
                child: Container(
                  width: size.width * 0.12,
                  height: size.width * 0.12,
                  decoration: BoxDecoration(
                    color: const Color(0xFF6C63FF),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                          color: const Color(0xFF6C63FF)
                              .withOpacity(0.4),
                          blurRadius: 10)
                    ],
                  ),
                  child: const Icon(Icons.send_rounded,
                      color: Colors.white, size: 20),
                ),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _ChatMsg {
  final String role;
  final String text;
  final List<Map<String, dynamic>> tasks;
  _ChatMsg(
      {required this.role, required this.text, this.tasks = const []});
}

class _MessageBubble extends StatelessWidget {
  final _ChatMsg msg;
  final Function(List<Map<String, dynamic>>) onAddTasks;
  const _MessageBubble(
      {required this.msg, required this.onAddTasks});

  @override
  Widget build(BuildContext context) {
    final isUser = msg.role == 'user';
    final size = MediaQuery.of(context).size;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        mainAxisAlignment: isUser
            ? MainAxisAlignment.end
            : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser) ...[
            Container(
              width: 32,
              height: 32,
              decoration: const BoxDecoration(
                color: Color(0xFF6C63FF),
                shape: BoxShape.circle,
              ),
              child: const Center(
                  child:
                      Text('🤖', style: TextStyle(fontSize: 16))),
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment: isUser
                  ? CrossAxisAlignment.end
                  : CrossAxisAlignment.start,
              children: [
                Container(
                  constraints:
                      BoxConstraints(maxWidth: size.width * 0.75),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: isUser
                        ? const Color(0xFF6C63FF)
                        : const Color(0xFF16213E),
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(18),
                      topRight: const Radius.circular(18),
                      bottomLeft:
                          Radius.circular(isUser ? 18 : 4),
                      bottomRight:
                          Radius.circular(isUser ? 4 : 18),
                    ),
                    border: isUser
                        ? null
                        : Border.all(
                            color: Colors.white.withOpacity(0.08)),
                  ),
                  child: Text(
                    msg.text,
                    style: TextStyle(
                      color: isUser
                          ? Colors.white
                          : Colors.white.withOpacity(0.9),
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                ),
                if (msg.tasks.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Container(
                    constraints:
                        BoxConstraints(maxWidth: size.width * 0.75),
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F3460),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                          color: const Color(0xFF6C63FF)
                              .withOpacity(0.4)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('📋 Suggested sessions:',
                            style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                                fontWeight: FontWeight.w700)),
                        const SizedBox(height: 8),
                        ...msg.tasks.map((t) => Padding(
                              padding:
                                  const EdgeInsets.only(bottom: 6),
                              child: Row(children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 3),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF6C63FF)
                                        .withOpacity(0.3),
                                    borderRadius:
                                        BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                      '${t['minutes']} min',
                                      style: const TextStyle(
                                          color: Colors.white70,
                                          fontSize: 11)),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    t['title'] as String,
                                    style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 13),
                                  ),
                                ),
                              ]),
                            )),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  const Color(0xFF6C63FF),
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(
                                  vertical: 10),
                              shape: RoundedRectangleBorder(
                                  borderRadius:
                                      BorderRadius.circular(10)),
                            ),
                            onPressed: () =>
                                onAddTasks(msg.tasks),
                            child: const Text(
                                'Add all to Planner ✓',
                                style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (isUser) const SizedBox(width: 8),
        ],
      ),
    );
  }
}

class _TypingIndicator extends StatefulWidget {
  @override
  State<_TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<_TypingIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(children: [
      Container(
        width: 32,
        height: 32,
        decoration: const BoxDecoration(
          color: Color(0xFF6C63FF),
          shape: BoxShape.circle,
        ),
        child: const Center(
            child: Text('🤖', style: TextStyle(fontSize: 16))),
      ),
      const SizedBox(width: 8),
      Container(
        padding: const EdgeInsets.symmetric(
            horizontal: 18, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFF16213E),
          borderRadius: BorderRadius.circular(18),
          border:
              Border.all(color: Colors.white.withOpacity(0.08)),
        ),
        child: AnimatedBuilder(
          animation: _ctrl,
          builder: (_, __) => Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(
              3,
              (i) => Container(
                margin:
                    const EdgeInsets.symmetric(horizontal: 3),
                width: 7,
                height: 7,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.3 +
                      (_ctrl.value *
                          0.7 *
                          (i == 1 ? 1 : 0.5))),
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ),
      ),
    ]);
  }
}