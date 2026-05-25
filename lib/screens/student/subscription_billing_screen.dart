import 'package:flutter/material.dart';

import '../../models/payment_method.dart';
import '../../models/subscription_access.dart';
import '../../services/firebase_user_service.dart';
import '../../services/local_app_storage.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_motion.dart';
import 'payment_methods_screen.dart';

class SubscriptionBillingScreen extends StatefulWidget {
  const SubscriptionBillingScreen({super.key});

  @override
  State<SubscriptionBillingScreen> createState() =>
      _SubscriptionBillingScreenState();
}

class _SubscriptionBillingScreenState extends State<SubscriptionBillingScreen> {
  String selectedPlan = 'Free';
  SubscriptionAccess access = SubscriptionAccess.free();
  List<PaymentMethod> paymentMethods = [];

  @override
  void initState() {
    super.initState();
    loadBilling();
  }

  Future<void> loadBilling() async {
    final plan = await LocalAppStorage.loadSubscriptionPlan();
    final subscriptionAccess = await LocalAppStorage.loadSubscriptionAccess();
    final methods = await LocalAppStorage.loadPaymentMethods();
    if (!mounted) return;
    setState(() {
      selectedPlan = plan;
      access = subscriptionAccess;
      paymentMethods = methods;
    });
  }

  Future<void> selectPlan(String plan) async {
    await LocalAppStorage.saveSubscriptionPlan(plan);
    final subscriptionAccess = await LocalAppStorage.loadSubscriptionAccess();
    if (!mounted) return;
    setState(() {
      selectedPlan = plan;
      access = subscriptionAccess;
    });
    await FirebaseUserService.saveSubscriptionAccess(subscriptionAccess);
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('$plan plan selected.')));
  }

  Future<void> startTrial() async {
    final subscriptionAccess = await LocalAppStorage.startStudentPlusTrial();
    if (!mounted) return;
    setState(() => access = subscriptionAccess);
    await FirebaseUserService.saveSubscriptionAccess(subscriptionAccess);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Student Plus trial started.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final defaultMethods = paymentMethods
        .where((method) => method.isDefault)
        .toList();
    final defaultMethod = defaultMethods.isEmpty ? null : defaultMethods.first;

    return Scaffold(
      backgroundColor: AppColors.paleMint,
      appBar: AppBar(title: const Text('Billing & Subscription')),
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
                  const Icon(
                    Icons.workspace_premium_outlined,
                    color: Colors.white,
                    size: 40,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Current Plan',
                          style: TextStyle(
                            color: Colors.white70,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          access.displayPlan,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (access.isTrialActive) ...[
                          const SizedBox(height: 6),
                          Text(
                            access.trialStatusText,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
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
            child: _PaymentStatusCard(
              method: defaultMethod,
              onOpenPayments: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const PaymentMethodsScreen(),
                  ),
                );
                await loadBilling();
              },
            ),
          ),
          const SizedBox(height: 14),
          AppFadeSlide(
            delay: const Duration(milliseconds: 90),
            child: _TrialStatusCard(access: access, onStartTrial: startTrial),
          ),
          const SizedBox(height: 20),
          const Text(
            'Choose Plan',
            style: TextStyle(
              color: AppColors.deepGreen,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          ...List.generate(_plans.length, (index) {
            final plan = _plans[index];
            return AppFadeSlide(
              delay: Duration(milliseconds: 55 * index),
              child: _PlanCard(
                plan: plan,
                selected: selectedPlan == plan.name,
                onTap: () => selectPlan(plan.name),
              ),
            );
          }),
          const SizedBox(height: 18),
          const _BillingHistoryCard(),
        ],
      ),
    );
  }
}

class _TrialStatusCard extends StatelessWidget {
  final SubscriptionAccess access;
  final VoidCallback onStartTrial;

  const _TrialStatusCard({required this.access, required this.onStartTrial});

  @override
  Widget build(BuildContext context) {
    final canStartTrial =
        !access.trialUsed && access.regularPlan == SubscriptionAccess.freePlan;
    final title = access.isTrialActive
        ? 'Student Plus trial active'
        : access.trialUsed
        ? 'Student Plus trial used'
        : '14-day Student Plus free trial';
    final body = access.isTrialActive
        ? 'Counselor chat and booking are unlocked for ${access.trialDaysRemaining} more day${access.trialDaysRemaining == 1 ? '' : 's'}. After ${_dateLabel(access.fallbackDate)}, the app returns to your regular ${access.regularPlan} plan.'
        : access.trialUsed
        ? 'The free trial has ended. Your current regular plan is ${access.regularPlan}.'
        : access.regularPlan == SubscriptionAccess.freePlan
        ? 'Try Student Plus for 14 days. When the trial ends, the app automatically returns to the Free plan unless you choose a paid plan.'
        : 'Your ${access.regularPlan} plan already unlocks counselor access. The trial remains available if your regular plan returns to Free.';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: access.isTrialActive ? AppColors.mint : Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                access.isTrialActive
                    ? Icons.timer_outlined
                    : Icons.workspace_premium_outlined,
                color: AppColors.pineGreen,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.deepGreen,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            body,
            style: const TextStyle(color: AppColors.mutedText, height: 1.45),
          ),
          if (canStartTrial) ...[
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: onStartTrial,
                icon: const Icon(Icons.play_circle_outline),
                label: const Text('Start 14-Day Trial'),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _PaymentStatusCard extends StatelessWidget {
  final PaymentMethod? method;
  final VoidCallback onOpenPayments;

  const _PaymentStatusCard({
    required this.method,
    required this.onOpenPayments,
  });

  @override
  Widget build(BuildContext context) {
    final savedMethod = method;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            backgroundColor: AppColors.mint,
            child: Icon(Icons.payment_outlined, color: AppColors.pineGreen),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  savedMethod == null ? 'No default method' : savedMethod.label,
                  style: const TextStyle(
                    color: AppColors.deepGreen,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  savedMethod == null
                      ? 'Add a payment method.'
                      : '${savedMethod.type} ending in ${savedMethod.last4}',
                  style: const TextStyle(
                    color: AppColors.mutedText,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          TextButton(onPressed: onOpenPayments, child: const Text('Manage')),
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  final _PlanOption plan;
  final bool selected;
  final VoidCallback onTap;

  const _PlanCard({
    required this.plan,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: selected ? AppColors.leafGreen : AppColors.line,
                width: selected ? 1.8 : 1,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        plan.name,
                        style: const TextStyle(
                          color: AppColors.deepGreen,
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    if (selected)
                      const Icon(
                        Icons.check_circle,
                        color: AppColors.leafGreen,
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  plan.price,
                  style: const TextStyle(
                    color: AppColors.pineGreen,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                ...plan.features.map(
                  (feature) => Padding(
                    padding: const EdgeInsets.only(bottom: 7),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.check,
                          color: AppColors.leafGreen,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            feature,
                            style: const TextStyle(
                              color: AppColors.mutedText,
                              height: 1.35,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BillingHistoryCard extends StatelessWidget {
  const _BillingHistoryCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.mint,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.line),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.receipt_long_outlined, color: AppColors.pineGreen),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Billing history will show receipts after payment processing is connected.',
              style: TextStyle(
                color: AppColors.deepGreen,
                height: 1.45,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanOption {
  final String name;
  final String price;
  final List<String> features;

  const _PlanOption({
    required this.name,
    required this.price,
    required this.features,
  });
}

String _dateLabel(DateTime? date) {
  if (date == null) return 'the trial end date';
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return '${months[date.month - 1]} ${date.day}, ${date.year}';
}

const _plans = [
  _PlanOption(
    name: 'Free',
    price: 'P0 / month',
    features: [
      'Mood tracking, journaling, self-care tools',
      'Local profile and safety plan',
      'Basic rewards and export',
      'Counselor chat and booking are locked',
    ],
  ),
  _PlanOption(
    name: 'Student Plus',
    price: 'P99 / month',
    features: [
      'Unlock counselor chat and booking',
      'Advanced insights and premium rewards',
      'Priority counselor booking',
      'Extra journal prompt packs',
    ],
  ),
  _PlanOption(
    name: 'Campus Care',
    price: 'School-sponsored',
    features: [
      'Unlock counselor chat and booking',
      'Counselor case board access',
      'Campus wellness reporting',
      'Student support program tools',
    ],
  ),
];
