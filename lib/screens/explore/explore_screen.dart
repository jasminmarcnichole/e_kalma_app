import 'package:flutter/material.dart';
import '../../models/mood_entry.dart';
import '../../models/wellness_profile.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_motion.dart';
import '../../widgets/app_header.dart';
import '../../widgets/explore_service_card.dart';
import '../chat/counselor_directory_screen.dart';
import '../chat/lau_chat_screen.dart';
import '../self_care/self_care_tools_screen.dart';
import '../student/favorites_screen.dart';
import '../student/mood_trigger_insights_screen.dart';
import '../student/smart_suggestions_screen.dart';
import '../student/student_timeline_screen.dart';
import '../student/wellness_plan_builder_screen.dart';
import '../student/wellness_calendar_screen.dart';
import '../student/wellness_goals_screen.dart';
import '../student/weekly_wellness_report_screen.dart';
import 'articles_screen.dart';
import 'assessments_screen.dart';
import 'community_screen.dart';
import 'crisis_contacts_screen.dart';
import 'guided_programs_screen.dart';
import 'journal_screen.dart';
import 'reminder_settings_screen.dart';
import 'safety_support_screen.dart';

class ExploreScreen extends StatelessWidget {
  final VoidCallback onJournalSaved;
  final VoidCallback onGoToMood;
  final String selectedMood;
  final List<MoodEntry> moodHistory;
  final WellnessProfile? wellnessProfile;

  const ExploreScreen({
    super.key,
    required this.onJournalSaved,
    required this.onGoToMood,
    required this.selectedMood,
    required this.moodHistory,
    this.wellnessProfile,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const AppFadeSlide(child: AppHeader()),
            const SizedBox(height: 24),
            const AppFadeSlide(
              delay: Duration(milliseconds: 50),
              child: Text(
                'Explore Services',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF123524),
                ),
              ),
            ),
            const SizedBox(height: 8),
            const AppFadeSlide(
              delay: Duration(milliseconds: 80),
              child: Text(
                'Choose a wellness service that can help you reflect, relax, and care for your mind.',
                style: TextStyle(color: Color(0xFF567262), height: 1.5),
              ),
            ),
            const SizedBox(height: 22),
            AppFadeSlide(
              delay: const Duration(milliseconds: 120),
              child: GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 14,
                mainAxisSpacing: 14,
                childAspectRatio: .95,
                children: [
                  ExploreServiceCard(
                    icon: Icons.psychology_alt_outlined,
                    title: 'Mood Insights',
                    description: 'Find triggers.',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            MoodTriggerInsightsScreen(moodHistory: moodHistory),
                      ),
                    ),
                  ),
                  ExploreServiceCard(
                    icon: Icons.route_outlined,
                    title: 'Wellness Plan',
                    description: 'Build your week.',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const WellnessPlanBuilderScreen(),
                      ),
                    ),
                  ),
                  ExploreServiceCard(
                    icon: Icons.favorite_border,
                    title: 'Search & Favorites',
                    description: 'Saved resources.',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const FavoritesScreen(),
                      ),
                    ),
                  ),
                  ExploreServiceCard(
                    icon: Icons.calendar_month_outlined,
                    title: 'Wellness Calendar',
                    description: 'Daily activity view.',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            WellnessCalendarScreen(moodHistory: moodHistory),
                      ),
                    ),
                  ),
                  ExploreServiceCard(
                    icon: Icons.timeline_outlined,
                    title: 'Student Timeline',
                    description: 'Your progress log.',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            StudentTimelineScreen(moodHistory: moodHistory),
                      ),
                    ),
                  ),
                  ExploreServiceCard(
                    icon: Icons.contact_emergency_outlined,
                    title: 'Crisis Contacts',
                    description: 'Trusted support.',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CrisisContactsScreen(),
                      ),
                    ),
                  ),
                  ExploreServiceCard(
                    icon: Icons.health_and_safety_outlined,
                    title: 'Safety Support',
                    description: 'Get help steps.',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const SafetySupportScreen(),
                      ),
                    ),
                  ),
                  ExploreServiceCard(
                    icon: Icons.mood,
                    title: 'Mood Tracking',
                    description: 'Track your feelings.',
                    onTap: onGoToMood,
                  ),
                  ExploreServiceCard(
                    icon: Icons.insights_outlined,
                    title: 'Weekly Report',
                    description: 'Review patterns.',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => WeeklyWellnessReportScreen(
                          moodHistory: moodHistory,
                          wellnessProfile: wellnessProfile,
                        ),
                      ),
                    ),
                  ),
                  ExploreServiceCard(
                    icon: Icons.route_outlined,
                    title: 'Guided Programs',
                    description: 'Follow mini plans.',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const GuidedProgramsScreen(),
                      ),
                    ),
                  ),
                  ExploreServiceCard(
                    icon: Icons.flag_outlined,
                    title: 'Wellness Goals',
                    description: 'Track progress.',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const WellnessGoalsScreen(),
                      ),
                    ),
                  ),
                  ExploreServiceCard(
                    icon: Icons.auto_awesome,
                    title: 'Smart Suggestions',
                    description: 'Personal next steps.',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SmartSuggestionsScreen(
                          moodHistory: moodHistory,
                          wellnessProfile: wellnessProfile,
                        ),
                      ),
                    ),
                  ),
                  ExploreServiceCard(
                    icon: Icons.article_outlined,
                    title: 'Articles',
                    description: 'Read wellness guides.',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ArticlesScreen()),
                    ),
                  ),
                  ExploreServiceCard(
                    icon: Icons.fact_check_outlined,
                    title: 'Assessments',
                    description: 'Take self-check tests.',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const AssessmentsScreen(),
                      ),
                    ),
                  ),
                  ExploreServiceCard(
                    icon: Icons.edit_note,
                    title: 'Guided Journal',
                    description: 'Write reflections.',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => JournalScreen(
                          onJournalSaved: onJournalSaved,
                          currentMood: selectedMood,
                        ),
                      ),
                    ),
                  ),
                  ExploreServiceCard(
                    icon: Icons.self_improvement,
                    title: 'Self-Care Tools',
                    description: 'Interactive activities.',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const SelfCareToolsScreen(),
                      ),
                    ),
                  ),
                  ExploreServiceCard(
                    icon: Icons.support_agent,
                    title: 'Talk with Lau',
                    description: 'AI emotional support.',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const LauChatScreen()),
                    ),
                  ),
                  ExploreServiceCard(
                    icon: Icons.groups,
                    title: 'Community',
                    description: 'Anonymous sharing.',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CommunityScreen(),
                      ),
                    ),
                  ),
                  ExploreServiceCard(
                    icon: Icons.notifications_active_outlined,
                    title: 'Reminders',
                    description: 'Gentle reminders.',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ReminderSettingsScreen(),
                      ),
                    ),
                  ),
                  ExploreServiceCard(
                    icon: Icons.local_hospital_outlined,
                    title: 'Counselors',
                    description: 'Talk with counselors.',
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const CounselorDirectoryScreen(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            AppFadeSlide(
              delay: const Duration(milliseconds: 180),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF4E4),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: AppColors.line),
                ),
                child: const Text(
                  'Take things slowly and choose what feels helpful today.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF123524),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
