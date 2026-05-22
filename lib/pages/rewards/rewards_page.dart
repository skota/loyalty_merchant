import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:loyaltytruck/constants.dart';
import 'package:loyaltytruck/models/customer.dart';
import 'package:loyaltytruck/models/reward.dart';
import 'package:loyaltytruck/services/api_service.dart';
import 'package:loyaltytruck/services/redemption_service.dart';
import 'package:loyaltytruck/widgets/empty_state.dart';
import 'package:loyaltytruck/widgets/loading_state.dart';

class RewardsPage extends StatefulWidget {
  const RewardsPage({super.key, required this.deviceId});

  final String deviceId;

  @override
  State<RewardsPage> createState() => _RewardsPageState();
}

class _RewardsPageState extends State<RewardsPage> {
  late final RedemptionService _redemptionService;
  late Future<_RewardsViewData> _futureData;

  @override
  void initState() {
    super.initState();
    _redemptionService = RedemptionService(apiService: ApiService());
    _futureData = _loadData();
  }

  Future<_RewardsViewData> _loadData() async {
    final customerFuture = _redemptionService.fetchCustomer(widget.deviceId);
    final rewardsFuture = _redemptionService.fetchRewards(widget.deviceId);

    final results = await Future.wait<dynamic>([customerFuture, rewardsFuture]);

    return _RewardsViewData(
      customer: results[0] as Customer?,
      rewards: results[1] as List<Reward>,
    );
  }

  Future<void> _retry() async {
    setState(() {
      _futureData = _loadData();
    });
  }

  void _openConfirmReward(Reward reward) {
    context.push(
      '/rewards/${widget.deviceId}/confirm/${reward.id}',
      extra: reward,
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Customer Rewards')),
      body: FutureBuilder<_RewardsViewData>(
        future: _futureData,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingState(message: 'Loading rewards...');
          }

          if (snapshot.hasError) {
            return EmptyState(
              title: 'Unable to load rewards',
              message:
                  'Check the connection and try again to load this customer\'s rewards.',
              icon: Icons.error_outline,
              action: ElevatedButton(
                onPressed: _retry,
                child: const Text('Retry'),
              ),
            );
          }

          final data = snapshot.data;
          if (data == null || data.rewards.isEmpty) {
            return EmptyState(
              title: 'No rewards available',
              message: 'No rewards available for this customer yet.',
              icon: Icons.card_giftcard,
              action: ElevatedButton(
                onPressed: _retry,
                child: const Text('Retry'),
              ),
            );
          }

          final customer = data.customer;
          final customerName = customer?.name ?? 'Customer';
          final pointsBalance = customer?.pointsBalance;

          return ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.md,
              AppSpacing.xl,
            ),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      customerName,
                      style: textTheme.headlineMedium?.copyWith(fontSize: 28),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm,
                      vertical: AppSpacing.xs,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                    ),
                    child: Text(
                      pointsBalance == null
                          ? '-- pts'
                          : '${pointsBalance.toString()} pts',
                      style: textTheme.titleLarge?.copyWith(
                        color: colorScheme.primary,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              Text('Available rewards', style: textTheme.titleLarge),
              const SizedBox(height: AppSpacing.sm),
              ...data.rewards.map(
                (reward) => _RewardCard(
                  reward: reward,
                  onRedeem: () => _openConfirmReward(reward),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _RewardCard extends StatelessWidget {
  const _RewardCard({required this.reward, required this.onRedeem});

  final Reward reward;
  final VoidCallback onRedeem;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      margin: const EdgeInsets.only(top: AppSpacing.md),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: Text(reward.name, style: textTheme.titleLarge)),
                const SizedBox(width: AppSpacing.sm),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    '${reward.pointsRequired} pts',
                    style: textTheme.bodyMedium?.copyWith(
                      color: colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              reward.description.isEmpty
                  ? 'No description available.'
                  : reward.description,
              style: textTheme.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onRedeem,
                child: const Text('Redeem'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RewardsViewData {
  const _RewardsViewData({required this.customer, required this.rewards});

  final Customer? customer;
  final List<Reward> rewards;
}
