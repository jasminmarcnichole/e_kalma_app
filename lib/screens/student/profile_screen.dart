import 'package:flutter/material.dart';

import '../../models/mood_entry.dart';
import '../../models/wellness_profile.dart';
import '../../services/app_settings_controller.dart';
import '../../widgets/app_logo.dart';
import '../explore/crisis_contacts_screen.dart';
import '../explore/reminder_settings_screen.dart';
import 'achievements_screen.dart';
import 'app_walkthrough_screen.dart';
import 'app_settings_screen.dart';
import 'data_export_screen.dart';
import 'deployment_readiness_screen.dart';
import 'diagnostics_screen.dart';
import 'edit_wellness_profile_screen.dart';
import 'favorites_screen.dart';
import 'legal_privacy_screen.dart';
import 'linked_accounts_screen.dart';
import 'mood_trigger_insights_screen.dart';
import 'payment_methods_screen.dart';
import 'profile_account_overview_screen.dart';
import 'student_timeline_screen.dart';
import 'subscription_billing_screen.dart';
import 'wellness_plan_builder_screen.dart';
import 'wellness_calendar_screen.dart';
import 'wellness_goals_screen.dart';
import 'weekly_wellness_report_screen.dart';

const _deepGreen = Color(0xFF123524);
const _pineGreen = Color(0xFF0F5132);
const _sage = Color(0xFF9CAF62);
const _softGreen = Color(0xFFEAF4E4);
const _mutedText = Color(0xFF567262);

class ProfileScreen extends StatelessWidget {
  final VoidCallback onLogout;
  final ValueChanged<WellnessProfile> onProfileUpdated;
  final WellnessProfile? wellnessProfile;
  final int calmCoins;
  final List<MoodEntry> moodHistory;

  const ProfileScreen({
    super.key,
    required this.onLogout,
    required this.onProfileUpdated,
    required this.calmCoins,
    required this.moodHistory,
    this.wellnessProfile,
  });

  String get displayName => wellnessProfile?.name ?? 'Student User';
  String get profileSubtitle {
    final goal = wellnessProfile != null && wellnessProfile!.goals.isNotEmpty
        ? wellnessProfile!.goals.first
        : 'Building healthy habits';
    return '$goal - Tomas Oppus, Southern Leyte';
  }

  void openAccountOverview(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProfileAccountOverviewScreen(
          wellnessProfile: wellnessProfile,
          onProfileUpdated: onProfileUpdated,
          calmCoins: calmCoins,
          moodHistory: moodHistory,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
        children: [
          ProfileTopBar(onMenuTap: () => openAccountOverview(context)),
          const SizedBox(height: 18),
          PremiumBanner(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const SubscriptionBillingScreen(),
              ),
            ),
          ),
          const SizedBox(height: 16),
          ValueListenableBuilder(
            valueListenable: AppSettingsController.notifier,
            builder: (context, settings, _) {
              return ProfileAccountCard(
                name: settings.privacyMode ? 'E-Kalma User' : displayName,
                subtitle: settings.privacyMode
                    ? 'Wellness details hidden'
                    : profileSubtitle,
                calmCoins: calmCoins,
                moodEntries: moodHistory.length,
                onTap: () => openAccountOverview(context),
              );
            },
          ),
          const SizedBox(height: 18),
          ProfileSection(
            children: [
              ProfileMenuTile(
                icon: Icons.psychology_alt_outlined,
                title: 'Mood Trigger Insights',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        MoodTriggerInsightsScreen(moodHistory: moodHistory),
                  ),
                ),
              ),
              ProfileMenuTile(
                icon: Icons.route_outlined,
                title: 'Wellness Plan Builder',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const WellnessPlanBuilderScreen(),
                  ),
                ),
              ),
              ProfileMenuTile(
                icon: Icons.favorite_border,
                title: 'Search & Favorites',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const FavoritesScreen()),
                ),
              ),
              ProfileMenuTile(
                icon: Icons.calendar_month_outlined,
                title: 'Wellness Calendar',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        WellnessCalendarScreen(moodHistory: moodHistory),
                  ),
                ),
              ),
              ProfileMenuTile(
                icon: Icons.timeline_outlined,
                title: 'Student Timeline',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        StudentTimelineScreen(moodHistory: moodHistory),
                  ),
                ),
              ),
              ProfileMenuTile(
                icon: Icons.contact_emergency_outlined,
                title: 'Crisis Contacts',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const CrisisContactsScreen(),
                  ),
                ),
              ),
              ProfileMenuTile(
                icon: Icons.manage_accounts_outlined,
                title: 'Edit Wellness Profile',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => EditWellnessProfileScreen(
                      profile: wellnessProfile,
                      onSaved: onProfileUpdated,
                    ),
                  ),
                ),
              ),
              ProfileMenuTile(
                icon: Icons.flag_outlined,
                title: 'Wellness Goals',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const WellnessGoalsScreen(),
                  ),
                ),
              ),
              ProfileMenuTile(
                icon: Icons.workspace_premium_outlined,
                title: 'My Badges',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AchievementsScreen(
                      calmCoins: calmCoins,
                      moodHistory: moodHistory,
                    ),
                  ),
                ),
              ),
              ProfileMenuTile(
                icon: Icons.insights_outlined,
                title: 'Weekly Wellness Report',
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
              ProfileMenuTile(
                icon: Icons.notifications_active_outlined,
                title: 'Daily Reminder',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ReminderSettingsScreen(),
                  ),
                ),
              ),
              ProfileMenuTile(
                icon: Icons.tune_outlined,
                title: 'Preferences',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AppSettingsScreen()),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ProfileSection(
            children: [
              ProfileMenuTile(
                icon: Icons.security_outlined,
                title: 'Account & Security',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AppSettingsScreen()),
                ),
              ),
              ProfileMenuTile(
                icon: Icons.privacy_tip_outlined,
                title: 'Legal & Privacy',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => LegalPrivacyScreen(
                      moodHistory: moodHistory,
                      wellnessProfile: wellnessProfile,
                    ),
                  ),
                ),
              ),
              ProfileMenuTile(
                icon: Icons.payment_outlined,
                title: 'Payment Methods',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const PaymentMethodsScreen(),
                  ),
                ),
              ),
              ProfileMenuTile(
                icon: Icons.receipt_long_outlined,
                title: 'Billing & Subscriptions',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const SubscriptionBillingScreen(),
                  ),
                ),
              ),
              ProfileMenuTile(
                icon: Icons.translate_outlined,
                title: 'Linked Accounts',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const LinkedAccountsScreen(),
                  ),
                ),
              ),
              ProfileMenuTile(
                icon: Icons.palette_outlined,
                title: 'App Appearance',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AppSettingsScreen()),
                ),
              ),
              ProfileMenuTile(
                icon: Icons.analytics_outlined,
                title: 'Data & Analytics',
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
              ProfileMenuTile(
                icon: Icons.bug_report_outlined,
                title: 'Diagnostics',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const DiagnosticsScreen()),
                ),
              ),
              ProfileMenuTile(
                icon: Icons.rocket_launch_outlined,
                title: 'Deployment Readiness',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const DeploymentReadinessScreen(),
                  ),
                ),
              ),
              ProfileMenuTile(
                icon: Icons.tips_and_updates_outlined,
                title: 'App Walkthrough',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const AppWalkthroughScreen(),
                  ),
                ),
              ),
              ProfileMenuTile(
                icon: Icons.ios_share_outlined,
                title: 'Export / Import Local Data',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => DataExportScreen(
                      moodHistory: moodHistory,
                      wellnessProfile: wellnessProfile,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: onLogout,
            icon: const Icon(Icons.logout),
            label: const Text('Logout'),
            style: OutlinedButton.styleFrom(
              foregroundColor: _pineGreen,
              side: const BorderSide(color: Color(0xFFD7E6CE)),
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              textStyle: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileTopBar extends StatelessWidget {
  final VoidCallback onMenuTap;

  const ProfileTopBar({super.key, required this.onMenuTap});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          height: 34,
          width: 34,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          clipBehavior: Clip.antiAlias,
          child: Image.asset(
            appLogoAsset,
            fit: BoxFit.cover,
            alignment: Alignment.centerLeft,
          ),
        ),
        const Expanded(
          child: Text(
            'Account',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _deepGreen,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        IconButton(
          onPressed: onMenuTap,
          icon: const Icon(Icons.more_vert, color: _deepGreen),
        ),
      ],
    );
  }
}

class PremiumBanner extends StatelessWidget {
  final VoidCallback onTap;

  const PremiumBanner({super.key, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: _sage,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                height: 42,
                width: 42,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.9),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(Icons.auto_awesome, color: _sage),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Upgrade Plan Now!',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 3),
                    Text(
                      'Compare subscription plans and billing options.',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.white),
            ],
          ),
        ),
      ),
    );
  }
}

class ProfileAccountCard extends StatelessWidget {
  final String name;
  final String subtitle;
  final int calmCoins;
  final int moodEntries;
  final VoidCallback onTap;

  const ProfileAccountCard({
    super.key,
    required this.name,
    required this.subtitle,
    required this.calmCoins,
    required this.moodEntries,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: _softGreen,
                    child: Text(
                      _initialsFor(name),
                      style: const TextStyle(
                        color: _pineGreen,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          style: const TextStyle(
                            color: _deepGreen,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: _mutedText,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right, color: _mutedText),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: ProfileStatPill(
                      icon: Icons.monetization_on,
                      label: 'Calm Coins',
                      value: '$calmCoins',
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ProfileStatPill(
                      icon: Icons.mood_outlined,
                      label: 'Mood Logs',
                      value: '$moodEntries',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ProfileStatPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const ProfileStatPill({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FBF6),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(icon, color: _sage, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  style: const TextStyle(
                    color: _deepGreen,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: _mutedText, fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ProfileSection extends StatelessWidget {
  final List<ProfileMenuTile> children;

  const ProfileSection({super.key, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: List.generate(children.length * 2 - 1, (index) {
          if (index.isOdd) {
            return const Divider(
              height: 1,
              indent: 54,
              color: Color(0xFFE8EEDF),
            );
          }

          return children[index ~/ 2];
        }),
      ),
    );
  }
}

class ProfileMenuTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const ProfileMenuTile({
    super.key,
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
          child: Row(
            children: [
              Icon(icon, color: _pineGreen, size: 20),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: _deepGreen,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Icon(Icons.chevron_right, color: _mutedText, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

String _initialsFor(String name) {
  final parts = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .toList();

  if (parts.isEmpty) {
    return 'EU';
  }
  if (parts.length == 1) {
    return parts.first.characters.first.toUpperCase();
  }

  return '${parts.first.characters.first}${parts.last.characters.first}'
      .toUpperCase();
}
