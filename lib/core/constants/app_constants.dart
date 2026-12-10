
class AppConstants {
  static const String appName = 'TradeFlow';

  static const int initialWalletBalance = 10000000;
  // ₹1,00,000 in paise

  static const int tickIntervalMs = 500;

  static const List<Map<String, dynamic>> stocks = [
    {'symbol': 'RELIANCE', 'name': 'Reliance Industries', 'price': 124560},
    {'symbol': 'TCS', 'name': 'Tata Consultancy Services', 'price': 345020},
    {'symbol': 'INFY', 'name': 'Infosys', 'price': 152080},
    {'symbol': 'HDFCBANK', 'name': 'HDFC Bank', 'price': 168040},
    {'symbol': 'ICICIBANK', 'name': 'ICICI Bank', 'price': 128050},
    {'symbol': 'SBIN', 'name': 'State Bank of India', 'price': 78500},
    {'symbol': 'ITC', 'name': 'ITC Limited', 'price': 43560},
    {'symbol': 'LT', 'name': 'Larsen & Toubro', 'price': 356075},
    {'symbol': 'BHARTIARTL', 'name': 'Bharti Airtel', 'price': 189020},
    {'symbol': 'AXISBANK', 'name': 'Axis Bank', 'price': 112030},
  ];
}
