import 'package:flutter/material.dart';
import '../models/chat_message.dart';
import 'modern_message_bubble.dart';

class ModernChatLayout extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final String statusText;
  final List<ChatMessage> messages;
  final TextEditingController controller;
  final String hintText;
  final VoidCallback onSend;
  final String bannerText;
  final Widget? topAction;

  const ModernChatLayout({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.statusText,
    required this.messages,
    required this.controller,
    required this.hintText,
    required this.onSend,
    required this.bannerText,
    this.topAction,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FBF6),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8FBF6),
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF123524)),
        title: Row(
          children: [
            CircleAvatar(
              backgroundColor: const Color(0xFFDDEED8),
              child: Icon(icon, color: const Color(0xFF0F5132)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Color(0xFF123524),
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  Text(
                    statusText,
                    style: const TextStyle(
                      color: Color(0xFF567262),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            margin: const EdgeInsets.fromLTRB(16, 4, 16, 10),
            padding: const EdgeInsets.all(13),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF4E4),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              bannerText,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF123524),
                height: 1.4,
              ),
            ),
          ),
          if (topAction != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: SizedBox(width: double.infinity, child: topAction!),
            ),
          Expanded(
            child: messages.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'No messages yet.',
                        style: TextStyle(
                          color: Color(0xFF567262),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    itemCount: messages.length,
                    itemBuilder: (context, index) =>
                        ModernMessageBubble(message: messages[index]),
                  ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
            decoration: const BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Color(0x11000000),
                  blurRadius: 10,
                  offset: Offset(0, -3),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: controller,
                    minLines: 1,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText: hintText,
                      filled: true,
                      fillColor: const Color(0xFFF8FBF6),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(22),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                CircleAvatar(
                  radius: 24,
                  backgroundColor: const Color(0xFF0F5132),
                  child: IconButton(
                    onPressed: onSend,
                    icon: const Icon(
                      Icons.send_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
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
