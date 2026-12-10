

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:tradeflow/providers/holdings_provider.dart';
import 'package:tradeflow/screens/wallet/wallet_screen.dart';
import 'package:tradeflow/services/local_storage_service.dart';

import '../../core/theme/app_theme.dart';
import '../../data/demo_stocks.dart';
import 'package:tradeflow/models/stock_model.dart';
import '../../widgets/stock_tile.dart';


class WatchlistScreen extends StatefulWidget {
  const WatchlistScreen({super.key});

  @override
  State<WatchlistScreen> createState() => _WatchlistScreenState();
}

class _WatchlistScreenState extends State<WatchlistScreen> {

  late final LocalStorageService _storage;

  @override
  void initState() {
    super.initState();

    _storage = context.read<LocalStorageService>();

    final savedWatchlists = _storage.loadWatchlists();

    if (savedWatchlists.isNotEmpty) {
      final loaded = <String, List<String>>{};

      for (final item in savedWatchlists) {
        final name = item['name'];
        final symbols = item['symbols'];

        if (name is String && symbols is List) {
          loaded[name] = List<String>.from(
            symbols.whereType<String>(),
          );
        }
      }

      if (loaded.isNotEmpty) {
        watchlists
          ..clear()
          ..addAll(loaded);

        final selected = savedWatchlists.where(
              (item) => item['selected'] == true &&
              loaded.containsKey(item['name']),
        );

        selectedWatchlist = selected.isNotEmpty
            ? selected.first['name'] as String
            : watchlists.keys.first;
      }
    }
  }

  Future<void> _saveWatchlists() async {
    final data = watchlists.entries.map((entry) {
      return {
        'name': entry.key,
        'symbols': entry.value,
        'selected': entry.key == selectedWatchlist,
      };
    }).toList();

    await _storage.saveWatchlists(data);
  }

  void _renameWatchlist(String oldName) {
    final controller = TextEditingController(text: oldName);

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Rename Watchlist'),
        content: TextField(controller: controller),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              final newName = controller.text.trim();

              if (newName.isEmpty ||
                  newName == oldName ||
                  watchlists.containsKey(newName)) {
                return;
              }

              setState(() {
                final stocks = watchlists.remove(oldName)!;
                watchlists[newName] = stocks;
                selectedWatchlist = newName;
              });
              _saveWatchlists();
              Navigator.pop(dialogContext);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _deleteWatchlist(String name) {
    if (watchlists.length == 1) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('At least one watchlist is required'),
        ),
      );
      return;
    }

    setState(() {
      watchlists.remove(name);

      if (selectedWatchlist == name) {
        selectedWatchlist = watchlists.keys.first;
      }
    });
    _saveWatchlists();
  }

  final Map<String, List<String>> watchlists = {
    'My Watchlist': [
      'RELIANCE',
      'TCS',
      'INFY',
      'HDFCBANK',
    ],
    'Banking': [
      'HDFCBANK',
      'ICICIBANK',
      'SBIN',
      'AXISBANK',
    ],
  };

  String selectedWatchlist = 'My Watchlist';

  List<Stock> get selectedStocks {
    final symbols = watchlists[selectedWatchlist] ?? [];

    return symbols
        .map(
          (symbol) => DemoStocks.stocks.firstWhere(
            (stock) => stock.symbol == symbol,
      ),
    )
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'My Watchlist',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_balance_wallet_outlined),
            tooltip: 'Wallet',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const WalletScreen(),
                ),
              );
            },
          ),

          IconButton(
            onPressed: _showCreateWatchlistDialog,
            icon: const Icon(Icons.add_box_outlined),
            tooltip: 'Create Watchlist',
          ),
          IconButton(
            onPressed: _showAddStockSheet,
            icon: const Icon(Icons.add_circle_outline),
            tooltip: 'Add Stock',
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Consumer<HoldingsProvider>(
            builder: (context, provider, child) {
              return Text(
                'Total holdings: ${provider.totalHoldingsCount}',
              );
            },
          ),

          _buildWatchlistSelector(),
          _buildStockHeader(),
          Expanded(
            child: selectedStocks.isEmpty
                ? _buildEmptyState()
                : _buildStockList(),
          ),
        ],
      ),
    );
  }


  Widget _buildWatchlistSelector() {
    return SizedBox(
      height: 65,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: [
          ...watchlists.keys.map((name) {
            final selected = selectedWatchlist == name;

            return Padding(
              padding: const EdgeInsets.only(right: 10),
              child: PopupMenuButton<String>(
                tooltip: 'Manage $name',
                onSelected: (action) {
                  if (action == 'rename') {
                    _renameWatchlist(name);
                  } else if (action == 'delete') {
                    _deleteWatchlist(name);
                  }
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: 'rename',
                    child: Row(
                      children: [
                        Icon(Icons.edit_outlined, size: 18),
                        SizedBox(width: 10),
                        Text('Rename'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(
                          Icons.delete_outline,
                          color: Colors.redAccent,
                          size: 18,
                        ),
                        SizedBox(width: 10),
                        Text(
                          'Delete',
                          style: TextStyle(
                            color: Colors.redAccent,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                child: ChoiceChip(
                  label: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(name),
                      const SizedBox(width: 5),
                      const Icon(
                        Icons.more_vert,
                        size: 16,
                      ),
                    ],
                  ),
                  selected: selected,
                  selectedColor: AppTheme.primary,
                  backgroundColor: AppTheme.surface,
                  onSelected: (_) {
                    setState(() {
                      selectedWatchlist = name;
                    });
                    _saveWatchlists();
                  },
                ),
              ),
            );
          }),

          ActionChip(
            avatar: const Icon(Icons.add, size: 16),
            label: const Text('New'),
            onPressed: _showCreateWatchlistDialog,
          ),
        ],
      ),
    );
  }

  Widget _buildStockHeader() {
    return const Padding(
      padding: EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 12,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'STOCK',
            style: TextStyle(
              fontSize: 11,
              color: AppTheme.secondaryText,
            ),
          ),
          Text(
            'LTP / CHANGE',
            style: TextStyle(
              fontSize: 11,
              color: AppTheme.secondaryText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStockList() {

    final stocks = selectedStocks;

    return ReorderableListView.builder(
      padding: const EdgeInsets.only(bottom: 20),
      itemCount: stocks.length,
      onReorderItem: (oldIndex, newIndex) {
        setState(() {
          if (newIndex > oldIndex) newIndex--;

          final symbols = watchlists[selectedWatchlist]!;

          final item = symbols.removeAt(oldIndex);
          symbols.insert(newIndex, item);
        });
        _saveWatchlists();
      },
      itemBuilder: (context, index) {
        final stock = stocks[index];

        return Dismissible(
          key: ValueKey('stock_${stock.symbol}'),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            decoration: BoxDecoration(
              color: AppTheme.loss,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.delete_outline,
              color: Colors.white,
            ),
          ),
          onDismissed: (_) {
            setState(() {
              watchlists[selectedWatchlist]!.remove(stock.symbol);
            });
            _saveWatchlists();
          },
          child: StockTile(
            stock: stock,
            onTap: () {
              // We will open the stock details screen here later.
            },
          ),
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.star_border,
            size: 65,
            color: AppTheme.secondaryText,
          ),
          const SizedBox(height: 15),
          const Text(
            'Your watchlist is empty',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 7),
          const Text(
            'Add stocks to track their prices.',
            style: TextStyle(
              color: AppTheme.secondaryText,
            ),
          ),
          const SizedBox(height: 20),
          ElevatedButton.icon(
            onPressed: _showAddStockSheet,
            icon: const Icon(Icons.add),
            label: const Text('Add Stocks'),
          ),
        ],
      ),
    );
  }

  // Create watchlist dialog
  void _showCreateWatchlistDialog() {
    final controller = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Create Watchlist'),
          content: TextField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(
              hintText: 'Enter watchlist name',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final name = controller.text.trim();

                if (name.isEmpty ||
                    watchlists.containsKey(name)) {
                  return;
                }

                setState(() {
                  watchlists[name] = [];
                  selectedWatchlist = name;
                });

                _saveWatchlists();
                Navigator.pop(dialogContext);
              },
              child: const Text('Create'),
            ),
          ],
        );
      },
    );
  }

  // Add stock bottom sheet
  void _showAddStockSheet() {
    final currentSymbols =
        watchlists[selectedWatchlist] ?? [];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppTheme.surface,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, updateSheet) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: SizedBox(
                  height: MediaQuery.of(context).size.height * 0.7,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment:
                        MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Add Stocks',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          IconButton(
                            onPressed: () =>
                                Navigator.pop(sheetContext),
                            icon: const Icon(Icons.close),
                          ),
                        ],
                      ),
                      const Text(
                        'Select stocks to add to your watchlist',
                        style: TextStyle(
                          color: AppTheme.secondaryText,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 15),
                      Expanded(
                        child: ListView.builder(
                          itemCount: DemoStocks.stocks.length,
                          itemBuilder: (context, index) {
                            final stock =
                            DemoStocks.stocks[index];

                            final alreadyAdded =
                            currentSymbols.contains(
                              stock.symbol,
                            );

                            return CheckboxListTile(
                              value: alreadyAdded,
                              activeColor: AppTheme.primary,
                              title: Text(stock.symbol),
                              subtitle: Text(stock.name),
                              onChanged: (value) {
                                updateSheet(() {
                                  if (value == true) {
                                    currentSymbols.add(
                                      stock.symbol,
                                    );
                                  } else {
                                    currentSymbols.remove(
                                      stock.symbol,
                                    );
                                  }
                                });

                                setState(() {});
                                _saveWatchlists();
                              },
                            );
                          },
                        ),
                      ),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () =>
                              Navigator.pop(sheetContext),
                          child: const Text('Done'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
