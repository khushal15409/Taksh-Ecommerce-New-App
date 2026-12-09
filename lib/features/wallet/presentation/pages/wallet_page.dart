import 'package:taksh_e_commerce/core/widgets/app_toast.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:taksh_e_commerce/core/theme/app_colors.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/core/widgets/app_error_toast.dart';
import 'package:taksh_e_commerce/features/wallet/domain/entities/bank_account.dart';
import 'package:taksh_e_commerce/features/wallet/domain/entities/wallet_summary.dart';
import 'package:taksh_e_commerce/features/wallet/domain/entities/withdrawal_response.dart';
import 'package:taksh_e_commerce/features/wallet/presentation/cubit/wallet_cubit.dart';
import 'package:taksh_e_commerce/features/wallet/presentation/cubit/wallet_state.dart';

/// Light page background behind the wallet's shadow cards.
const Color _kWalletPageBg = Color(0xFFF4F7F4);

/// Soft card shadow shared by the wallet's white cards.
const List<BoxShadow> _kWalletCardShadow = [
  BoxShadow(color: Color(0x14000000), blurRadius: 18, offset: Offset(0, 6)),
];

/// White rounded shadow card with a thin line border.
BoxDecoration _walletCardDecoration() => BoxDecoration(
      color: Colors.white,
      borderRadius: HomeDesign.cardRadius,
      border: Border.all(color: HomeDesign.line),
      boxShadow: _kWalletCardShadow,
    );

/// Wallet page showing points balance, reward formula, and withdrawal
class WalletPage extends StatelessWidget {
  const WalletPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _kWalletPageBg,
      appBar: AppBar(
        title: Text(
          'My Wallet',
          style: HomeDesign.headerStrong.copyWith(fontSize: 17),
        ),
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        foregroundColor: HomeDesign.ink,
        iconTheme: const IconThemeData(color: HomeDesign.ink),
      ),
      body: BlocConsumer<WalletCubit, WalletState>(
        listener: (context, state) {
          if (state is WalletError) {
            AppErrorToast.show(context);
          }
          if (state is WalletWithdrawalSuccess) {
            _showWithdrawalSuccessDialog(context, state.withdrawal);
          }
        },
        builder: (context, state) {
          if (state is WalletLoading) {
            return const _WalletLoadingView();
          }
          if (state is WalletLoaded) {
            return _WalletContentView(
              summary: state.summary,
              bankAccounts: state.bankAccounts,
              isWithdrawing: false,
            );
          }
          if (state is WalletWithdrawalInProgress) {
            return _WalletContentView(
              summary: state.summary,
              bankAccounts: state.bankAccounts,
              isWithdrawing: true,
            );
          }
          if (state is WalletWithdrawalSuccess) {
            return _WalletContentView(
              summary: state.summary,
              bankAccounts: state.bankAccounts,
              isWithdrawing: false,
            );
          }
          if (state is WalletError) {
            return _WalletErrorView(
              message: state.message,
              onRetry: () => context.read<WalletCubit>().loadWallet(),
            );
          }
          // WalletInitial — trigger load
          return const _WalletLoadingView();
        },
      ),
    );
  }

  void _showWithdrawalSuccessDialog(
    BuildContext context,
    WithdrawalResponse withdrawal,
  ) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(22, 26, 22, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Success icon with animated gradient
              Container(
                width: 80,
                height: 80,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: HomeDesign.brandGreenSoft,
                ),
                child: const Icon(
                  Icons.check_circle_rounded,
                  color: HomeDesign.brandGreen,
                  size: 48,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Withdrawal Submitted!',
                style: HomeDesign.headerStrong.copyWith(fontSize: 19),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'Your withdrawal of ${withdrawal.points} points '
                '(₹${withdrawal.amountRupees}) has been submitted '
                'successfully.',
                style: HomeDesign.body.copyWith(height: 1.5),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.amber.shade50,
                  borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
                  border: Border.all(color: Colors.amber.shade200),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.schedule_rounded, size: 14, color: Colors.amber[800]),
                    const SizedBox(width: 6),
                    Text(
                      'Status: ${withdrawal.status.toUpperCase()}',
                      style: HomeDesign.caption.copyWith(
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                        color: Colors.amber[800],
                      ),
                    ),
                  ],
                ),
              ),
              if (withdrawal.bankDetail != null) ...[
                const SizedBox(height: 16),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: HomeDesign.tint(0),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: HomeDesign.line),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'To: ${withdrawal.bankDetail!.bankName}',
                        style: HomeDesign.productName,
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'A/C: ${withdrawal.bankDetail!.accountNumber}',
                        style: HomeDesign.caption,
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.of(dialogContext).pop();
                    // Reload wallet to get updated balance
                    context.read<WalletCubit>().loadWallet();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: HomeDesign.brandGreen,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                  child: const Text(
                    'Done',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Loading View ────────────────────────────────────────────────────────────

class _WalletLoadingView extends StatelessWidget {
  const _WalletLoadingView();

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
      child: Column(
        children: [
          // Shimmer balance card
          Container(
            width: double.infinity,
            height: 180,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              color: HomeDesign.brandGreenSoft,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 90,
                  decoration: BoxDecoration(
                    borderRadius: HomeDesign.cardRadius,
                    color: HomeDesign.line,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  height: 90,
                  decoration: BoxDecoration(
                    borderRadius: HomeDesign.cardRadius,
                    color: HomeDesign.line,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            height: 100,
            decoration: BoxDecoration(
              borderRadius: HomeDesign.cardRadius,
              color: HomeDesign.line,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            height: 52,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: HomeDesign.line,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Error View ──────────────────────────────────────────────────────────────

class _WalletErrorView extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _WalletErrorView({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
          decoration: _walletCardDecoration(),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: HomeDesign.brandGreenSoft,
                ),
                child: const Icon(
                  Icons.error_outline_rounded,
                  color: HomeDesign.brandGreen,
                  size: 40,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Oops! Something went wrong',
                style: HomeDesign.headerStrong.copyWith(fontSize: 18),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                message,
                style: HomeDesign.body.copyWith(height: 1.5),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh_rounded, size: 20),
                  label: const Text(
                    'Try Again',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: HomeDesign.brandGreen,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Main Content View ───────────────────────────────────────────────────────

class _WalletContentView extends StatelessWidget {
  final WalletSummary summary;
  final List<BankAccount> bankAccounts;
  final bool isWithdrawing;

  const _WalletContentView({
    required this.summary,
    required this.bankAccounts,
    required this.isWithdrawing,
  });

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () => context.read<WalletCubit>().loadWallet(),
      color: HomeDesign.brandGreen,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Balance Card ──
            _BalanceCard(summary: summary),
            const SizedBox(height: 12),

            // ── Stats Row ──
            _StatsRow(summary: summary),
            const SizedBox(height: 12),

            // ── Reward Info Card ──
            _RewardInfoCard(summary: summary),
            const SizedBox(height: 16),

            // ── Withdraw Button ──
            _WithdrawButton(
              summary: summary,
              bankAccounts: bankAccounts,
              isWithdrawing: isWithdrawing,
            ),
            const SizedBox(height: 12),

            // ── Info Note ──
            _InfoNote(summary: summary),
          ],
        ),
      ),
    );
  }
}

// ─── Balance Card ────────────────────────────────────────────────────────────

class _BalanceCard extends StatelessWidget {
  final WalletSummary summary;

  const _BalanceCard({required this.summary});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFF1FAF3), Color(0xFFEAF6EE)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: HomeDesign.brandGreen.withOpacity(0.2)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 18,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header row
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: HomeDesign.brandGreen.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.account_balance_wallet_rounded,
                  color: HomeDesign.brandGreen,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Total Balance',
                  style: HomeDesign.body.copyWith(
                    color: HomeDesign.inkSoft,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                  ),
                ),
              ),
              // Points badge
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
                  border: Border.all(
                    color: HomeDesign.brandGreen.withOpacity(0.25),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.stars_rounded,
                      color: HomeDesign.starYellow,
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '1 pt = ₹${summary.rupeesPerPoint}',
                      style: HomeDesign.caption.copyWith(
                        color: HomeDesign.brandGreen,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          // Points number
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                '${summary.balancePoints}',
                style: HomeDesign.price.copyWith(
                  color: HomeDesign.brandGreen,
                  fontSize: 46,
                  fontWeight: FontWeight.w900,
                  height: 1.0,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(width: 8),
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Text(
                  'points',
                  style: HomeDesign.body.copyWith(
                    color: HomeDesign.inkSoft,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '≈ ₹${summary.balanceRupeesEquivalent}',
            style: HomeDesign.body.copyWith(
              color: HomeDesign.ink,
              fontSize: 15.5,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Stats Row ───────────────────────────────────────────────────────────────

class _StatsRow extends StatelessWidget {
  final WalletSummary summary;

  const _StatsRow({required this.summary});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _StatCard(
            icon: Icons.check_circle_outline_rounded,
            iconColor: HomeDesign.brandGreen,
            bgColor: HomeDesign.brandGreenSoft,
            valueColor: HomeDesign.brandGreen,
            label: 'Available',
            value: '${summary.availablePoints}',
            subtitle: '≈ ₹${summary.availableRupeesEquivalent}',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _StatCard(
            icon: Icons.schedule_rounded,
            iconColor: HomeDesign.discountRed,
            bgColor: HomeDesign.discountRed.withOpacity(0.08),
            valueColor: HomeDesign.discountRed,
            label: 'Pending',
            value: '${summary.pendingWithdrawalPoints}',
            subtitle: 'In withdrawal',
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color bgColor;
  final String label;
  final String value;
  final String subtitle;
  final Color valueColor;

  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.bgColor,
    required this.label,
    required this.value,
    required this.subtitle,
    this.valueColor = HomeDesign.ink,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _walletCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: bgColor,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: iconColor, size: 16),
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: HomeDesign.caption.copyWith(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: HomeDesign.inkSoft,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            '$value pts',
            style: HomeDesign.price.copyWith(
              fontSize: 21,
              color: valueColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: HomeDesign.caption,
          ),
        ],
      ),
    );
  }
}

// ─── Reward Info Card ────────────────────────────────────────────────────────

class _RewardInfoCard extends StatelessWidget {
  final WalletSummary summary;

  const _RewardInfoCard({required this.summary});

  @override
  Widget build(BuildContext context) {
    final reward = summary.orderReward;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: _walletCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  color: HomeDesign.brandGreenSoft,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.emoji_events_rounded,
                  color: HomeDesign.brandGreen,
                  size: 18,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'How You Earn Points',
                  style: HomeDesign.headerStrong,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Simple explanation
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: HomeDesign.tint(1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: HomeDesign.line),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.card_giftcard_rounded,
                  size: 18,
                  color: HomeDesign.orange,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Earn 1 point for every ₹100 you spend on orders',
                    style: HomeDesign.productName.copyWith(
                      fontSize: 14,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Example
          if (reward.example.isNotEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: HomeDesign.brandGreenSoft,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: HomeDesign.searchBorder),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.lightbulb_outline_rounded,
                    size: 18,
                    color: HomeDesign.brandGreen,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      reward.example,
                      style: HomeDesign.body.copyWith(
                        fontSize: 13,
                        color: HomeDesign.quickTagInk,
                      ),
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

// ─── Withdraw Button ─────────────────────────────────────────────────────────

class _WithdrawButton extends StatelessWidget {
  final WalletSummary summary;
  final List<BankAccount> bankAccounts;
  final bool isWithdrawing;

  const _WithdrawButton({
    required this.summary,
    required this.bankAccounts,
    required this.isWithdrawing,
  });

  @override
  Widget build(BuildContext context) {
    final canWithdraw = summary.canWithdraw;

    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton(
        onPressed: isWithdrawing || !canWithdraw
            ? null
            : () => _showWithdrawBottomSheet(context),
        style: ElevatedButton.styleFrom(
          backgroundColor: HomeDesign.brandGreen,
          disabledBackgroundColor: HomeDesign.line,
          foregroundColor: Colors.white,
          disabledForegroundColor: HomeDesign.inkMuted,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: 0,
        ),
        child: isWithdrawing
            ? const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  ),
                  SizedBox(width: 12),
                  Text(
                    'Processing...',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800),
                  ),
                ],
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.account_balance_rounded, size: 20),
                  const SizedBox(width: 10),
                  Text(
                    canWithdraw
                        ? 'Withdraw to Bank Account'
                        : 'Minimum ${summary.minWithdrawalPoints} pts required',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  void _showWithdrawBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BlocProvider.value(
        value: context.read<WalletCubit>(),
        child: _WithdrawBottomSheet(
          summary: summary,
          bankAccounts: bankAccounts,
        ),
      ),
    );
  }
}

// ─── Info Note ───────────────────────────────────────────────────────────────

class _InfoNote extends StatelessWidget {
  final WalletSummary summary;

  const _InfoNote({required this.summary});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: _walletCardDecoration(),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: const BoxDecoration(
              color: HomeDesign.brandGreenSoft,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.info_outline_rounded,
              color: HomeDesign.brandGreen,
              size: 17,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Minimum ${summary.minWithdrawalPoints} points required for withdrawal. '
              'Maximum 1000 points per request. '
              'Points are converted at ₹${summary.rupeesPerPoint} per point '
              'and transferred to your bank account.',
              style: HomeDesign.body.copyWith(
                fontSize: 12.5,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Withdraw Bottom Sheet ───────────────────────────────────────────────────

class _WithdrawBottomSheet extends StatefulWidget {
  final WalletSummary summary;
  final List<BankAccount> bankAccounts;

  const _WithdrawBottomSheet({
    required this.summary,
    required this.bankAccounts,
  });

  @override
  State<_WithdrawBottomSheet> createState() => _WithdrawBottomSheetState();
}

class _WithdrawBottomSheetState extends State<_WithdrawBottomSheet> {
  final _pointsController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  BankAccount? _selectedAccount;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    if (widget.bankAccounts.isNotEmpty) {
      _selectedAccount = widget.bankAccounts.first;
    }
  }

  @override
  void dispose() {
    _pointsController.dispose();
    super.dispose();
  }

  int get _minPoints => widget.summary.minWithdrawalPoints;
  int get _maxPoints => widget.summary.maxWithdrawalPoints;

  String? _validatePoints(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Please enter points to withdraw';
    }
    final points = int.tryParse(value.trim());
    if (points == null) return 'Enter a valid number';
    if (points < _minPoints) return 'Minimum $_minPoints points required';
    if (points > _maxPoints) {
      if (widget.summary.availablePoints < 1000) {
        return 'You only have ${widget.summary.availablePoints} available points';
      }
      return 'Maximum 1000 points per request';
    }
    return null;
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedAccount == null) {
      AppToastMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please select a bank account'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
      return;
    }

    final points = int.parse(_pointsController.text.trim());

    setState(() => _isSubmitting = true);

    context.read<WalletCubit>().submitWithdrawal(
      points: points,
      bankDetailId: _selectedAccount!.id,
    );

    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Drag handle
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: HomeDesign.line,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),

                  // Title
                  Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: const BoxDecoration(
                          color: HomeDesign.brandGreenSoft,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.account_balance_rounded,
                          color: HomeDesign.brandGreen,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Withdraw Points',
                          style: HomeDesign.headerStrong.copyWith(fontSize: 19),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close_rounded, size: 22),
                        color: HomeDesign.inkMuted,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Available points info
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: HomeDesign.brandGreenSoft,
                      borderRadius: BorderRadius.circular(HomeDesign.radiusPill),
                      border: Border.all(color: HomeDesign.searchBorder),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.check_circle_outline_rounded,
                          size: 18,
                          color: HomeDesign.brandGreen,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Available: ${widget.summary.availablePoints} points '
                          '(≈ ₹${widget.summary.availableRupeesEquivalent})',
                          style: HomeDesign.productName.copyWith(
                            fontSize: 13,
                            color: HomeDesign.quickTagInk,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Points input
                  Text(
                    'Points to Withdraw',
                    style: HomeDesign.productName.copyWith(fontSize: 14),
                  ),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _pointsController,
                    keyboardType: TextInputType.number,
                    validator: _validatePoints,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(5),
                    ],
                    style: HomeDesign.price.copyWith(fontSize: 18),
                    decoration: InputDecoration(
                      hintText: 'Enter points',
                      hintStyle: HomeDesign.searchHint,
                      prefixIcon: const Padding(
                        padding: EdgeInsets.only(left: 14, right: 8),
                        child: Icon(
                          Icons.stars_rounded,
                          color: HomeDesign.brandGreen,
                          size: 22,
                        ),
                      ),
                      prefixIconConstraints: const BoxConstraints(
                        minWidth: 0,
                        minHeight: 0,
                      ),
                      helperText:
                          'Min: $_minPoints  •  Max: $_maxPoints points',
                      helperStyle: HomeDesign.caption.copyWith(fontSize: 12),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide:
                            const BorderSide(color: HomeDesign.searchBorder),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide:
                            const BorderSide(color: HomeDesign.searchBorder),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: HomeDesign.brandGreen,
                          width: 1.6,
                        ),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide:
                            const BorderSide(color: HomeDesign.discountRed),
                      ),
                      focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: HomeDesign.discountRed,
                          width: 1.6,
                        ),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Bank account selector
                  Text(
                    'Bank Account',
                    style: HomeDesign.productName.copyWith(fontSize: 14),
                  ),
                  const SizedBox(height: 8),

                  if (widget.bankAccounts.isEmpty)
                    _NoBankAccountsCard()
                  else
                    _BankAccountDropdown(
                      accounts: widget.bankAccounts,
                      selected: _selectedAccount,
                      onChanged: (account) {
                        setState(() => _selectedAccount = account);
                      },
                    ),

                  const SizedBox(height: 24),

                  // Confirm button
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: widget.bankAccounts.isEmpty || _isSubmitting
                          ? null
                          : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: HomeDesign.brandGreen,
                        disabledBackgroundColor: HomeDesign.line,
                        foregroundColor: Colors.white,
                        disabledForegroundColor: HomeDesign.inkMuted,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 0,
                      ),
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.5,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                          : const Text(
                              'Confirm Withdrawal',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                    ),
                  ),

                  // Bottom safe area
                  SizedBox(height: MediaQuery.of(context).padding.bottom + 8),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ─── No Bank Accounts Card ──────────────────────────────────────────────────

class _NoBankAccountsCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.amber.shade50,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.amber.shade200),
      ),
      child: Column(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.account_balance_rounded,
              size: 26,
              color: Colors.amber[800],
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'No Bank Accounts Found',
            style: HomeDesign.headerStrong.copyWith(
              fontSize: 15,
              color: Colors.amber[900],
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Please add a bank account from your profile to withdraw points.',
            style: HomeDesign.body.copyWith(
              fontSize: 13,
              color: Colors.amber[900],
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

// ─── Bank Account Dropdown ──────────────────────────────────────────────────

class _BankAccountDropdown extends StatelessWidget {
  final List<BankAccount> accounts;
  final BankAccount? selected;
  final ValueChanged<BankAccount?> onChanged;

  const _BankAccountDropdown({
    required this.accounts,
    required this.selected,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: HomeDesign.searchBorder),
        color: Colors.white,
      ),
      child: DropdownButtonFormField<int>(
        initialValue: selected?.id,
        onChanged: (id) {
          final account = accounts.firstWhere((a) => a.id == id);
          onChanged(account);
        },
        decoration: InputDecoration(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 4,
          ),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide:
                const BorderSide(color: HomeDesign.brandGreen, width: 1.6),
          ),
        ),
        icon: const Icon(
          Icons.keyboard_arrow_down_rounded,
          color: HomeDesign.inkMuted,
        ),
        isExpanded: true,
        dropdownColor: Colors.white,
        borderRadius: BorderRadius.circular(14),
        items: accounts.map((account) {
          return DropdownMenuItem<int>(
            value: account.id,
            child: Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: const BoxDecoration(
                    color: HomeDesign.brandGreenSoft,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.account_balance_rounded,
                    size: 16,
                    color: HomeDesign.brandGreen,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        account.bankName,
                        style: HomeDesign.productName.copyWith(fontSize: 14),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        '${account.accountHolderName} • ${account.accountNumber}',
                        style: HomeDesign.caption.copyWith(fontSize: 11),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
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
