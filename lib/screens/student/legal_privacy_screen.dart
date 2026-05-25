import 'package:flutter/material.dart';

import '../../models/consent_settings.dart';
import '../../services/app_settings_controller.dart';
import '../../services/local_app_storage.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_motion.dart';
import 'data_export_screen.dart';
import '../../models/mood_entry.dart';
import '../../models/wellness_profile.dart';

class LegalPrivacyScreen extends StatefulWidget {
  final List<MoodEntry> moodHistory;
  final WellnessProfile? wellnessProfile;

  const LegalPrivacyScreen({
    super.key,
    required this.moodHistory,
    this.wellnessProfile,
  });

  @override
  State<LegalPrivacyScreen> createState() => _LegalPrivacyScreenState();
}

class _LegalPrivacyScreenState extends State<LegalPrivacyScreen> {
  ConsentSettings consent = ConsentSettings.initial();
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadConsent();
  }

  Future<void> loadConsent() async {
    final savedConsent = await LocalAppStorage.loadConsentSettings();
    if (!mounted) return;
    setState(() {
      consent = savedConsent;
      loading = false;
    });
  }

  Future<void> updateConsent(ConsentSettings nextConsent) async {
    final stamped = nextConsent.copyWith(updatedAt: DateTime.now());
    setState(() => consent = stamped);
    await LocalAppStorage.saveConsentSettings(stamped);
  }

  Future<void> confirmDeleteLocalData() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete local data?'),
        content: const Text(
          'This removes all saved local wellness data on this device. Export your data first if you need a backup.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    await AppSettingsController.resetLocalData();
    if (!mounted) return;
    setState(() => consent = ConsentSettings.initial());
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Local app data deleted.')));
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: AppColors.paleMint,
      appBar: AppBar(title: const Text('Legal & Privacy')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          AppFadeSlide(child: _ConsentSummaryCard(consent: consent)),
          const SizedBox(height: 16),
          _ConsentSwitch(
            icon: Icons.assignment_turned_in_outlined,
            title: 'Accept Terms of Use',
            subtitle:
                'Confirms this app is for wellness support and school project use unless production terms are finalized.',
            value: consent.termsAccepted,
            onChanged: (value) =>
                updateConsent(consent.copyWith(termsAccepted: value)),
          ),
          _ConsentSwitch(
            icon: Icons.privacy_tip_outlined,
            title: 'Accept Privacy Notice',
            subtitle:
                'Confirms you understand data is currently stored locally until Firebase is connected.',
            value: consent.privacyAccepted,
            onChanged: (value) =>
                updateConsent(consent.copyWith(privacyAccepted: value)),
          ),
          _ConsentSwitch(
            icon: Icons.health_and_safety_outlined,
            title: 'Acknowledge Safety Notice',
            subtitle:
                'Confirms E-Kalma does not replace emergency care, counselors, doctors, or trusted adults.',
            value: consent.safetyNoticeAccepted,
            onChanged: (value) =>
                updateConsent(consent.copyWith(safetyNoticeAccepted: value)),
          ),
          _ConsentSwitch(
            icon: Icons.analytics_outlined,
            title: 'Usage Analytics',
            subtitle:
                'Allow local feature-use events for testing. Private journal text is not recorded.',
            value: consent.analyticsEnabled,
            onChanged: (value) =>
                updateConsent(consent.copyWith(analyticsEnabled: value)),
          ),
          _ConsentSwitch(
            icon: Icons.bug_report_outlined,
            title: 'Diagnostics Logs',
            subtitle:
                'Allow local error logs so production issues can be reviewed before Firebase Crashlytics.',
            value: consent.diagnosticsEnabled,
            onChanged: (value) =>
                updateConsent(consent.copyWith(diagnosticsEnabled: value)),
          ),
          const SizedBox(height: 12),
          _LegalDocumentCard(
            title: 'Terms of Use',
            icon: Icons.description_outlined,
            paragraphs: _termsParagraphs,
          ),
          const SizedBox(height: 12),
          _LegalDocumentCard(
            title: 'Privacy Notice',
            icon: Icons.lock_outline,
            paragraphs: _privacyParagraphs,
          ),
          const SizedBox(height: 12),
          _LegalDocumentCard(
            title: 'Safety Notice',
            icon: Icons.warning_amber_outlined,
            paragraphs: _safetyParagraphs,
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => DataExportScreen(
                  moodHistory: widget.moodHistory,
                  wellnessProfile: widget.wellnessProfile,
                ),
              ),
            ),
            icon: const Icon(Icons.ios_share_outlined),
            label: const Text('Export My Local Data'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: confirmDeleteLocalData,
            icon: const Icon(Icons.delete_outline),
            label: const Text('Delete Local Data'),
          ),
        ],
      ),
    );
  }
}

class _ConsentSummaryCard extends StatelessWidget {
  final ConsentSettings consent;

  const _ConsentSummaryCard({required this.consent});

  @override
  Widget build(BuildContext context) {
    final ready = consent.readyForProductionConsent;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: ready ? AppColors.pineGreen : const Color(0xFFFFF1E8),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: ready ? AppColors.pineGreen : const Color(0xFFFFD4BD),
        ),
        boxShadow: AppTheme.elevatedShadow(alpha: ready ? 0.08 : 0.03),
      ),
      child: Row(
        children: [
          Icon(
            ready ? Icons.verified_user_outlined : Icons.info_outline,
            color: ready ? Colors.white : const Color(0xFFE0643A),
            size: 36,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              ready
                  ? 'Required legal and safety consent is complete.'
                  : 'Review and accept the required production notices.',
              style: TextStyle(
                color: ready ? Colors.white : AppColors.deepGreen,
                fontSize: 17,
                fontWeight: FontWeight.w800,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ConsentSwitch extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _ConsentSwitch({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.line),
      ),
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
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          Switch(value: value, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _LegalDocumentCard extends StatefulWidget {
  final String title;
  final IconData icon;
  final List<String> paragraphs;

  const _LegalDocumentCard({
    required this.title,
    required this.icon,
    required this.paragraphs,
  });

  @override
  State<_LegalDocumentCard> createState() => _LegalDocumentCardState();
}

class _LegalDocumentCardState extends State<_LegalDocumentCard> {
  bool expanded = false;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        children: [
          ListTile(
            leading: CircleAvatar(
              backgroundColor: AppColors.mint,
              child: Icon(widget.icon, color: AppColors.pineGreen),
            ),
            title: Text(
              widget.title,
              style: const TextStyle(
                color: AppColors.deepGreen,
                fontWeight: FontWeight.w800,
              ),
            ),
            trailing: Icon(expanded ? Icons.expand_less : Icons.expand_more),
            onTap: () => setState(() => expanded = !expanded),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                children: widget.paragraphs
                    .map(
                      (paragraph) => Padding(
                        padding: const EdgeInsets.only(top: 10),
                        child: Text(
                          paragraph,
                          style: const TextStyle(
                            color: AppColors.mutedText,
                            height: 1.45,
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
            crossFadeState: expanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 180),
          ),
        ],
      ),
    );
  }
}

const _termsParagraphs = [
  'E-Kalma is a wellness support application for mood tracking, journaling, self-care, and counselor workflows.',
  'Before production, final school-approved terms should define account ownership, acceptable use, content moderation, and support responsibilities.',
  'Users should not use the app to send threats, harassment, illegal content, or emergency-only requests that require immediate response.',
];

const _privacyParagraphs = [
  'Current data is stored locally on this device. Firebase will later add authenticated cloud storage and role-based access.',
  'Sensitive journal text, safety plans, and counselor notes should be protected by strict Firestore rules before deployment.',
  'Analytics should measure feature use only. Private journal text and crisis details should not be collected as analytics events.',
];

const _safetyParagraphs = [
  'E-Kalma is not a crisis hotline, medical service, or replacement for professional care.',
  'If a user may hurt themselves or someone else, they should contact local emergency services, a trusted adult, or school support immediately.',
  'Counselor and Lau chat flows should display safety notices and escalation options in production.',
];
