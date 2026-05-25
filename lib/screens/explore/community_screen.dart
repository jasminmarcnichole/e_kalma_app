import 'package:flutter/material.dart';

import '../../models/community_post.dart';
import '../../services/local_app_storage.dart';
import '../../theme/app_theme.dart';
import '../chat/counselor_directory_screen.dart';

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  final TextEditingController postController = TextEditingController();
  final List<CommunityPost> posts = [];

  String selectedMood = 'Okay';

  static const moods = ['Awful', 'Sad', 'Okay', 'Good', 'Great'];

  @override
  void initState() {
    super.initState();
    loadPosts();
  }

  @override
  void dispose() {
    postController.dispose();
    super.dispose();
  }

  Future<void> loadPosts() async {
    final savedPosts = await LocalAppStorage.loadCommunityPosts();
    if (!mounted) return;
    setState(() => posts.addAll(savedPosts));
  }

  String emoji(String mood) {
    return switch (mood) {
      'Awful' => '\u{2639}',
      'Sad' => '\u{1F641}',
      'Okay' => '\u{1F610}',
      'Good' => '\u{1F642}',
      'Great' => '\u{1F604}',
      _ => '\u{1F642}',
    };
  }

  String timeAgo(DateTime time) {
    final difference = DateTime.now().difference(time);
    if (difference.inMinutes < 1) return 'Just now';
    if (difference.inMinutes < 60) return '${difference.inMinutes} mins ago';
    if (difference.inHours < 24) return '${difference.inHours} hrs ago';
    return '${difference.inDays} days ago';
  }

  Future<void> persistPosts() => LocalAppStorage.saveCommunityPosts(posts);

  Future<void> addPost() async {
    final text = postController.text.trim();

    if (text.length < 5 || text.length > 180) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please write a respectful post between 5 and 180 characters.',
          ),
        ),
      );
      return;
    }

    setState(() {
      posts.insert(
        0,
        CommunityPost(
          author: 'Anonymous Student',
          mood: selectedMood,
          message: text,
          time: DateTime.now(),
        ),
      );
    });
    await persistPosts();

    postController.clear();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Your anonymous post was shared.')),
    );
  }

  Future<void> addSupport(int index) async {
    setState(() => posts[index].supportCount++);
    await persistPosts();
  }

  Future<void> addMeToo(int index) async {
    setState(() => posts[index].meTooCount++);
    await persistPosts();
  }

  void openCounselorDirectory() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CounselorDirectoryScreen()),
    );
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
          'Safe Community',
          style: TextStyle(
            color: Color(0xFF123524),
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFFEAF4E4),
              borderRadius: BorderRadius.circular(22),
            ),
            child: const Text(
              'Share gentle check-ins anonymously. Keep posts kind and supportive.',
              style: TextStyle(
                color: Color(0xFF123524),
                height: 1.5,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: openCounselorDirectory,
              icon: const Icon(Icons.support_agent_outlined),
              label: const Text(
                'Talk with a Counselor',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF0F5132),
                side: const BorderSide(color: Color(0xFF0F5132)),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(22),
              boxShadow: AppTheme.elevatedShadow(alpha: 0.04),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Share a check-in',
                  style: TextStyle(
                    color: Color(0xFF123524),
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: moods.map((mood) {
                    final isSelected = selectedMood == mood;

                    return ChoiceChip(
                      label: Text('${emoji(mood)} $mood'),
                      selected: isSelected,
                      selectedColor: const Color(0xFF9CAF62),
                      backgroundColor: const Color(0xFFF8FBF6),
                      labelStyle: TextStyle(
                        color: isSelected
                            ? Colors.white
                            : const Color(0xFF123524),
                        fontWeight: FontWeight.bold,
                      ),
                      onSelected: (_) => setState(() => selectedMood = mood),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: postController,
                  maxLines: 3,
                  maxLength: 180,
                  decoration: InputDecoration(
                    hintText: 'Write a short, respectful check-in.',
                    filled: true,
                    fillColor: const Color(0xFFF8FBF6),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: addPost,
                    icon: const Icon(Icons.send_outlined),
                    label: const Text(
                      'Share Anonymously',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0F5132),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'Community Feed',
            style: TextStyle(
              color: Color(0xFF123524),
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 14),
          if (posts.isEmpty)
            const _EmptyCommunityFeed()
          else
            ...List.generate(posts.length, (index) {
              final post = posts[index];

              return _CommunityPostCard(
                post: post,
                emoji: emoji(post.mood),
                timeAgo: timeAgo(post.time),
                onSupport: () => addSupport(index),
                onMeToo: () => addMeToo(index),
              );
            }),
        ],
      ),
    );
  }
}

class _EmptyCommunityFeed extends StatelessWidget {
  const _EmptyCommunityFeed();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: const Text(
        'No community posts yet. The feed will show real check-ins shared on this device.',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: Color(0xFF567262),
          height: 1.4,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _CommunityPostCard extends StatelessWidget {
  final CommunityPost post;
  final String emoji;
  final String timeAgo;
  final VoidCallback onSupport;
  final VoidCallback onMeToo;

  const _CommunityPostCard({
    required this.post,
    required this.emoji,
    required this.timeAgo,
    required this.onSupport,
    required this.onMeToo,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: const Color(0xFFDDEED8),
                child: Text(emoji),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  post.author,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF123524),
                  ),
                ),
              ),
              Text(
                timeAgo,
                style: const TextStyle(color: Color(0xFF567262), fontSize: 11),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            post.message,
            style: const TextStyle(color: Color(0xFF123524), height: 1.5),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              TextButton.icon(
                onPressed: onSupport,
                icon: const Icon(Icons.favorite_border, size: 18),
                label: Text('Support ${post.supportCount}'),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF0F5132),
                ),
              ),
              const SizedBox(width: 8),
              TextButton.icon(
                onPressed: onMeToo,
                icon: const Icon(Icons.handshake_outlined, size: 18),
                label: Text('Me too ${post.meTooCount}'),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF0F5132),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
