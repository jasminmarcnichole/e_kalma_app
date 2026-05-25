import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/payment_method.dart';
import '../../services/local_app_storage.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_motion.dart';

class PaymentMethodsScreen extends StatefulWidget {
  const PaymentMethodsScreen({super.key});

  @override
  State<PaymentMethodsScreen> createState() => _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState extends State<PaymentMethodsScreen> {
  List<PaymentMethod> paymentMethods = [];

  @override
  void initState() {
    super.initState();
    loadPaymentMethods();
  }

  Future<void> loadPaymentMethods() async {
    final savedMethods = await LocalAppStorage.loadPaymentMethods();
    if (!mounted) return;
    setState(() => paymentMethods = savedMethods);
  }

  Future<void> savePaymentMethods(List<PaymentMethod> methods) async {
    setState(() => paymentMethods = methods);
    await LocalAppStorage.savePaymentMethods(methods);
  }

  Future<void> addPaymentMethod(PaymentMethod method) async {
    final nextMethods = [...paymentMethods];
    if (nextMethods.isEmpty || method.isDefault) {
      for (var i = 0; i < nextMethods.length; i++) {
        nextMethods[i] = nextMethods[i].copyWith(isDefault: false);
      }
      nextMethods.insert(0, method.copyWith(isDefault: true));
    } else {
      nextMethods.insert(0, method);
    }
    await savePaymentMethods(nextMethods);
  }

  Future<void> setDefault(PaymentMethod method) async {
    final nextMethods = paymentMethods.map((item) {
      return item.copyWith(isDefault: item.id == method.id);
    }).toList();
    await savePaymentMethods(nextMethods);
  }

  Future<void> deletePaymentMethod(PaymentMethod method) async {
    final nextMethods = paymentMethods
        .where((item) => item.id != method.id)
        .toList();
    if (method.isDefault && nextMethods.isNotEmpty) {
      nextMethods[0] = nextMethods[0].copyWith(isDefault: true);
    }
    await savePaymentMethods(nextMethods);
  }

  void openAddSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _PaymentMethodSheet(onSave: addPaymentMethod),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.paleMint,
      appBar: AppBar(title: const Text('Payment Methods')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: openAddSheet,
        icon: const Icon(Icons.add_card_outlined),
        label: const Text('Add Method'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 92),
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
                    Icons.lock_outline,
                    color: AppColors.pineGreen,
                    size: 34,
                  ),
                  SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      'Demo payment methods are saved locally only. No real payment is processed.',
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
          if (paymentMethods.isEmpty)
            const _EmptyPaymentMethodsCard()
          else
            ...List.generate(paymentMethods.length, (index) {
              final method = paymentMethods[index];
              return AppFadeSlide(
                delay: Duration(milliseconds: 55 * index),
                child: _PaymentMethodCard(
                  method: method,
                  onDefault: () => setDefault(method),
                  onDelete: () => deletePaymentMethod(method),
                ),
              );
            }),
        ],
      ),
    );
  }
}

class _PaymentMethodCard extends StatelessWidget {
  final PaymentMethod method;
  final VoidCallback onDefault;
  final VoidCallback onDelete;

  const _PaymentMethodCard({
    required this.method,
    required this.onDefault,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.line),
        boxShadow: AppTheme.elevatedShadow(alpha: 0.035),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppColors.mint,
            child: Icon(_iconFor(method.type), color: AppColors.pineGreen),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  method.label,
                  style: const TextStyle(
                    color: AppColors.deepGreen,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  '${method.type} ending in ${method.last4}',
                  style: const TextStyle(
                    color: AppColors.mutedText,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (method.isDefault) ...[
                  const SizedBox(height: 7),
                  const Text(
                    'Default method',
                    style: TextStyle(
                      color: AppColors.pineGreen,
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ],
            ),
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              if (value == 'default') onDefault();
              if (value == 'delete') onDelete();
            },
            itemBuilder: (_) => [
              if (!method.isDefault)
                const PopupMenuItem(
                  value: 'default',
                  child: Text('Make default'),
                ),
              const PopupMenuItem(value: 'delete', child: Text('Delete')),
            ],
          ),
        ],
      ),
    );
  }
}

class _PaymentMethodSheet extends StatefulWidget {
  final ValueChanged<PaymentMethod> onSave;

  const _PaymentMethodSheet({required this.onSave});

  @override
  State<_PaymentMethodSheet> createState() => _PaymentMethodSheetState();
}

class _PaymentMethodSheetState extends State<_PaymentMethodSheet> {
  final labelController = TextEditingController();
  final last4Controller = TextEditingController();
  String type = 'Card';
  bool isDefault = false;

  @override
  void dispose() {
    labelController.dispose();
    last4Controller.dispose();
    super.dispose();
  }

  void save() {
    final label = labelController.text.trim();
    final last4 = last4Controller.text.trim();
    if (label.isEmpty || last4.length != 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Add a label and exactly 4 ending digits.'),
        ),
      );
      return;
    }

    widget.onSave(
      PaymentMethod(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        label: label,
        type: type,
        last4: last4,
        isDefault: isDefault,
        createdAt: DateTime.now(),
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 18,
        right: 18,
        top: 18,
        bottom: MediaQuery.of(context).viewInsets.bottom + 18,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Add Payment Method',
            style: TextStyle(
              color: AppColors.deepGreen,
              fontSize: 20,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            initialValue: type,
            decoration: const InputDecoration(labelText: 'Type'),
            items: const [
              DropdownMenuItem(value: 'Card', child: Text('Card')),
              DropdownMenuItem(value: 'GCash', child: Text('GCash')),
              DropdownMenuItem(value: 'PayMaya', child: Text('PayMaya')),
              DropdownMenuItem(
                value: 'School Wallet',
                child: Text('School Wallet'),
              ),
            ],
            onChanged: (value) {
              if (value != null) setState(() => type = value);
            },
          ),
          const SizedBox(height: 12),
          TextField(
            controller: labelController,
            decoration: const InputDecoration(
              labelText: 'Label',
              hintText: 'Personal card, GCash, school wallet',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: last4Controller,
            maxLength: 4,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(
              labelText: 'Ending digits',
              counterText: '',
            ),
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: isDefault,
            onChanged: (value) => setState(() => isDefault = value),
            title: const Text('Set as default'),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: save,
              icon: const Icon(Icons.save_outlined),
              label: const Text('Save Method'),
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyPaymentMethodsCard extends StatelessWidget {
  const _EmptyPaymentMethodsCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.line),
      ),
      child: const Column(
        children: [
          Icon(Icons.payment_outlined, color: AppColors.leafGreen, size: 42),
          SizedBox(height: 12),
          Text(
            'No payment methods yet',
            style: TextStyle(
              color: AppColors.deepGreen,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Add a payment method for subscription setup.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.mutedText, height: 1.45),
          ),
        ],
      ),
    );
  }
}

IconData _iconFor(String type) {
  return switch (type) {
    'GCash' => Icons.account_balance_wallet_outlined,
    'PayMaya' => Icons.wallet_outlined,
    'School Wallet' => Icons.school_outlined,
    _ => Icons.credit_card,
  };
}
