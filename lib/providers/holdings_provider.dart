
import 'package:material_ui/material_ui.dart';
import 'package:tradeflow/models/holding_model.dart';
import 'package:tradeflow/models/stock_model.dart';
import 'package:tradeflow/services/local_storage_service.dart';

class HoldingsProvider extends ChangeNotifier {
  final LocalStorageService storage;

  final Map<String, Holding> _holdings = {};

  HoldingsProvider(this.storage) {
    _loadHoldings();
  }

  List<Holding> get holdings => _holdings.values.toList();

  int get totalHoldingsCount => _holdings.length;

  int get totalInvestedPaise {
    return _holdings.values.fold(
      0,
          (total, holding) => total + holding.investedValuePaise,
    );
  }

  Holding? getHolding(String symbol) => _holdings[symbol];

  int getQuantity(String symbol) =>
      _holdings[symbol]?.quantity ?? 0;

  void _loadHoldings() {
    for (final item in storage.loadHoldings()) {
      final holding = Holding(
        symbol: item['symbol'] as String,
        stockName: item['stockName'] as String,
        quantity: item['quantity'] as int,
        averageBuyPricePaise:
        item['averageBuyPricePaise'] as int,
      );

      _holdings[holding.symbol] = holding;
    }
  }

  void _saveHoldings() {
    final data = _holdings.values.map((holding) {
      return {
        'symbol': holding.symbol,
        'stockName': holding.stockName,
        'quantity': holding.quantity,
        'averageBuyPricePaise':
        holding.averageBuyPricePaise,
      };
    }).toList();

    storage.saveHoldings(data);
  }

  void addHolding(Stock stock, int quantity) {
    if (quantity <= 0) return;

    final existing = _holdings[stock.symbol];

    if (existing == null) {
      _holdings[stock.symbol] = Holding(
        symbol: stock.symbol,
        stockName: stock.name,
        quantity: quantity,
        averageBuyPricePaise: stock.pricePaise,
      );
    } else {
      final oldInvestment =
          existing.quantity * existing.averageBuyPricePaise;

      final newInvestment = quantity * stock.pricePaise;

      final totalQuantity = existing.quantity + quantity;

      final averagePrice =
          (oldInvestment + newInvestment) ~/ totalQuantity;

      _holdings[stock.symbol] = existing.copyWith(
        quantity: totalQuantity,
        averageBuyPricePaise: averagePrice,
      );
    }

    _saveHoldings();
    notifyListeners();
  }

  bool removeHolding(String symbol, int quantity) {
    final existing = _holdings[symbol];

    if (existing == null ||
        quantity <= 0 ||
        quantity > existing.quantity) {
      return false;
    }

    final remainingQuantity =
        existing.quantity - quantity;

    if (remainingQuantity == 0) {
      _holdings.remove(symbol);
    } else {
      _holdings[symbol] = existing.copyWith(
        quantity: remainingQuantity,
      );
    }

    _saveHoldings();
    notifyListeners();

    return true;
  }
}
