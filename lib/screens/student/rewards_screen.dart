import 'dart:math';

import 'package:flutter/material.dart';

import '../../models/reward_redemption.dart';
import '../../services/local_app_storage.dart';
import '../../theme/app_theme.dart';
import '../../widgets/app_header.dart';
import '../../widgets/app_motion.dart';

class RewardItem {
  final String id;
  final String title;
  final String description;
  final String category;
  final int cost;
  final IconData icon;
  final Color color;
  final bool available;
  final bool featured;

  const RewardItem({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.cost,
    required this.icon,
    required this.color,
    this.available = true,
    this.featured = false,
  });
}

const rewards = [
  RewardItem(
    id: 'coffee-100',
    title: 'P100 Coffee Voucher',
    description: 'A premium treat for sustained wellness consistency.',
    category: 'Vouchers',
    cost: 1200,
    icon: Icons.local_cafe,
    color: Color(0xFFC89352),
    featured: true,
  ),
  RewardItem(
    id: 'bookstore-150',
    title: 'P150 Bookstore Voucher',
    description: 'A higher-value reward for long-term progress.',
    category: 'Vouchers',
    cost: 1800,
    icon: Icons.menu_book,
    color: Color(0xFF2F5D74),
  ),
  RewardItem(
    id: 'couch-200',
    title: 'P200 Couch Voucher',
    description: 'A premium comfort perk for consistent activity.',
    category: 'Vouchers',
    cost: 2400,
    icon: Icons.weekend,
    color: Color(0xFF8A6A4A),
  ),
  RewardItem(
    id: 'breathing-theme',
    title: 'Forest Breathing Theme',
    description: 'Unlock a calming visual theme for breathing sessions.',
    category: 'Customization',
    cost: 120,
    icon: Icons.forest_outlined,
    color: Color(0xFF4D8B5C),
    featured: true,
  ),
  RewardItem(
    id: 'profile-frame',
    title: 'Leaf Profile Frame',
    description: 'A light green profile accent for your account card.',
    category: 'Customization',
    cost: 90,
    icon: Icons.workspace_premium_outlined,
    color: Color(0xFF9CAF62),
  ),
  RewardItem(
    id: 'quote-pack',
    title: 'Encouragement Pack',
    description: 'Unlock extra daily encouragement messages.',
    category: 'Wellness',
    cost: 80,
    icon: Icons.format_quote,
    color: Color(0xFF6FA8A0),
  ),
  RewardItem(
    id: 'priority-pass',
    title: 'Counselor Priority Pass',
    description: 'A school-approved pass for faster counselor scheduling.',
    category: 'School Perks',
    cost: 450,
    icon: Icons.local_activity_outlined,
    color: Color(0xFF6E8CB8),
  ),
  RewardItem(
    id: 'coming-soon',
    title: 'More rewards coming soon',
    description: 'The shop can grow with school-approved rewards.',
    category: 'Future',
    cost: 0,
    icon: Icons.more_horiz,
    color: Color(0xFF0F5132),
    available: false,
  ),
];

class RewardsScreen extends StatefulWidget {
  final int calmCoins;
  final bool Function(int coins) onRedeemCoins;

  const RewardsScreen({
    super.key,
    required this.calmCoins,
    required this.onRedeemCoins,
  });

  @override
  State<RewardsScreen> createState() => _RewardsScreenState();
}

class _RewardsScreenState extends State<RewardsScreen> {
  String selectedCategory = 'All';
  List<RewardRedemption> redemptions = [];

  @override
  void initState() {
    super.initState();
    loadRedemptions();
  }

  Future<void> loadRedemptions() async {
    final savedRedemptions = await LocalAppStorage.loadRewardRedemptions();
    if (!mounted) return;
    setState(() => redemptions = savedRedemptions);
  }

  List<String> get categories {
    final values = rewards.map((reward) => reward.category).toSet().toList()
      ..sort();
    return ['All', ...values];
  }

  List<RewardItem> get filteredRewards {
    if (selectedCategory == 'All') return rewards;
    return rewards
        .where((reward) => reward.category == selectedCategory)
        .toList();
  }

  bool owned(RewardItem reward) {
    return redemptions.any((item) => item.rewardId == reward.id);
  }

  Future<void> redeemReward(RewardItem reward) async {
    if (!reward.available) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('More rewards will be available soon.')),
      );
      return;
    }

    if (owned(reward)) {
      final redemption = redemptions.firstWhere(
        (item) => item.rewardId == reward.id,
      );
      showDialog<void>(
        context: context,
        builder: (_) => VoucherDialog(reward: reward, redemption: redemption),
      );
      return;
    }

    if (widget.calmCoins < reward.cost) {
      final needed = reward.cost - widget.calmCoins;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('You need $needed more Calm Coins.')),
      );
      return;
    }

    final redeemed = widget.onRedeemCoins(reward.cost);
    if (!redeemed) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Not enough Calm Coins.')));
      return;
    }

    final redemption = RewardRedemption(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      rewardId: reward.id,
      title: reward.title,
      category: reward.category,
      cost: reward.cost,
      code: generateCouponCode(reward),
      redeemedAt: DateTime.now(),
    );

    await LocalAppStorage.saveRewardRedemption(redemption);
    if (!mounted) return;
    setState(() => redemptions = [redemption, ...redemptions]);

    showDialog<void>(
      context: context,
      builder: (_) => VoucherDialog(reward: reward, redemption: redemption),
    );
  }

  String generateCouponCode(RewardItem reward) {
    final random = Random();
    final prefix = reward.title
        .split(' ')
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
    final number = 100000 + random.nextInt(900000);
    return 'EK-$prefix-$number';
  }

  @override
  Widget build(BuildContext context) {
    final shownRewards = filteredRewards;
    final ownedCount = redemptions.length;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const AppHeader(),
          const SizedBox(height: 24),
          AppFadeSlide(
            child: _RewardsHero(
              calmCoins: widget.calmCoins,
              ownedCount: ownedCount,
            ),
          ),
          const SizedBox(height: 18),
          const AppFadeSlide(
            delay: Duration(milliseconds: 70),
            child: CalmCoinsGuide(),
          ),
          const SizedBox(height: 22),
          const Text(
            'Rewards Shop',
            style: TextStyle(
              color: AppColors.deepGreen,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Redeem coins for vouchers, wellness perks, and app customizations.',
            style: TextStyle(color: AppColors.mutedText, height: 1.4),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemBuilder: (context, index) {
                final category = categories[index];
                return ChoiceChip(
                  label: Text(category),
                  selected: selectedCategory == category,
                  onSelected: (_) =>
                      setState(() => selectedCategory = category),
                );
              },
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemCount: categories.length,
            ),
          ),
          const SizedBox(height: 18),
          ...List.generate(shownRewards.length, (index) {
            final reward = shownRewards[index];
            return AppFadeSlide(
              delay: Duration(milliseconds: 45 * index),
              child: RewardCard(
                reward: reward,
                owned: owned(reward),
                canRedeem: reward.available && widget.calmCoins >= reward.cost,
                onTap: () => redeemReward(reward),
              ),
            );
          }),
          if (redemptions.isNotEmpty) ...[
            const SizedBox(height: 24),
            const Text(
              'Redemption History',
              style: TextStyle(
                color: AppColors.deepGreen,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 12),
            ...redemptions.take(5).map((item) {
              return _RedemptionHistoryTile(redemption: item);
            }),
          ],
        ],
      ),
    );
  }
}

class _RewardsHero extends StatelessWidget {
  final int calmCoins;
  final int ownedCount;

  const _RewardsHero({required this.calmCoins, required this.ownedCount});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.pineGreen,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppTheme.elevatedShadow(alpha: 0.08),
      ),
      child: Row(
        children: [
          Container(
            height: 58,
            width: 58,
            decoration: BoxDecoration(
              color: AppColors.softGold.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Icon(
              Icons.monetization_on,
              color: AppColors.softGold,
              size: 36,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Calm Coins Rewards',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$calmCoins coins available - $ownedCount rewards owned',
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
    );
  }
}

class CalmCoinsGuide extends StatelessWidget {
  const CalmCoinsGuide({super.key});

  @override
  Widget build(BuildContext context) {
    const steps = [
      CalmCoinGuideStep(
        icon: Icons.check,
        title: 'Join Activities',
        description:
            'Track moods, journal, do self-care, and join discussions.',
      ),
      CalmCoinGuideStep(
        icon: Icons.monetization_on,
        title: 'Earn Calm Coins',
        description:
            'Get coins for every positive step you take for your well-being.',
      ),
      CalmCoinGuideStep(
        icon: Icons.card_giftcard,
        title: 'Redeem Rewards',
        description: 'Exchange coins for vouchers, perks, and upgrades.',
      ),
      CalmCoinGuideStep(
        icon: Icons.eco,
        title: 'Grow Every Day',
        description: 'Build healthy habits and make your progress visible.',
      ),
    ];

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFEF8),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        children: [
          const Text(
            'You Participate, You Earn, You Grow.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.deepGreen,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 18),
          LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxWidth < 420) {
                return Column(
                  children: List.generate(steps.length, (index) {
                    final isLast = index == steps.length - 1;
                    return Column(
                      children: [
                        CalmCoinsGuideRow(step: steps[index]),
                        if (!isLast)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 8),
                            child: Icon(
                              Icons.keyboard_arrow_down,
                              color: AppColors.mutedText,
                            ),
                          ),
                      ],
                    );
                  }),
                );
              }

              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: List.generate(steps.length * 2 - 1, (index) {
                  if (index.isOdd) {
                    return const Padding(
                      padding: EdgeInsets.only(top: 28),
                      child: Icon(
                        Icons.arrow_forward,
                        color: AppColors.mutedText,
                        size: 18,
                      ),
                    );
                  }

                  return Expanded(
                    child: CalmCoinsGuideColumn(step: steps[index ~/ 2]),
                  );
                }),
              );
            },
          ),
        ],
      ),
    );
  }
}

class CalmCoinGuideStep {
  final IconData icon;
  final String title;
  final String description;

  const CalmCoinGuideStep({
    required this.icon,
    required this.title,
    required this.description,
  });
}

class CalmCoinsGuideColumn extends StatelessWidget {
  final CalmCoinGuideStep step;

  const CalmCoinsGuideColumn({super.key, required this.step});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CalmCoinsGuideIcon(icon: step.icon),
        const SizedBox(height: 10),
        Text(
          step.title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.deepGreen,
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          step.description,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.mutedText,
            fontSize: 10,
            height: 1.25,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class CalmCoinsGuideRow extends StatelessWidget {
  final CalmCoinGuideStep step;

  const CalmCoinsGuideRow({super.key, required this.step});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        CalmCoinsGuideIcon(icon: step.icon),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                step.title,
                style: const TextStyle(
                  color: AppColors.deepGreen,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                step.description,
                style: const TextStyle(
                  color: AppColors.mutedText,
                  fontSize: 12,
                  height: 1.35,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class CalmCoinsGuideIcon extends StatelessWidget {
  final IconData icon;

  const CalmCoinsGuideIcon({super.key, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 58,
      width: 58,
      decoration: const BoxDecoration(
        color: AppColors.pineGreen,
        shape: BoxShape.circle,
      ),
      child: Icon(
        icon,
        color: icon == Icons.monetization_on
            ? AppColors.softGold
            : Colors.white,
        size: 30,
      ),
    );
  }
}

class RewardCard extends StatelessWidget {
  final RewardItem reward;
  final bool owned;
  final bool canRedeem;
  final VoidCallback onTap;

  const RewardCard({
    super.key,
    required this.reward,
    required this.owned,
    required this.canRedeem,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final disabled = !reward.available;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppColors.line),
              boxShadow: AppTheme.elevatedShadow(alpha: 0.035),
            ),
            child: Row(
              children: [
                RewardVisual(reward: reward, owned: owned),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              reward.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: AppColors.deepGreen,
                                fontSize: 16,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          if (reward.featured)
                            const Icon(
                              Icons.auto_awesome,
                              color: AppColors.softGold,
                              size: 20,
                            ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        reward.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.mutedText,
                          fontSize: 12,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _RewardChip(
                            label: reward.category,
                            color: reward.color,
                          ),
                          if (reward.available)
                            _CoinChip(
                              label: owned ? 'Owned' : '${reward.cost}',
                              enabled: owned || canRedeem,
                            )
                          else
                            const _RewardChip(
                              label: 'Soon',
                              color: AppColors.mutedText,
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                Icon(
                  owned
                      ? Icons.verified_outlined
                      : disabled
                      ? Icons.lock_outline
                      : Icons.chevron_right,
                  color: owned
                      ? AppColors.leafGreen
                      : canRedeem
                      ? AppColors.pineGreen
                      : AppColors.mutedText,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class RewardVisual extends StatelessWidget {
  final RewardItem reward;
  final bool owned;

  const RewardVisual({super.key, required this.reward, required this.owned});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 70,
      width: 70,
      decoration: BoxDecoration(
        color: reward.color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(reward.icon, color: reward.color, size: 36),
          if (owned)
            Positioned(
              right: 8,
              top: 8,
              child: Container(
                width: 20,
                height: 20,
                decoration: const BoxDecoration(
                  color: AppColors.leafGreen,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check, color: Colors.white, size: 14),
              ),
            ),
        ],
      ),
    );
  }
}

class _RewardChip extends StatelessWidget {
  final String label;
  final Color color;

  const _RewardChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _CoinChip extends StatelessWidget {
  final String label;
  final bool enabled;

  const _CoinChip({required this.label, required this.enabled});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: enabled ? AppColors.pineGreen : const Color(0xFFB8C4B0),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (label != 'Owned') ...[
            const Icon(
              Icons.monetization_on,
              color: AppColors.softGold,
              size: 16,
            ),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _RedemptionHistoryTile extends StatelessWidget {
  final RewardRedemption redemption;

  const _RedemptionHistoryTile({required this.redemption});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            backgroundColor: AppColors.mint,
            child: Icon(
              Icons.receipt_long_outlined,
              color: AppColors.pineGreen,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  redemption.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.deepGreen,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  '${redemption.category} - ${_dateLabel(redemption.redeemedAt)}',
                  style: const TextStyle(
                    color: AppColors.mutedText,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${redemption.cost}',
            style: const TextStyle(
              color: AppColors.pineGreen,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class VoucherDialog extends StatelessWidget {
  final RewardItem reward;
  final RewardRedemption redemption;

  const VoucherDialog({
    super.key,
    required this.reward,
    required this.redemption,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        padding: const EdgeInsets.all(22),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 42,
              backgroundColor: reward.color.withValues(alpha: 0.15),
              child: Icon(reward.icon, color: reward.color, size: 42),
            ),
            const SizedBox(height: 18),
            const Text(
              'Reward Unlocked',
              style: TextStyle(
                color: AppColors.deepGreen,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              reward.title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.mutedText,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 18),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.mint,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.line),
              ),
              child: Column(
                children: [
                  const Text(
                    'Reward Code',
                    style: TextStyle(
                      color: AppColors.mutedText,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  SelectableText(
                    redemption.code,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppColors.pineGreen,
                      fontSize: 20,
                      letterSpacing: 1,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Redeemed on ${_dateLabel(redemption.redeemedAt)}.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.mutedText, fontSize: 12),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Done'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _dateLabel(DateTime date) {
  return '${_months[date.month - 1]} ${date.day}, ${date.year}';
}

const _months = [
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
