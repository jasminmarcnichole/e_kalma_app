class ChatMessage {
  final String text;
  final bool isUser;
  final String senderName;
  final DateTime time;

  const ChatMessage({
    required this.text,
    required this.isUser,
    required this.senderName,
    required this.time,
  });
}
