
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:tradeflow/providers/market_provider.dart';

import '../../core/theme/app_theme.dart';
import 'package:tradeflow/models/stock_model.dart';
import 'package:tradeflow/screens/orders/order_entry_screen.dart';

class StockDetailsScreen extends StatelessWidget {
 final Stock stock;

  const StockDetailsScreen({
    super.key,
    required this.stock,
  });

  @override
  Widget build(BuildContext context) {
    final isProfit = stock.changePaise >= 0;
    final changeColor = isProfit ? AppTheme.profit : AppTheme.loss;

    final marketProvider = context.watch<MarketProvider>();

    final currentStock = marketProvider.getStock(stock.symbol) ?? stock;

    return Scaffold(
      appBar: AppBar(
        title: Text(currentStock.symbol),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.star_border),
          ),
        ],
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Company name
            Text(
              currentStock.name,
              style: const TextStyle(
                color: AppTheme.secondaryText,
                fontSize: 14,
              ),
            ),

            const SizedBox(height: 12),

            // Current price
            Text(
              currentStock.formattedPrice,
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            // Price change
            Row(
              children: [
                Icon(
                  isProfit
                      ? Icons.trending_up
                      : Icons.trending_down,
                  color: changeColor,
                  size: 20,
                ),
                const SizedBox(width: 6),
                Text(
                  '${currentStock.formattedChange} '
                      '(${currentStock.changePercent.toStringAsFixed(2)}%)',
                  style: TextStyle(
                    color: changeColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 6),
                const Text(
                  'Today',
                  style: TextStyle(
                    color: AppTheme.secondaryText,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 28),

            // Chart section
            const Text(
              'Price Overview',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 16),

            Container(
              height: 220,
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Expanded(
                    child: CustomPaint(
                      size: Size.infinite,
                      painter: PriceChartPainter(
                        lineColor: changeColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Row(
                    mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                    children: [
                      Text('9:15 AM'),
                      Text('11:00 AM'),
                      Text('1:00 PM'),
                      Text('3:30 PM'),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 28),

            // Market information
            const Text(
              'Market Information',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 14),

            _infoRow('Previous Close', currentStock.formattedPrice),
            _infoRow('Current Price', currentStock.formattedPrice),
            _infoRow(
              'Change',
              currentStock.formattedChange,
              valueColor: changeColor,
            ),

            const SizedBox(height: 32),

            // Buy and Sell buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => OrderEntryScreen(stock: currentStock),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.profit,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        vertical: 16,
                      ),
                    ),
                    child: const Text('BUY'),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => OrderEntryScreen(stock: currentStock),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.loss,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        vertical: 16,
                      ),
                    ),
                    child: const Text('SELL'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(
      String title,
      String value, {
        Color? valueColor,
      }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppTheme.secondaryText,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}

// Temporary decorative chart.
// We will connect actual market price history later.
class PriceChartPainter extends CustomPainter {
  final Color lineColor;

  PriceChartPainter({required this.lineColor});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final points = [
      Offset(0, size.height * 0.70),
      Offset(size.width * 0.15, size.height * 0.55),
      Offset(size.width * 0.30, size.height * 0.65),
      Offset(size.width * 0.45, size.height * 0.35),
      Offset(size.width * 0.60, size.height * 0.45),
      Offset(size.width * 0.75, size.height * 0.20),
      Offset(size.width * 0.90, size.height * 0.30),
      Offset(size.width, size.height * 0.12),
    ];

    final path = Path()..moveTo(points[0].dx, points[0].dy);

    for (int i = 1; i < points.length; i++) {
      path.lineTo(points[i].dx, points[i].dy);
    }

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant PriceChartPainter oldDelegate) {
    return oldDelegate.lineColor != lineColor;
  }
}
