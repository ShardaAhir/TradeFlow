

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:tradeflow/providers/holdings_provider.dart';
import 'package:tradeflow/providers/market_provider.dart';
import 'package:tradeflow/providers/order_provider.dart';
import 'package:tradeflow/providers/wallet_provider.dart';
import 'package:tradeflow/services/local_storage_service.dart';

import 'core/theme/app_theme.dart';
import 'screens/main_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final storage = LocalStorageService(prefs);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => WalletProvider(storage),
        ),
        ChangeNotifierProvider(
          create: (_) => HoldingsProvider(storage),
        ),
        ChangeNotifierProvider(
          create: (_) => OrderProvider(storage),
        ),
        ChangeNotifierProvider(
          create: (_) => MarketProvider(),
        ),
        Provider<LocalStorageService>.value(
          value: storage,
        ),
      ],
      child: const TradeFlowApp(),
    ),
  );
}

class TradeFlowApp extends StatelessWidget {
  const TradeFlowApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TradeFlow',
      theme: AppTheme.darkTheme,
      home: const MainShell(),
    );
  }
}
