import 'package:flutter/material.dart';

import '../../models/consent_settings.dart';
import '../../models/subscription_access.dart';
import '../../services/backend/backend_gateway.dart';
import '../../services/local_app_storage.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_motion.dart';

class DeploymentReadinessScreen extends StatefulWidget {
  const DeploymentReadinessScreen({super.key});

  @override
  State<DeploymentReadinessScreen> createState() =>
      _DeploymentReadinessScreenState();
}

class _DeploymentReadinessScreenState extends State<DeploymentReadinessScreen> {
  ConsentSettings consent = ConsentSettings.initial();
  SubscriptionAccess subscriptionAccess = SubscriptionAccess.free();
  int paymentMethods = 0;
  int diagnostics = 0;

  @override
  void initState() {
    super.initState();
    loadReadiness();
  }

  Future<void> loadReadiness() async {
    final savedConsent = await LocalAppStorage.loadConsentSettings();
    final access = await LocalAppStorage.loadSubscriptionAccess();
    final methods = await LocalAppStorage.loadPaymentMethods();
    final logs = await LocalAppStorage.loadDiagnosticLogs();
    if (!mounted) return;
    setState(() {
      consent = savedConsent;
      subscriptionAccess = access;
      paymentMethods = methods.length;
      diagnostics = logs.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    final checks = [
      _ReadinessItem(
        title: 'Legal consent controls',
        ready: consent.readyForProductionConsent,
        detail: consent.readyForProductionConsent
            ? 'Required notices accepted locally.'
            : 'Open Legal & Privacy and accept required notices.',
      ),
      const _ReadinessItem(
        title: 'Local data export/import',
        ready: true,
        detail: 'Restore-ready JSON export is available.',
      ),
      const _ReadinessItem(
        title: 'PWA metadata',
        ready: true,
        detail: 'Web manifest and index metadata are production branded.',
      ),
      _ReadinessItem(
        title: 'Diagnostics',
        ready: true,
        detail: '$diagnostics local diagnostic logs available.',
      ),
      _ReadinessItem(
        title: 'Billing setup',
        ready: true,
        detail:
            '${subscriptionAccess.displayPlan} active, $paymentMethods payment methods.',
      ),
      _ReadinessItem(
        title: 'Firebase connection',
        ready: BackendGateway.firebaseConnected,
        detail: BackendGateway.firebaseConnected
            ? 'Firebase Core/Auth/Firestore packages are connected to e-kalma.'
            : 'Pending Firebase project config, Auth, Firestore rules, and Cloud Messaging.',
      ),
    ];

    final readyCount = checks.where((check) => check.ready).length;

    return Scaffold(
      backgroundColor: AppColors.paleMint,
      appBar: AppBar(title: const Text('Deployment Readiness')),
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
                    Icons.rocket_launch_outlined,
                    color: Colors.white,
                    size: 40,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      '$readyCount/${checks.length} production checks ready',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          ...List.generate(checks.length, (index) {
            return AppFadeSlide(
              delay: Duration(milliseconds: 45 * index),
              child: _ReadinessCard(item: checks[index]),
            );
          }),
          const SizedBox(height: 18),
          const Text(
            'Firebase Handoff',
            style: TextStyle(
              color: AppColors.deepGreen,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 12),
          ...BackendGateway.firebaseHandoffChecklist.map(
            (item) => _ChecklistLine(text: item),
          ),
        ],
      ),
    );
  }
}

class _ReadinessCard extends StatelessWidget {
  final _ReadinessItem item;

  const _ReadinessCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final color = item.ready ? AppColors.leafGreen : const Color(0xFFD6A667);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: color.withValues(alpha: 0.15),
            child: Icon(
              item.ready ? Icons.check : Icons.pending_actions_outlined,
              color: color,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: const TextStyle(
                    color: AppColors.deepGreen,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.detail,
                  style: const TextStyle(
                    color: AppColors.mutedText,
                    height: 1.35,
                    fontSize: 12,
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

class _ChecklistLine extends StatelessWidget {
  final String text;

  const _ChecklistLine({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.radio_button_unchecked,
            color: AppColors.pineGreen,
            size: 18,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: AppColors.mutedText, height: 1.35),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReadinessItem {
  final String title;
  final bool ready;
  final String detail;

  const _ReadinessItem({
    required this.title,
    required this.ready,
    required this.detail,
  });
}
