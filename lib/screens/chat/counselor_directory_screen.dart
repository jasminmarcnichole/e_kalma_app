import 'package:flutter/material.dart';

import '../../models/counselor_profile.dart';
import '../../models/favorite_item.dart';
import '../../models/subscription_access.dart';
import '../../services/counselor_support_service.dart';
import '../../services/local_app_storage.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_motion.dart';
import '../../widgets/favorite_toggle_button.dart';
import 'counselor_booking_screen.dart';
import 'counselor_chat_screen.dart';
import '../student/subscription_billing_screen.dart';

class CounselorDirectoryScreen extends StatefulWidget {
  const CounselorDirectoryScreen({super.key});

  @override
  State<CounselorDirectoryScreen> createState() =>
      _CounselorDirectoryScreenState();
}

class _CounselorDirectoryScreenState extends State<CounselorDirectoryScreen> {
  SubscriptionAccess access = SubscriptionAccess.free();
  bool loading = true;
  List<CounselorProfile> counselors = [];
  String? loadError;

  @override
  void initState() {
    super.initState();
    loadPlan();
  }

  Future<void> loadPlan() async {
    final subscriptionAccess = await LocalAppStorage.loadSubscriptionAccess();
    List<CounselorProfile> loadedCounselors = [];
    String? error;
    if (subscriptionAccess.canAccessCounselors) {
      try {
        loadedCounselors = await CounselorSupportService.loadCounselors();
      } catch (_) {
        error = 'Counselor profiles could not be loaded right now.';
      }
    }
    if (!mounted) return;
    setState(() {
      access = subscriptionAccess;
      counselors = loadedCounselors;
      loadError = error;
      loading = false;
    });
  }

  bool get canAccessCounselors => access.canAccessCounselors;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paleMint,
      appBar: AppBar(title: const Text('Counselor Support')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : canAccessCounselors
          ? ListView(
              padding: const EdgeInsets.all(18),
              children: [
                AppFadeSlide(child: _PlanAccessBanner(access: access)),
                const SizedBox(height: 18),
                if (loadError != null)
                  _CounselorEmptyState(message: loadError!)
                else if (counselors.isEmpty)
                  const _CounselorEmptyState(
                    message:
                        'No counselor profiles are available yet. Ask a verified counselor to publish their profile from the counselor dashboard.',
                  )
                else
                  ...List.generate(counselors.length, (index) {
                    final counselor = counselors[index];
                    return AppFadeSlide(
                      delay: Duration(milliseconds: 55 * index),
                      child: CounselorCard(counselor: counselor),
                    );
                  }),
              ],
            )
          : _CounselorPaywall(
              access: access,
              onUpgrade: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const SubscriptionBillingScreen(),
                  ),
                );
                await loadPlan();
              },
            ),
    );
  }
}

class _CounselorEmptyState extends StatelessWidget {
  final String message;

  const _CounselorEmptyState({required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.manage_accounts_outlined,
            color: AppColors.pineGreen,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                color: AppColors.mutedText,
                height: 1.4,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanAccessBanner extends StatelessWidget {
  final SubscriptionAccess access;

  const _PlanAccessBanner({required this.access});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.mint,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.verified_user_outlined,
            color: AppColors.pineGreen,
            size: 32,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              access.isTrialActive
                  ? 'Student Plus trial active. Counselor chat and booking are unlocked for ${access.trialDaysRemaining} more day${access.trialDaysRemaining == 1 ? '' : 's'}.'
                  : '${access.effectivePlan} plan active. Counselor chat and booking are unlocked.',
              style: const TextStyle(
                color: AppColors.deepGreen,
                height: 1.4,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CounselorPaywall extends StatelessWidget {
  final SubscriptionAccess access;
  final VoidCallback onUpgrade;

  const _CounselorPaywall({required this.access, required this.onUpgrade});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        AppFadeSlide(
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.pineGreen,
              borderRadius: BorderRadius.circular(28),
              boxShadow: AppTheme.elevatedShadow(alpha: 0.08),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.workspace_premium_outlined,
                  color: Colors.white,
                  size: 42,
                ),
                SizedBox(height: 14),
                Text(
                  'Counselor support is a paid-plan feature',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.w800,
                    height: 1.15,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Upgrade to Student Plus or Campus Care to chat with counselors and request private sessions.',
                  style: TextStyle(
                    color: Colors.white70,
                    height: 1.45,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        const AppFadeSlide(
          delay: Duration(milliseconds: 80),
          child: _PaidFeatureList(),
        ),
        const SizedBox(height: 18),
        if (!access.trialUsed) ...[
          const AppFadeSlide(
            delay: Duration(milliseconds: 110),
            child: _TrialTeaser(),
          ),
          const SizedBox(height: 18),
        ],
        AppFadeSlide(
          delay: const Duration(milliseconds: 130),
          child: ElevatedButton.icon(
            onPressed: onUpgrade,
            icon: const Icon(Icons.lock_open_outlined),
            label: const Text('View Plans & Trial'),
          ),
        ),
        const SizedBox(height: 12),
        const Text(
          'Safety Support, crisis contacts, mood tracking, journaling, and self-care tools remain available on the Free plan.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.mutedText,
            height: 1.45,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _TrialTeaser extends StatelessWidget {
  const _TrialTeaser();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.line),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.timer_outlined, color: AppColors.pineGreen),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'A 14-day Student Plus trial is available. Start it from Billing & Subscription to unlock counselor access now.',
              style: TextStyle(
                color: AppColors.mutedText,
                height: 1.4,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PaidFeatureList extends StatelessWidget {
  const _PaidFeatureList();

  @override
  Widget build(BuildContext context) {
    const features = [
      'Direct counselor chat',
      'Private session booking',
      'Priority booking pass rewards',
      'Premium support workflow',
    ];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        children: features.map((feature) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(
              children: [
                const Icon(
                  Icons.check_circle_outline,
                  color: AppColors.leafGreen,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    feature,
                    style: const TextStyle(
                      color: AppColors.deepGreen,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class CounselorCard extends StatelessWidget {
  final CounselorProfile counselor;

  const CounselorCard({super.key, required this.counselor});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.line),
        boxShadow: AppTheme.elevatedShadow(alpha: 0.04),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: AppColors.mint,
                child: Icon(counselor.icon, color: AppColors.pineGreen),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      counselor.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        color: AppColors.deepGreen,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      counselor.title,
                      style: const TextStyle(
                        color: AppColors.mutedText,
                        fontSize: 12,
                      ),
                    ),
                    Text(
                      counselor.specialty,
                      style: const TextStyle(
                        color: AppColors.deepGreen,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      counselor.availability,
                      style: const TextStyle(
                        color: AppColors.mutedText,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              _OnlineDot(isOnline: counselor.isOnline),
              FavoriteToggleButton(
                item: FavoriteItem(
                  id: counselor.id.isEmpty ? counselor.name : counselor.id,
                  title: counselor.name,
                  type: 'Counselor',
                  subtitle: counselor.specialty,
                  createdAt: DateTime.now(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CounselorChatScreen(counselor: counselor),
                    ),
                  ),
                  icon: const Icon(Icons.chat_bubble_outline),
                  label: const Text('Chat'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          CounselorBookingScreen(counselor: counselor),
                    ),
                  ),
                  icon: const Icon(Icons.calendar_month_outlined),
                  label: const Text('Book'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _OnlineDot extends StatelessWidget {
  final bool isOnline;

  const _OnlineDot({required this.isOnline});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 12,
      width: 12,
      decoration: BoxDecoration(
        color: isOnline ? AppColors.leafGreen : AppColors.mutedText,
        shape: BoxShape.circle,
      ),
    );
  }
}
