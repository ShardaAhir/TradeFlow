
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:tradeflow/core/theme/app_theme.dart';
import 'package:tradeflow/models/order_model.dart';
import 'package:tradeflow/models/stock_model.dart';
import 'package:tradeflow/providers/holdings_provider.dart';
import 'package:tradeflow/providers/order_provider.dart';
import 'package:tradeflow/providers/wallet_provider.dart';


class OrderEntryScreen extends StatefulWidget {
  final Stock stock;

  const OrderEntryScreen({
    super.key,
    required this.stock,
  });

  @override
  State<OrderEntryScreen> createState() =>
      _OrderEntryScreenState();
}

class _OrderEntryScreenState extends State<OrderEntryScreen> {
  TradeOrderType selectedOrder = TradeOrderType.buy;

  final TextEditingController quantityController =
  TextEditingController(text: '1');

  int get quantity {
    return int.tryParse(quantityController.text) ?? 0;
  }

  int get totalOrderValuePaise {
    return widget.stock.pricePaise * quantity;
  }

  @override
  void dispose() {
    quantityController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isBuy = selectedOrder == TradeOrderType.buy;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Place Order'),
      ),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Stock information
            Text(
              widget.stock.symbol,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 5),

            Text(
              widget.stock.name,
              style: const TextStyle(
                color: AppTheme.secondaryText,
              ),
            ),

            const SizedBox(height: 12),

            Text(
              widget.stock.formattedPrice,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 30),

            // Buy / Sell selection
            Row(
              children: [
                Expanded(
                  child: _orderButton(
                    title: 'BUY',
                    type: TradeOrderType.buy,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _orderButton(
                    title: 'SELL',
                    type: TradeOrderType.sell,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 30),

            const Text(
              'Quantity',
              style: TextStyle(
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 10),

            TextField(
              controller: quantityController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                hintText: 'Enter quantity',
                prefixIcon: Icon(Icons.numbers),
              ),
              onChanged: (_) => setState(() {}),
            ),

            const SizedBox(height: 25),

            // Order summary
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppTheme.surface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  _summaryRow(
                    'Price per share',
                    widget.stock.formattedPrice,
                  ),
                  const SizedBox(height: 15),
                  _summaryRow(
                    'Quantity',
                    '$quantity',
                  ),
                  const Divider(height: 25),
                  _summaryRow(
                    'Total amount',
                    '₹${(totalOrderValuePaise / 100).toStringAsFixed(2)}',
                    isBold: true,
                  ),
                ],
              ),
            ),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: quantity > 0
                    ? () {
                  final error = context.read<OrderProvider>().placeOrder(
                    stock: widget.stock,
                    quantity: quantity,
                    type: selectedOrder,
                    walletProvider: context.read<WalletProvider>(),
                    holdingsProvider: context.read<HoldingsProvider>(),
                  );

                  if (error != null) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(error)),
                    );
                    return;
                  }

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '${selectedOrder.name.toUpperCase()} order placed successfully!',
                      ),
                    ),
                  );

                  Navigator.pop(context);
                }
                    : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor:
                  isBuy ? AppTheme.profit : AppTheme.loss,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 17),
                ),
                child: Text(
                  'PLACE ${isBuy ? 'BUY' : 'SELL'} ORDER',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _orderButton({
    required String title,
    required TradeOrderType type,
  }) {
    final selected = selectedOrder == type;
    final color = type == TradeOrderType.buy
        ? AppTheme.profit
        : AppTheme.loss;

    return ElevatedButton(
      onPressed: () {
        setState(() {
          selectedOrder = type;
        });
      },
      style: ElevatedButton.styleFrom(
        backgroundColor:
        selected ? color : AppTheme.surface,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 15),
      ),
      child: Text(title),
    );
  }

  Widget _summaryRow(
      String title,
      String value, {
        bool isBold = false,
      }) {
    return Row(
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
            fontWeight:
            isBold ? FontWeight.bold : FontWeight.normal,
            fontSize: isBold ? 16 : 14,
          ),
        ),
      ],
    );
  }
}
