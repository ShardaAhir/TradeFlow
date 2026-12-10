
enum TradeOrderType {
  buy,
  sell,
}

class TradeOrder {
  final int id;
  final String symbol;
  final String stockName;
  final TradeOrderType type;
  final int quantity;
  final int pricePaise;
  final int totalValuePaise;
  final DateTime createdAt;

  const TradeOrder({
    required this.id,
    required this.symbol,
    required this.stockName,
    required this.type,
    required this.quantity,
    required this.pricePaise,
    required this.totalValuePaise,
    required this.createdAt,
  });

  String get orderTypeText =>
      type == TradeOrderType.buy ? 'BUY' : 'SELL';
}
