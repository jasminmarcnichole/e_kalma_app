import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../services/local_app_storage.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_logo.dart';
import '../../widgets/app_motion.dart';

class PrivacyPinLockScreen extends StatefulWidget {
  final VoidCallback onUnlocked;
  final VoidCallback onLogout;

  const PrivacyPinLockScreen({
    super.key,
    required this.onUnlocked,
    required this.onLogout,
  });

  @override
  State<PrivacyPinLockScreen> createState() => _PrivacyPinLockScreenState();
}

class _PrivacyPinLockScreenState extends State<PrivacyPinLockScreen> {
  final pinController = TextEditingController();
  bool checking = false;

  @override
  void dispose() {
    pinController.dispose();
    super.dispose();
  }

  Future<void> unlock() async {
    final pin = pinController.text.trim();
    if (pin.length < 4) {
      showMessage('Enter your PIN.');
      return;
    }

    setState(() => checking = true);
    final valid = await LocalAppStorage.verifyPrivacyPin(pin);
    if (!mounted) return;
    setState(() => checking = false);

    if (!valid) {
      pinController.clear();
      showMessage('Incorrect PIN.');
      return;
    }

    widget.onUnlocked();
  }

  void showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paleMint,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: AppFadeSlide(
              child: Container(
                width: double.infinity,
                constraints: const BoxConstraints(maxWidth: 420),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(28),
                  border: Border.all(color: AppColors.line),
                  boxShadow: AppTheme.elevatedShadow(alpha: 0.08),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const AppLogo(
                      width: 210,
                      height: 88,
                      borderRadius: BorderRadius.all(Radius.circular(18)),
                    ),
                    const SizedBox(height: 22),
                    const Icon(
                      Icons.lock_outline,
                      color: AppColors.pineGreen,
                      size: 42,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Privacy Lock',
                      style: TextStyle(
                        color: AppColors.deepGreen,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Enter your local PIN to open your wellness space.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.mutedText, height: 1.4),
                    ),
                    const SizedBox(height: 22),
                    TextField(
                      controller: pinController,
                      autofocus: true,
                      obscureText: true,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.done,
                      maxLength: 6,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      onSubmitted: (_) => unlock(),
                      decoration: const InputDecoration(
                        labelText: 'PIN',
                        counterText: '',
                        prefixIcon: Icon(Icons.pin_outlined),
                      ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: checking ? null : unlock,
                        icon: checking
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.lock_open_outlined),
                        label: const Text('Unlock'),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextButton(
                      onPressed: widget.onLogout,
                      child: const Text('Use another account'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
