import 'package:flutter/material.dart';

import '../../services/local_app_storage.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_motion.dart';

class LinkedAccountsScreen extends StatefulWidget {
  const LinkedAccountsScreen({super.key});

  @override
  State<LinkedAccountsScreen> createState() => _LinkedAccountsScreenState();
}

class _LinkedAccountsScreenState extends State<LinkedAccountsScreen> {
  Map<String, bool> linkedAccounts = {};

  @override
  void initState() {
    super.initState();
    loadLinkedAccounts();
  }

  Future<void> loadLinkedAccounts() async {
    final savedAccounts = await LocalAppStorage.loadLinkedAccounts();
    if (!mounted) return;
    setState(() => linkedAccounts = {..._defaultAccounts, ...savedAccounts});
  }

  Future<void> updateLinkedAccount(String account, bool enabled) async {
    final nextAccounts = {...linkedAccounts, account: enabled};
    setState(() => linkedAccounts = nextAccounts);
    await LocalAppStorage.saveLinkedAccounts(nextAccounts);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          enabled ? '$account linked locally.' : '$account unlinked locally.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeCount = linkedAccounts.values.where((value) => value).length;

    return Scaffold(
      backgroundColor: AppColors.paleMint,
      appBar: AppBar(title: const Text('Linked Accounts')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          AppFadeSlide(
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.mint,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: AppColors.line),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.link_outlined,
                    color: AppColors.pineGreen,
                    size: 36,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      '$activeCount account${activeCount == 1 ? '' : 's'} linked on this device.',
                      style: const TextStyle(
                        color: AppColors.deepGreen,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          ...List.generate(_accountOptions.length, (index) {
            final account = _accountOptions[index];
            return AppFadeSlide(
              delay: Duration(milliseconds: 55 * index),
              child: _LinkedAccountTile(
                account: account,
                enabled: linkedAccounts[account.title] ?? false,
                onChanged: (value) => updateLinkedAccount(account.title, value),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _LinkedAccountTile extends StatelessWidget {
  final _AccountOption account;
  final bool enabled;
  final ValueChanged<bool> onChanged;

  const _LinkedAccountTile({
    required this.account,
    required this.enabled,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.line),
        boxShadow: AppTheme.elevatedShadow(alpha: 0.035),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: enabled ? AppColors.mint : AppColors.frost,
            child: Icon(
              account.icon,
              color: enabled ? AppColors.pineGreen : AppColors.mutedText,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  account.title,
                  style: const TextStyle(
                    color: AppColors.deepGreen,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  account.subtitle,
                  style: const TextStyle(
                    color: AppColors.mutedText,
                    fontSize: 12,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          Switch(value: enabled, onChanged: onChanged),
        ],
      ),
    );
  }
}

class _AccountOption {
  final String title;
  final String subtitle;
  final IconData icon;

  const _AccountOption({
    required this.title,
    required this.subtitle,
    required this.icon,
  });
}

const _accountOptions = [
  _AccountOption(
    title: 'Google Account',
    subtitle: 'Prepare sign-in sync for future backend integration.',
    icon: Icons.g_mobiledata,
  ),
  _AccountOption(
    title: 'School ID',
    subtitle: 'Campus identity link for counselor workflows.',
    icon: Icons.badge_outlined,
  ),
  _AccountOption(
    title: 'Guardian Contact',
    subtitle: 'Mark guardian support as connected locally.',
    icon: Icons.family_restroom_outlined,
  ),
  _AccountOption(
    title: 'Health App',
    subtitle: 'Reserve a future wellness data connection.',
    icon: Icons.monitor_heart_outlined,
  ),
];

const _defaultAccounts = {
  'Google Account': false,
  'School ID': false,
  'Guardian Contact': false,
  'Health App': false,
};
