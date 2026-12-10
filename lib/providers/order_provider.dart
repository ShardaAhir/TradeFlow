
import 'package:material_ui/material_ui.dart';
import 'package:tradeflow/models/order_model.dart';
import 'package:tradeflow/models/stock_model.dart';
import 'package:tradeflow/providers/wallet_provider.dart';
import 'package:tradeflow/providers/holdings_provider.dart';
import 'package:tradeflow/services/local_storage_service.dart';

class OrderProvider extends ChangeNotifier {
  final LocalStorageService storage;

  final List<TradeOrder> _orders = [];

  OrderProvider(this.storage) {
    _loadOrders();
  }

  List<TradeOrder> get orders => List.unmodifiable(_orders);

  int get totalOrders => _orders.length;

  void _loadOrders() {
    for (final item in storage.loadOrders()) {
      _orders.add(
        TradeOrder(
          id: item['id'] as int,
          symbol: item['symbol'] as String,
          stockName: item['stockName'] as String,
          type: TradeOrderType.values[
          item['type'] as int
          ],
          quantity: item['quantity'] as int,
          pricePaise: item['pricePaise'] as int,
          totalValuePaise: item['totalValuePaise'] as int,
          createdAt: DateTime.parse(
            item['createdAt'] as String,
          ),
        ),
      );
    }

    _orders.sort(
          (a, b) => b.createdAt.compareTo(a.createdAt),
    );
  }

  void _saveOrders() {
    final data = _orders.map((order) {
      return {
        'id': order.id,
        'symbol': order.symbol,
        'stockName': order.stockName,
        'type': order.type.index,
        'quantity': order.quantity,
        'pricePaise': order.pricePaise,
        'totalValuePaise': order.totalValuePaise,
        'createdAt': order.createdAt.toIso8601String(),
      };
    }).toList();

    storage.saveOrders(data);
  }

  String? placeOrder({
    required Stock stock,
    required int quantity,
    required TradeOrderType type,
    required WalletProvider walletProvider,
    required HoldingsProvider holdingsProvider,
  }) {
    if (quantity <= 0) {
      return 'Please enter a valid quantity.';
    }

    if (stock.pricePaise <= 0) {
      return 'Invalid stock price.';
    }

    final totalValuePaise = stock.pricePaise * quantity;

    if (type == TradeOrderType.buy) {
      if (totalValuePaise > walletProvider.balancePaise) {
        return 'Insufficient wallet balance.';
      }

      walletProvider.debit(totalValuePaise);
      holdingsProvider.addHolding(stock, quantity);
    } else {
      final availableQuantity =
      holdingsProvider.getQuantity(stock.symbol);

      if (quantity > availableQuantity) {
        return 'Insufficient shares to sell.';
      }

      final removed = holdingsProvider.removeHolding(
        stock.symbol,
        quantity,
      );

      if (!removed) {
        return 'Unable to process sell order.';
      }

      walletProvider.credit(totalValuePaise);
    }

    final order = TradeOrder(
      id: _orders.isEmpty
          ? 1
          : _orders.first.id + 1,
      symbol: stock.symbol,
      stockName: stock.name,
      type: type,
      quantity: quantity,
      pricePaise: stock.pricePaise,
      totalValuePaise: totalValuePaise,
      createdAt: DateTime.now(),
    );

    _orders.insert(0, order);

    _saveOrders();
    notifyListeners();

    return null;
  }
}
