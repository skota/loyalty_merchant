import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:loyaltytruck/constants.dart';
import 'package:loyaltytruck/models/reward.dart';
import 'package:loyaltytruck/models/reward_detail.dart';
import 'package:loyaltytruck/services/redemption_service.dart';
import 'package:loyaltytruck/widgets/empty_state.dart';
import 'package:loyaltytruck/widgets/loading_state.dart';

class ConfirmRewardsPage extends StatefulWidget {
  const ConfirmRewardsPage({
    super.key,
    required this.deviceId,
    required this.rewardId,
    this.reward,
    this.redemptionService,
  });

  final String deviceId;
  final String rewardId;
  final Reward? reward;
  final RedemptionService? redemptionService;

  @override
  State<ConfirmRewardsPage> createState() => _ConfirmRewardsPageState();
}

class _ConfirmRewardsPageState extends State<ConfirmRewardsPage> {
  late final RedemptionService _redemptionService;
  late Future<_ConfirmRewardViewData> _futureData;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _redemptionService = widget.redemptionService ?? RedemptionService();
    _futureData = _loadData();
  }

  Future<_ConfirmRewardViewData> _loadData() async {
    final detailFuture = _redemptionService.fetchRewardDetail(
      widget.deviceId,
      widget.rewardId,
    );
    final rewardFuture = widget.reward != null
        ? Future<Reward>.value(widget.reward)
        : _loadReward();

    final results = await Future.wait<dynamic>([detailFuture, rewardFuture]);

    return _ConfirmRewardViewData(
      detail: results[0] as RewardDetail,
      reward: results[1] as Reward,
    );
  }

  Future<Reward> _loadReward() async {
    final rewards = await _redemptionService.fetchRewards(widget.deviceId);

    for (final reward in rewards) {
      if (reward.id.toString() == widget.rewardId) {
        return reward;
      }
    }

    throw Exception('Unable to load reward information');
  }

  void _retry() {
    setState(() {
      _futureData = _loadData();
    });
  }

  void _cancel() {
    context.go('/home');
  }

  Future<void> _redeem(_ConfirmRewardViewData data) async {
    if (_isSubmitting) {
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    final messenger = ScaffoldMessenger.of(context);

    try {
      await _redemptionService.redeemReward(
        customerId: data.detail.customerId,
        rewardId: data.detail.rewardId,
        loyaltyProgramId: data.reward.loyaltyProgramId,
        points: data.detail.pointsRequired,
      );

      if (!mounted) {
        return;
      }

      context.go('/home');
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Success. Points redeemed')),
        );
    } catch (_) {
      if (!mounted) {
        return;
      }

      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text('Unable to redeem points. Please try again.'),
          ),
        );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Confirm Reward')),
      body: FutureBuilder<_ConfirmRewardViewData>(
        future: _futureData,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const LoadingState(message: 'Loading reward details...');
          }

          if (snapshot.hasError) {
            return EmptyState(
              title: 'Unable to load reward',
              message:
                  'Check the connection and try again to confirm this redemption.',
              icon: Icons.error_outline,
              action: ElevatedButton(
                onPressed: _retry,
                child: const Text('Retry'),
              ),
            );
          }

          final data = snapshot.data;
          if (data == null) {
            return EmptyState(
              title: 'Reward unavailable',
              message: 'Unable to load this reward right now.',
              icon: Icons.card_giftcard_outlined,
              action: ElevatedButton(
                onPressed: _retry,
                child: const Text('Retry'),
              ),
            );
          }

          final textTheme = Theme.of(context).textTheme;
          final colorScheme = Theme.of(context).colorScheme;

          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              Text(
                data.detail.customerName,
                style: textTheme.headlineMedium?.copyWith(
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                'Current balance: ${data.detail.pointsBalance} pts.',
                style: textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Text(
                'You are redeeming ${data.detail.rewardName}. Go ahead?',
                style: textTheme.bodyLarge,
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isSubmitting ? null : _cancel,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.grey.shade700,
                        side: BorderSide(color: Colors.grey.shade400),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _isSubmitting ? null : () => _redeem(data),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colorScheme.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: _isSubmitting
                          ? const SizedBox(
                              height: 18,
                              width: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                          : const Text('Redeem'),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ConfirmRewardViewData {
  const _ConfirmRewardViewData({required this.detail, required this.reward});

  final RewardDetail detail;
  final Reward reward;
}
