
class Stock {
  final String symbol;
  final String name;
  final int pricePaise;
  final int changePaise;

  const Stock({
    required this.symbol,
    required this.name,
    required this.pricePaise,
    required this.changePaise,
  });

  double get changePercent {
    final previousPrice = pricePaise - changePaise;

    if (previousPrice == 0) return 0;

    return (changePaise / previousPrice) * 100;
  }

  String get formattedPrice =>
      '₹${(pricePaise / 100).toStringAsFixed(2)}';

  String get formattedChange =>
      '${changePaise >= 0 ? '+' : '-'}₹${(changePaise.abs() / 100).toStringAsFixed(2)}';
}
