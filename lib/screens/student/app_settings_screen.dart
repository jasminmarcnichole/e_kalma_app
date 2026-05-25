import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/app_settings.dart';
import '../../services/app_settings_controller.dart';
import '../../services/local_app_storage.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_motion.dart';

class AppSettingsScreen extends StatefulWidget {
  const AppSettingsScreen({super.key});

  @override
  State<AppSettingsScreen> createState() => _AppSettingsScreenState();
}

class _AppSettingsScreenState extends State<AppSettingsScreen> {
  bool pinEnabled = false;

  @override
  void initState() {
    super.initState();
    loadPinState();
  }

  Future<void> loadPinState() async {
    final hasPin = await LocalAppStorage.hasPrivacyPin();
    if (!mounted) return;
    setState(() => pinEnabled = hasPin);
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<AppSettings>(
      valueListenable: AppSettingsController.notifier,
      builder: (context, settings, _) {
        return Scaffold(
          backgroundColor: AppColors.paleMint,
          appBar: AppBar(title: const Text('Preferences')),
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
                  child: const Row(
                    children: [
                      Icon(
                        Icons.verified_user_outlined,
                        color: AppColors.pineGreen,
                        size: 34,
                      ),
                      SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          'Your data is stored locally on this device until Firebase is added.',
                          style: TextStyle(
                            color: AppColors.deepGreen,
                            fontWeight: FontWeight.w700,
                            height: 1.35,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              _SettingsSwitchTile(
                icon: Icons.motion_photos_off_outlined,
                title: 'Reduce Motion',
                subtitle: 'Use simpler transitions across the app.',
                value: settings.reducedMotion,
                onChanged: (value) => AppSettingsController.update(
                  settings.copyWith(reducedMotion: value),
                ),
              ),
              _SettingsSwitchTile(
                icon: Icons.format_size,
                title: 'Larger Text',
                subtitle: 'Increase app text size for easier reading.',
                value: settings.largerText,
                onChanged: (value) => AppSettingsController.update(
                  settings.copyWith(largerText: value),
                ),
              ),
              _SettingsSwitchTile(
                icon: Icons.visibility_off_outlined,
                title: 'Privacy Mode',
                subtitle: 'Keep wellness content more discreet.',
                value: settings.privacyMode,
                onChanged: (value) => AppSettingsController.update(
                  settings.copyWith(privacyMode: value),
                ),
              ),
              _SettingsSwitchTile(
                icon: Icons.wb_sunny_outlined,
                title: 'Daily Encouragement',
                subtitle: 'Show a supportive daily line on wellness screens.',
                value: settings.dailyEncouragement,
                onChanged: (value) => AppSettingsController.update(
                  settings.copyWith(dailyEncouragement: value),
                ),
              ),
              _PrivacyPinSettingsCard(
                pinEnabled: pinEnabled,
                onSetPin: showPinDialog,
                onClearPin: clearPin,
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () => confirmReset(context),
                icon: const Icon(Icons.delete_outline),
                label: const Text('Clear Local App Data'),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> showPinDialog() async {
    final pinController = TextEditingController();
    final confirmController = TextEditingController();

    final pin = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(pinEnabled ? 'Change Privacy PIN' : 'Set Privacy PIN'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: pinController,
              obscureText: true,
              maxLength: 6,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'New PIN',
                counterText: '',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: confirmController,
              obscureText: true,
              maxLength: 6,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: const InputDecoration(
                labelText: 'Confirm PIN',
                counterText: '',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final pin = pinController.text.trim();
              final confirm = confirmController.text.trim();
              if (pin.length < 4 || pin != confirm) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('PINs must match and be at least 4 digits.'),
                  ),
                );
                return;
              }
              Navigator.pop(context, pin);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );

    pinController.dispose();
    confirmController.dispose();

    if (pin == null) return;
    await LocalAppStorage.savePrivacyPin(pin);
    if (!mounted) return;
    setState(() => pinEnabled = true);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Privacy PIN saved.')));
  }

  Future<void> clearPin() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove Privacy PIN?'),
        content: const Text(
          'Your app will open without asking for a local PIN on this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;
    await LocalAppStorage.clearPrivacyPin();
    if (!mounted) return;
    setState(() => pinEnabled = false);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Privacy PIN removed.')));
  }

  Future<void> confirmReset(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear local data?'),
        content: const Text(
          'This removes saved mood history, journals, reminders, safety plan, settings, profile data, assessment results, and privacy PIN from this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;
    await AppSettingsController.resetLocalData();
    if (!context.mounted) return;
    setState(() => pinEnabled = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Local data cleared. Log in again to reset the current session.',
        ),
      ),
    );
  }
}

class _PrivacyPinSettingsCard extends StatelessWidget {
  final bool pinEnabled;
  final VoidCallback onSetPin;
  final VoidCallback onClearPin;

  const _PrivacyPinSettingsCard({
    required this.pinEnabled,
    required this.onSetPin,
    required this.onClearPin,
  });

  @override
  Widget build(BuildContext context) {
    return AppFadeSlide(
      delay: const Duration(milliseconds: 90),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.line),
        ),
        child: Row(
          children: [
            const CircleAvatar(
              backgroundColor: AppColors.mint,
              child: Icon(Icons.lock_outline, color: AppColors.pineGreen),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    pinEnabled ? 'Privacy PIN Active' : 'Privacy PIN',
                    style: const TextStyle(
                      color: AppColors.deepGreen,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    pinEnabled
                        ? 'The app will ask for your PIN after login.'
                        : 'Add a local PIN before opening private content.',
                    style: const TextStyle(
                      color: AppColors.mutedText,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilledButton(
                        onPressed: onSetPin,
                        child: Text(pinEnabled ? 'Change PIN' : 'Set PIN'),
                      ),
                      if (pinEnabled)
                        OutlinedButton(
                          onPressed: onClearPin,
                          child: const Text('Remove'),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsSwitchTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SettingsSwitchTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return AppFadeSlide(
      delay: const Duration(milliseconds: 80),
      child: Container(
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
      ),
    );
  }
}
