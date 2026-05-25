import 'package:flutter/material.dart';

import '../../models/chat_message.dart';
import '../../models/counselor_profile.dart';
import '../../widgets/modern_chat_layout.dart';
import 'counselor_booking_screen.dart';

class CounselorChatScreen extends StatefulWidget {
  final CounselorProfile counselor;

  const CounselorChatScreen({super.key, required this.counselor});

  @override
  State<CounselorChatScreen> createState() => _CounselorChatScreenState();
}

class _CounselorChatScreenState extends State<CounselorChatScreen> {
  final controller = TextEditingController();
  final messages = <ChatMessage>[];

  void send() {
    final text = controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      messages.add(
        ChatMessage(
          text: text,
          isUser: true,
          senderName: 'You',
          time: DateTime.now(),
        ),
      );
    });
    controller.clear();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Message saved locally. Book a session for formal review.',
        ),
      ),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ModernChatLayout(
      title: widget.counselor.name,
      subtitle: widget.counselor.specialty,
      icon: widget.counselor.icon,
      statusText: widget.counselor.isOnline
          ? 'Online now'
          : 'Currently offline',
      messages: messages,
      controller: controller,
      hintText: 'Message counselor...',
      onSend: send,
      bannerText:
          'This chat is for guidance support. For urgent help, contact a trusted adult or local emergency support immediately.',
      topAction: OutlinedButton.icon(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => CounselorBookingScreen(counselor: widget.counselor),
          ),
        ),
        icon: const Icon(Icons.calendar_month_outlined),
        label: const Text('Request Private Session'),
      ),
    );
  }
}
