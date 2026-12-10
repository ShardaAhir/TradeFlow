
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:tradeflow/core/theme/app_theme.dart';
import 'package:tradeflow/providers/wallet_provider.dart';

class WalletScreen extends StatelessWidget {
  const WalletScreen({super.key});

  String formatRupees(int paise) {
    return '₹${(paise / 100).toStringAsFixed(2)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Wallet',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Consumer<WalletProvider>(
        builder: (context, provider, child) {
          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [
                        Color(0xFF5141A5),
                        Color(0xFF242044),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.account_balance_wallet,
                        size: 32,
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'Available Balance',
                        style: TextStyle(
                          color: Colors.white70,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        formatRupees(provider.balancePaise),
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 25),
                const Text(
                  'Wallet Information',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Card(
                  child: ListTile(
                    leading: const Icon(
                      Icons.trending_up,
                      color: AppTheme.profit,
                    ),
                    title: const Text('Trading Mode'),
                    subtitle: const Text('Simulated trading'),
                  ),
                ),
                Card(
                  child: ListTile(
                    leading: const Icon(
                      Icons.security,
                      color: AppTheme.primary,
                    ),
                    title: const Text('Account Type'),
                    subtitle: const Text('Demo account'),
                  ),
                ),
                const SizedBox(height: 15),
                const Text(
                  'This is a virtual wallet. No real money '
                      'is deposited or withdrawn.',
                  style: TextStyle(
                    color: AppTheme.secondaryText,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
