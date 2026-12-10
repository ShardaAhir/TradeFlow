
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'package:tradeflow/data/demo_stocks.dart';
import 'package:tradeflow/models/holding_model.dart';
import 'package:tradeflow/models/stock_model.dart';
import 'package:tradeflow/providers/holdings_provider.dart';
import 'package:tradeflow/core/theme/app_theme.dart';
import 'package:tradeflow/providers/market_provider.dart';

class HoldingsScreen extends StatelessWidget {
  const HoldingsScreen({super.key});


  Stock? findStock(String symbol) {
    for (final stock in DemoStocks.stocks) {
      if (stock.symbol == symbol) return stock;
    }
    return null;
  }

  String formatRupees(int paise) {
    return '₹${(paise / 100).toStringAsFixed(2)}';
  }

  @override
  Widget build(BuildContext context) {
    final marketProvider = context.watch<MarketProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Holdings',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Consumer<HoldingsProvider>(
        builder: (context, provider, child) {
          final holdings = provider.holdings;

          if (holdings.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.account_balance_wallet_outlined,
                    size: 65,
                    color: AppTheme.secondaryText,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'No holdings yet',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Buy stocks to see them here.',
                    style: TextStyle(
                      color: AppTheme.secondaryText,
                    ),
                  ),
                ],
              ),
            );
          }

          int totalInvested = 0;
          int currentValue = 0;

          for (final holding in holdings) {
            final stock = marketProvider.getStock(holding.symbol);

            totalInvested += holding.investedValuePaise;

            currentValue += holding.quantity *
                (stock?.pricePaise ??
                    holding.averageBuyPricePaise);
          }

          final profitLoss = currentValue - totalInvested;

          final profitPercentage = totalInvested == 0
              ? 0.0
              : (profitLoss / totalInvested) * 100;

          final isProfit = profitLoss >= 0;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // Portfolio summary
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF29234F),
                      Color(0xFF151F32),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Current Portfolio Value',
                      style: TextStyle(
                        color: AppTheme.secondaryText,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      formatRupees(currentValue),
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: _SummaryItem(
                            title: 'Invested',
                            value: formatRupees(totalInvested),
                          ),
                        ),
                        Expanded(
                          child: _SummaryItem(
                            title: 'Total P&L',
                            value:
                            '${isProfit ? '+' : '-'}${formatRupees(profitLoss.abs())}',
                            valueColor: isProfit
                                ? AppTheme.profit
                                : AppTheme.loss,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: isProfit
                            ? AppTheme.profit.withValues(alpha: 0.15)
                            : AppTheme.loss.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${isProfit ? '+' : ''}${profitPercentage.toStringAsFixed(2)}%',
                        style: TextStyle(
                          color: isProfit
                              ? AppTheme.profit
                              : AppTheme.loss,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Your Stocks',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${holdings.length} stocks',
                    style: const TextStyle(
                      color: AppTheme.secondaryText,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              ...holdings.map((holding) {
                final stock = marketProvider.getStock(holding.symbol);

                final livePrice = stock?.pricePaise ??
                    holding.averageBuyPricePaise;

                final invested =
                    holding.investedValuePaise;

                final current =
                    holding.quantity * livePrice;

                final pnl = current - invested;

                return _HoldingCard(
                  holding: holding,
                  currentPrice: livePrice,
                  invested: invested,
                  currentValue: current,
                  profitLoss: pnl,
                  formatRupees: formatRupees,
                );
              }),
            ],
          );
        },
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final String title;
  final String value;
  final Color? valueColor;

  const _SummaryItem({
    required this.title,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppTheme.secondaryText,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}

class _HoldingCard extends StatelessWidget {
  final Holding holding;
  final int currentPrice;
  final int invested;
  final int currentValue;
  final int profitLoss;
  final String Function(int) formatRupees;

  const _HoldingCard({
    required this.holding,
    required this.currentPrice,
    required this.invested,
    required this.currentValue,
    required this.profitLoss,
    required this.formatRupees,
  });

  @override
  Widget build(BuildContext context) {
    final isProfit = profitLoss >= 0;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppTheme.primary.withValues(alpha: 0.15),
                  child: const Icon(
                    Icons.show_chart,
                    color: AppTheme.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        holding.symbol,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        holding.stockName,
                        style: const TextStyle(
                          color: AppTheme.secondaryText,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${isProfit ? '+' : '-'}${formatRupees(profitLoss.abs())}',
                  style: TextStyle(
                    color: isProfit
                        ? AppTheme.profit
                        : AppTheme.loss,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const Divider(height: 24),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _DetailItem(
                  title: 'Quantity',
                  value: '${holding.quantity}',
                ),
                _DetailItem(
                  title: 'Avg. Price',
                  value: formatRupees(
                    holding.averageBuyPricePaise,
                  ),
                ),
                _DetailItem(
                  title: 'LTP',
                  value: formatRupees(currentPrice),
                ),
              ],
            ),

            const SizedBox(height: 16),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _DetailItem(
                  title: 'Invested',
                  value: formatRupees(invested),
                ),
                _DetailItem(
                  title: 'Current Value',
                  value: formatRupees(currentValue),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailItem extends StatelessWidget {
  final String title;
  final String value;

  const _DetailItem({
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppTheme.secondaryText,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ],
    );
  }
}
