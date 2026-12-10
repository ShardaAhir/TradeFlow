
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  static const String walletKey = 'tradeflow_wallet';
  static const String holdingsKey = 'tradeflow_holdings';
  static const String ordersKey = 'tradeflow_orders';

  final SharedPreferences prefs;
  static const String watchlistsKey = 'tradeflow_watchlists';
  LocalStorageService(this.prefs);

  Future<void> saveWallet(int balancePaise) async {
    await prefs.setInt(walletKey, balancePaise);
  }

  int loadWallet() {
    return prefs.getInt(walletKey) ?? 10000000;
  }

  Future<void> saveHoldings(
      List<Map<String, dynamic>> holdings,
      ) async {
    await prefs.setString(
      holdingsKey,
      jsonEncode(holdings),
    );
  }

  List<Map<String, dynamic>> loadHoldings() {
    final data = prefs.getString(holdingsKey);

    if (data == null) return [];

    return List<Map<String, dynamic>>.from(
      jsonDecode(data),
    );
  }

  Future<void> saveOrders(
      List<Map<String, dynamic>> orders,
      ) async {
    await prefs.setString(
      ordersKey,
      jsonEncode(orders),
    );
  }

  List<Map<String, dynamic>> loadOrders() {
    final data = prefs.getString(ordersKey);

    if (data == null) return [];

    return List<Map<String, dynamic>>.from(
      jsonDecode(data),
    );
  }

  Future<void> saveWatchlists(
      List<Map<String, dynamic>> watchlists,
      ) async {
    await prefs.setString(
      watchlistsKey,
      jsonEncode(watchlists),
    );
  }

  List<Map<String, dynamic>> loadWatchlists() {
    final data = prefs.getString(watchlistsKey);

    if (data == null) return [];

    return List<Map<String, dynamic>>.from(
      jsonDecode(data),
    );
  }
}
