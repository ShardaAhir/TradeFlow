
import 'package:material_ui/material_ui.dart';
import 'package:tradeflow/models/wallet_model.dart';
import 'package:tradeflow/services/local_storage_service.dart';

class WalletProvider extends ChangeNotifier {
  final LocalStorageService storage;

  late Wallet _wallet;

  WalletProvider(this.storage) {
    _wallet = Wallet(
      balancePaise: storage.loadWallet(),
    );
  }

  Wallet get wallet => _wallet;

  int get balancePaise => _wallet.balancePaise;

  void debit(int amountPaise) {
    if (amountPaise <= 0 || amountPaise > balancePaise) return;

    _wallet = _wallet.copyWith(
      balancePaise: balancePaise - amountPaise,
    );

    storage.saveWallet(balancePaise);
    notifyListeners();
  }

  void credit(int amountPaise) {
    if (amountPaise <= 0) return;

    _wallet = _wallet.copyWith(
      balancePaise: balancePaise + amountPaise,
    );

    storage.saveWallet(balancePaise);
    notifyListeners();
  }
}
