
import 'dart:async';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:tradeflow/data/demo_stocks.dart';
import 'package:tradeflow/models/stock_model.dart';

class MarketProvider extends ChangeNotifier {
  final Random _random = Random();

  late List<Stock> _stocks;

  Timer? _timer;

  MarketProvider() {
    _stocks = List<Stock>.from(DemoStocks.stocks);
    startMarketFeed();
  }

  List<Stock> get stocks => List.unmodifiable(_stocks);

  Stock? getStock(String symbol) {
    for (final stock in _stocks) {
      if (stock.symbol == symbol) return stock;
    }
    return null;
  }

  void startMarketFeed() {
    _timer?.cancel();

    _timer = Timer.periodic(
      const Duration(seconds: 1),
          (_) => updatePrices(),
    );
  }

  void updatePrices() {
    _stocks = _stocks.map((stock) {
      // Random price movement between -0.5% and +0.5%
      final movement = _random.nextInt(1001) - 500;

      // Convert percentage movement to paise.
      final priceChange = (stock.pricePaise * movement) ~/ 100000;

      final newPrice = max(
        1,
        stock.pricePaise + priceChange,
      );

      return Stock(
        symbol: stock.symbol,
        name: stock.name,
        pricePaise: newPrice,
        changePaise: newPrice - stock.pricePaise,
      );
    }).toList();

    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}
