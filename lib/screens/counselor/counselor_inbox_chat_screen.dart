import 'package:flutter/material.dart';
import '../../models/chat_message.dart';
import '../../models/student_request.dart';
import '../../widgets/modern_chat_layout.dart';

class CounselorInboxChatScreen extends StatefulWidget {
  final StudentRequest request;
  const CounselorInboxChatScreen({super.key, required this.request});
  @override
  State<CounselorInboxChatScreen> createState() =>
      _CounselorInboxChatScreenState();
}

class _CounselorInboxChatScreenState extends State<CounselorInboxChatScreen> {
  final controller = TextEditingController();
  late final messages = [
    ChatMessage(
      text: widget.request.concern,
      isUser: false,
      senderName: widget.request.studentName,
      time: DateTime.now(),
    ),
  ];
  void send() {
    final t = controller.text.trim();
    if (t.isEmpty) return;
    setState(
      () => messages.add(
        ChatMessage(
          text: t,
          isUser: true,
          senderName: 'Counselor',
          time: DateTime.now(),
        ),
      ),
    );
    controller.clear();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ModernChatLayout(
    title: widget.request.studentName,
    subtitle: widget.request.status,
    icon: Icons.person_outline,
    statusText: widget.request.time,
    messages: messages,
    controller: controller,
    hintText: 'Reply as counselor...',
    onSend: send,
    bannerText:
        'Counselor view: respond kindly, professionally, and guide the student toward proper support.',
  );
}
