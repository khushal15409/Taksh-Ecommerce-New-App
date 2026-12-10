import 'package:taksh_e_commerce/core/widgets/app_background.dart';
import 'package:taksh_e_commerce/core/widgets/app_toast.dart';
import 'package:flutter/material.dart';
import 'package:taksh_e_commerce/core/widgets/app_error_toast.dart';
import 'package:taksh_e_commerce/core/theme/home_design.dart';
import 'package:taksh_e_commerce/core/widgets/app_dialog.dart';

class WalletPage extends StatelessWidget {
  const WalletPage({super.key});

  static const Color _pageBackground = Color(0xFFF4F7F4);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppBackground.scaffold(context, _pageBackground),
      appBar: AppBar(
        title: Text(
          'My Gift Cards',
          style: HomeDesign.headerStrong.copyWith(fontSize: 17),
        ),
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        foregroundColor: HomeDesign.ink,
        shape: const Border(bottom: BorderSide(color: HomeDesign.line)),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Points Balance Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFFF1FAF3), Color(0xFFEAF6EE)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: HomeDesign.cardRadius,
                border: Border.all(
                  color: HomeDesign.brandGreen.withOpacity(0.2),
                ),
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
                  Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: HomeDesign.brandGreen.withOpacity(0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.account_balance_wallet_rounded,
                          color: HomeDesign.brandGreen,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        'Available Points',
                        style: HomeDesign.body.copyWith(
                          color: HomeDesign.ink,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text(
                    '1000',
                    style: HomeDesign.price.copyWith(
                      color: HomeDesign.brandGreen,
                      fontSize: 44,
                      height: 1.05,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Points',
                    style: HomeDesign.body.copyWith(
                      color: HomeDesign.inkSoft,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Withdraw and info, in a shadow card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: HomeDesign.cardRadius,
                border: Border.all(color: HomeDesign.line),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x14000000),
                    blurRadius: 18,
                    offset: Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Info row
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: HomeDesign.brandGreenSoft,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.info_outline_rounded,
                          color: HomeDesign.brandGreen,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Minimum 100 points required for withdrawal. Points will be converted to cash (1 Point = ₹1) and transferred to your registered bank account.',
                          style: HomeDesign.body.copyWith(fontSize: 12.5),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Withdraw Button
                  SizedBox(
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        _showWithdrawDialog(context);
                      },
                      icon: const Icon(Icons.account_balance_rounded, size: 22),
                      label: Text(
                        'Withdraw to Bank Account',
                        style: HomeDesign.headerStrong.copyWith(
                          fontSize: 15,
                          color: Colors.white,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: HomeDesign.brandGreen,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 0,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showWithdrawDialog(BuildContext context) {
    final TextEditingController amountController = TextEditingController();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AppAlertDialog(
          iconData: Icons.account_balance_wallet_rounded,
          centerContent: false,
          title: const Text('Withdraw Points'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Enter the amount of points you want to withdraw:',
                style: TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Points to withdraw',
                  hintText: 'Enter amount',
                  prefixIcon: Icon(
                    Icons.currency_rupee_rounded,
                    color: HomeDesign.brandGreen,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: HomeDesign.searchBorder),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: HomeDesign.searchBorder),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(
                      color: HomeDesign.brandGreen,
                      width: 1.6,
                    ),
                  ),
                  helperText: 'Available: 1000 points',
                ),
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.amber[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.amber[200]!),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline_rounded,
                      size: 16,
                      color: Colors.amber[900],
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Min: 100 points | Max: 1000 points',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.amber[900],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final amount = int.tryParse(amountController.text) ?? 0;
                if (amount < 100) {
                  AppErrorToast.show(context);
                } else if (amount > 1000) {
                  AppErrorToast.show(context);
                } else {
                  Navigator.of(context).pop();
                  AppToastMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Withdrawal request for $amount points submitted successfully',
                      ),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: HomeDesign.brandGreen,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Withdraw'),
            ),
          ],
        );
      },
    );
  }
}
