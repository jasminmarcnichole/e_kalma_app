import 'package:flutter/material.dart';

import '../../models/mood_entry.dart';
import '../../models/wellness_profile.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_motion.dart';
import 'data_export_screen.dart';
import 'edit_wellness_profile_screen.dart';
import 'payment_methods_screen.dart';
import 'subscription_billing_screen.dart';

class ProfileAccountOverviewScreen extends StatelessWidget {
  final WellnessProfile? wellnessProfile;
  final ValueChanged<WellnessProfile> onProfileUpdated;
  final int calmCoins;
  final List<MoodEntry> moodHistory;

  const ProfileAccountOverviewScreen({
    super.key,
    required this.wellnessProfile,
    required this.onProfileUpdated,
    required this.calmCoins,
    required this.moodHistory,
  });

  @override
  Widget build(BuildContext context) {
    final profile = wellnessProfile;
    final name = profile?.name ?? 'Student User';
    final goal = profile?.goals.isNotEmpty == true
        ? profile!.goals.first
        : 'Building healthy habits';
    final profileCompletion = _profileCompletionFor(profile);

    return Scaffold(
      backgroundColor: AppColors.paleMint,
      appBar: AppBar(title: const Text('Account Overview')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          AppFadeSlide(
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.pineGreen,
                borderRadius: BorderRadius.circular(24),
                boxShadow: AppTheme.elevatedShadow(alpha: 0.08),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 34,
                    backgroundColor: Colors.white.withValues(alpha: 0.16),
                    child: Text(
                      _initialsFor(name),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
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
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          goal,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          AppFadeSlide(
            delay: const Duration(milliseconds: 70),
            child: _CompletionCard(completion: profileCompletion),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _AccountMetric(
                  icon: Icons.monetization_on,
                  label: 'Calm Coins',
                  value: '$calmCoins',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _AccountMetric(
                  icon: Icons.mood_outlined,
                  label: 'Mood Logs',
                  value: '${moodHistory.length}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          AppFadeSlide(
            delay: const Duration(milliseconds: 120),
            child: _ProfileDetailsCard(profile: profile),
          ),
          const SizedBox(height: 16),
          _AccountActionTile(
            icon: Icons.manage_accounts_outlined,
            title: 'Edit Wellness Profile',
            subtitle: 'Update goals, support preference, and wellness details.',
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
          _AccountActionTile(
            icon: Icons.workspace_premium_outlined,
            title: 'Subscription & Billing',
            subtitle: 'Choose a subscription plan and review billing status.',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const SubscriptionBillingScreen(),
              ),
            ),
          ),
          _AccountActionTile(
            icon: Icons.payment_outlined,
            title: 'Payment Methods',
            subtitle: 'Manage payment methods saved on this device.',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PaymentMethodsScreen()),
            ),
          ),
          _AccountActionTile(
            icon: Icons.ios_share_outlined,
            title: 'Export / Import Data',
            subtitle: 'Copy or restore local app data.',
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
    );
  }
}

class _CompletionCard extends StatelessWidget {
  final double completion;

  const _CompletionCard({required this.completion});

  @override
  Widget build(BuildContext context) {
    final percent = (completion * 100).round();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Profile Completion',
                  style: TextStyle(
                    color: AppColors.deepGreen,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text(
                '$percent%',
                style: const TextStyle(
                  color: AppColors.pineGreen,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(value: completion, minHeight: 9),
          ),
        ],
      ),
    );
  }
}

class _ProfileDetailsCard extends StatelessWidget {
  final WellnessProfile? profile;

  const _ProfileDetailsCard({required this.profile});

  @override
  Widget build(BuildContext context) {
    final p = profile;
    final rows = [
      _DetailRow('Age', p?.age.toString() ?? 'Not set'),
      _DetailRow('Stress', p?.stressFrequency ?? 'Not set'),
      _DetailRow('Sleep', p?.sleepQuality ?? 'Not set'),
      _DetailRow('Support', p?.supportLevel ?? 'Not set'),
      _DetailRow('Reminder', p?.preferredReminderTime ?? 'Not set'),
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Wellness Details',
            style: TextStyle(
              color: AppColors.deepGreen,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          ...rows,
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        children: [
          SizedBox(
            width: 78,
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.mutedText,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppColors.deepGreen,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountMetric extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _AccountMetric({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return AppFadeSlide(
      delay: const Duration(milliseconds: 90),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.line),
        ),
        child: Column(
          children: [
            Icon(icon, color: AppColors.leafGreen),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                color: AppColors.deepGreen,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.mutedText, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}

class _AccountActionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _AccountActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppColors.mint,
                  child: Icon(icon, color: AppColors.pineGreen),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: AppColors.deepGreen,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: const TextStyle(
                          color: AppColors.mutedText,
                          fontSize: 12,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: AppColors.pineGreen),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

double _profileCompletionFor(WellnessProfile? profile) {
  if (profile == null) return 0.35;
  final checks = [
    profile.name.trim().isNotEmpty,
    profile.age > 0,
    profile.goals.isNotEmpty,
    profile.causes.isNotEmpty,
    profile.stressFrequency.trim().isNotEmpty,
    profile.supportLevel.trim().isNotEmpty,
    profile.preferredReminderTime.trim().isNotEmpty,
    profile.selfCareStyle.trim().isNotEmpty,
    profile.sleepQuality.trim().isNotEmpty,
    profile.happinessLevel.trim().isNotEmpty,
  ];
  final completed = checks.where((value) => value).length;
  return completed / checks.length;
}

String _initialsFor(String name) {
  final parts = name
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .toList();
  if (parts.isEmpty) return 'EU';
  if (parts.length == 1) return parts.first.characters.first.toUpperCase();
  return '${parts.first.characters.first}${parts.last.characters.first}'
      .toUpperCase();
}
