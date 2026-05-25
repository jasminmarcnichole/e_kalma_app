import 'package:flutter/material.dart';
import '../../models/mood_entry.dart';
import '../../models/wellness_profile.dart';
import '../../services/local_app_storage.dart';
import '../../theme/app_theme.dart';
import '../explore/explore_screen.dart';
import '../mood/mood_tracking_screen.dart';
import 'app_walkthrough_screen.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'rewards_screen.dart';

class MainNavigation extends StatefulWidget {
  final VoidCallback onLogout;
  final WellnessProfile? wellnessProfile;

  const MainNavigation({
    super.key,
    required this.onLogout,
    this.wellnessProfile,
  });

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int selectedIndex = 0;
  int previousIndex = 0;
  int calmCoins = 0;
  String selectedMood = '';
  WellnessProfile? activeWellnessProfile;

  final List<MoodEntry> moodHistory = [];

  @override
  void initState() {
    super.initState();
    activeWellnessProfile = widget.wellnessProfile;
    loadLocalState();
    WidgetsBinding.instance.addPostFrameCallback((_) => maybeShowWalkthrough());
  }

  Future<void> maybeShowWalkthrough() async {
    final seenWalkthrough = await LocalAppStorage.hasSeenAppWalkthrough();
    if (!mounted || seenWalkthrough) return;
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AppWalkthroughScreen()),
    );
  }

  Future<void> loadLocalState() async {
    final savedCoins = await LocalAppStorage.loadCalmCoins();
    final savedMood = await LocalAppStorage.loadSelectedMood();
    final savedHistory = await LocalAppStorage.loadMoodHistory();
    final savedProfile = await LocalAppStorage.loadWellnessProfile();

    if (!mounted) return;

    setState(() {
      if (savedCoins != null) calmCoins = savedCoins;
      if (savedMood != null) selectedMood = savedMood;
      if (savedProfile != null) activeWellnessProfile = savedProfile;
      if (savedHistory != null) {
        moodHistory
          ..clear()
          ..addAll(savedHistory);
      }
    });
  }

  Future<void> persistProgress() async {
    await LocalAppStorage.saveCalmCoins(calmCoins);
    await LocalAppStorage.saveSelectedMood(selectedMood);
    await LocalAppStorage.saveMoodHistory(moodHistory);
  }

  Map<String, Object> getMoodData(String mood) => switch (mood) {
    'Awful' => {'emoji': '\u{1F61E}', 'score': 1},
    'Sad' => {'emoji': '\u{1F614}', 'score': 2},
    'Okay' => {'emoji': '\u{1F610}', 'score': 3},
    'Great' => {'emoji': '\u{1F60A}', 'score': 5},
    _ => {'emoji': '\u{1F642}', 'score': 4},
  };

  bool saveMoodCheckIn(
    String mood, {
    String note = '',
    List<String> tags = const [],
  }) {
    final today = DateTime.now();
    final i = moodHistory.indexWhere(
      (e) =>
          e.date.year == today.year &&
          e.date.month == today.month &&
          e.date.day == today.day,
    );
    final data = getMoodData(mood);
    bool earned = false;

    setState(() {
      selectedMood = mood;
      final entry = MoodEntry(
        mood: mood,
        emoji: data['emoji'].toString(),
        score: data['score'] as int,
        note: note.isEmpty ? 'No note added.' : note,
        tags: tags,
        date: today,
      );

      if (i >= 0) {
        moodHistory[i] = entry;
      } else {
        moodHistory.add(entry);
        calmCoins += 10;
        earned = true;
      }
    });

    persistProgress();
    return earned;
  }

  void addCoins(int coins) {
    setState(() => calmCoins += coins);
    LocalAppStorage.saveCalmCoins(calmCoins);
  }

  bool spendCoins(int coins) {
    if (calmCoins < coins) return false;
    setState(() => calmCoins -= coins);
    LocalAppStorage.saveCalmCoins(calmCoins);
    return true;
  }

  void selectPage(int index) {
    if (index == selectedIndex) return;
    setState(() {
      previousIndex = selectedIndex;
      selectedIndex = index;
    });
  }

  void goToMood() => selectPage(1);
  void goToExplore() => selectPage(2);

  void updateWellnessProfile(WellnessProfile profile) {
    setState(() => activeWellnessProfile = profile);
    LocalAppStorage.saveWellnessProfile(profile);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(
        calmCoins: calmCoins,
        selectedMood: selectedMood,
        onMoodSelected: saveMoodCheckIn,
        wellnessProfile: activeWellnessProfile,
        onGoToExplore: goToExplore,
        moodHistory: moodHistory,
        onEarnCoins: addCoins,
      ),
      MoodTrackingScreen(
        selectedMood: selectedMood,
        moodHistory: moodHistory,
        onMoodSaved: saveMoodCheckIn,
      ),
      ExploreScreen(
        onJournalSaved: () => addCoins(20),
        onGoToMood: goToMood,
        selectedMood: selectedMood,
        moodHistory: moodHistory,
        wellnessProfile: activeWellnessProfile,
      ),
      RewardsScreen(calmCoins: calmCoins, onRedeemCoins: spendCoins),
      ProfileScreen(
        onLogout: widget.onLogout,
        wellnessProfile: activeWellnessProfile,
        onProfileUpdated: updateWellnessProfile,
        calmCoins: calmCoins,
        moodHistory: moodHistory,
      ),
    ];
    final isForward = selectedIndex >= previousIndex;

    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 320),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) {
          final slide = Tween<Offset>(
            begin: Offset(isForward ? 0.04 : -0.04, 0),
            end: Offset.zero,
          ).chain(CurveTween(curve: Curves.easeOutCubic)).animate(animation);

          return FadeTransition(
            opacity: animation,
            child: SlideTransition(position: slide, child: child),
          );
        },
        child: KeyedSubtree(
          key: ValueKey<int>(selectedIndex),
          child: pages[selectedIndex],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(14, 0, 14, 12),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: AppColors.line),
            boxShadow: AppTheme.elevatedShadow(alpha: 0.08),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: NavigationBar(
              selectedIndex: selectedIndex,
              onDestinationSelected: selectPage,
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Icon(Icons.mood_outlined),
                  selectedIcon: Icon(Icons.mood),
                  label: 'Mood',
                ),
                NavigationDestination(
                  icon: Icon(Icons.explore_outlined),
                  selectedIcon: Icon(Icons.explore),
                  label: 'Explore',
                ),
                NavigationDestination(
                  icon: Icon(Icons.card_giftcard_outlined),
                  selectedIcon: Icon(Icons.card_giftcard),
                  label: 'Rewards',
                ),
                NavigationDestination(
                  icon: Icon(Icons.person_outline),
                  selectedIcon: Icon(Icons.person),
                  label: 'Profile',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
