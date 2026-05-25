import 'package:flutter/material.dart';

import '../../models/chat_message.dart';
import '../../widgets/modern_message_bubble.dart';
import '../explore/journal_screen.dart';
import '../explore/safety_support_screen.dart';
import '../self_care/self_care_tools_screen.dart';
import 'counselor_directory_screen.dart';

class LauChatScreen extends StatefulWidget {
  const LauChatScreen({super.key});

  @override
  State<LauChatScreen> createState() => _LauChatScreenState();
}

class _LauChatScreenState extends State<LauChatScreen> {
  final controller = TextEditingController();
  bool typing = false;
  final messages = [
    ChatMessage(
      text:
          "Hi, I'm Lau \u{1F33F} I can listen, suggest self-care tools, and help you reflect. How are you feeling today?",
      isUser: false,
      senderName: 'Lau',
      time: DateTime.now(),
    ),
  ];
  final quick = [
    'I feel stressed',
    'I feel sad',
    'I need to calm down',
    'Suggest an activity',
    'I want to journal',
  ];

  String reply(String text) {
    final normalizedText = text.toLowerCase();
    if (normalizedText.contains('stress') ||
        normalizedText.contains('anxious')) {
      return 'That sounds heavy. Try Grounding Exercise or Deep Breathing.';
    }
    if (normalizedText.contains('sad')) {
      return 'Thank you for sharing. A short journal entry or counselor support may help.';
    }
    if (normalizedText.contains('activity') ||
        normalizedText.contains('suggest')) {
      return 'You can try Deep Breathing, Grounding, Gratitude, Stretch, or Hydration Pause.';
    }
    return 'I hear you. Tell me more, or choose a self-care tool.';
  }

  void send([String? quickText]) {
    final text = quickText ?? controller.text.trim();
    if (text.isEmpty) {
      return;
    }

    setState(() {
      messages.add(
        ChatMessage(
          text: text,
          isUser: true,
          senderName: 'You',
          time: DateTime.now(),
        ),
      );
      typing = true;
    });
    controller.clear();

    Future.delayed(const Duration(milliseconds: 700), () {
      if (!mounted) {
        return;
      }

      setState(() {
        typing = false;
        messages.add(
          ChatMessage(
            text: reply(text),
            isUser: false,
            senderName: 'Lau',
            time: DateTime.now(),
          ),
        );
      });
    });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FBF6),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8FBF6),
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF123524)),
        title: const Text(
          'Lau - AI Emotional Support',
          style: TextStyle(
            color: Color(0xFF123524),
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const CounselorDirectoryScreen(),
              ),
            ),
            icon: const Icon(Icons.support_agent_outlined),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF4E4),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Text(
              'Lau gives gentle support, but it does not replace help from a counselor, trusted adult, or health professional.',
              style: TextStyle(fontSize: 12, color: Color(0xFF123524)),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const SafetySupportScreen(),
                      ),
                    ),
                    icon: const Icon(Icons.health_and_safety_outlined),
                    label: const Text('Safety'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const SelfCareToolsScreen(),
                      ),
                    ),
                    icon: const Icon(Icons.self_improvement),
                    label: const Text('Self-Care'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => JournalScreen(onJournalSaved: () {}),
                  ),
                ),
                icon: const Icon(Icons.edit_note),
                label: const Text('Journal'),
              ),
            ),
          ),
          SizedBox(
            height: 42,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: quick.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, index) => ActionChip(
                label: Text(quick[index]),
                onPressed: () => send(quick[index]),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: messages.length + (typing ? 1 : 0),
              itemBuilder: (_, index) {
                if (typing && index == messages.length) {
                  return const Text(
                    'Lau is typing...',
                    style: TextStyle(
                      color: Color(0xFF567262),
                      fontStyle: FontStyle.italic,
                    ),
                  );
                }
                return ModernMessageBubble(message: messages[index]);
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    decoration: InputDecoration(
                      hintText: 'Message Lau...',
                      filled: true,
                      fillColor: const Color(0xFFF8FBF6),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(22),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                CircleAvatar(
                  backgroundColor: const Color(0xFF0F5132),
                  child: IconButton(
                    onPressed: () => send(),
                    icon: const Icon(Icons.send, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
