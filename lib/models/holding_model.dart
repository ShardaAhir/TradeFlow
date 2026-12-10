
class Holding {
  final String symbol;
  final String stockName;
  final int quantity;
  final int averageBuyPricePaise;

  const Holding({
    required this.symbol,
    required this.stockName,
    required this.quantity,
    required this.averageBuyPricePaise,
  });

  Holding copyWith({
    int? quantity,
    int? averageBuyPricePaise,
  }) {
    return Holding(
      symbol: symbol,
      stockName: stockName,
      quantity: quantity ?? this.quantity,
      averageBuyPricePaise:
      averageBuyPricePaise ?? this.averageBuyPricePaise,
    );
  }

  int get investedValuePaise =>
      quantity * averageBuyPricePaise;
}
