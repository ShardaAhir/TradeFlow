# tradeflow

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

# TradeFlow – Stock Trading Simulator

TradeFlow is a Flutter-based stock trading simulator that allows users to explore stock market movements, manage watchlists, and practice buying and selling shares using virtual money.

## Features

- **Live Market Feed:** Simulated stock price updates.
- **Multiple Watchlists:** Create, rename, delete, and manage watchlists.
- **Stock Details:** View stock prices and price movements.
- **Buy & Sell:** Place simulated market orders.
- **Virtual Wallet:** Start with a virtual balance of ₹1,00,000.
- **Holdings:** Track owned shares, average buying price, and profit/loss.
- **Order History:** View previously placed buy and sell orders.
- **Local Persistence:** Save wallet, holdings, orders, and watchlists locally.

## Tech Stack

- Flutter
- Dart
- Provider – State Management
- SharedPreferences – Local Persistence
- Material Design 3

## Supported Stocks

RELIANCE, TCS, INFY, HDFCBANK, ICICIBANK, SBIN, ITC, LT, BHARTIARTL, AXISBANK.

## Getting Started

### Prerequisites
- Flutter SDK
- Dart SDK
- Android Studio or VS Code

### Installation

```bash
git clone YOUR_GITHUB_REPOSITORY_URL
cd TradeFlow
flutter pub get
flutter run
```

## Project Structure

```text
lib/
├── core/
│   └── theme/
├── data/
├── models/
├── providers/
├── screens/
├── services/
├── widgets/
└── main.dart
```

## Important Note

TradeFlow is an educational simulation application. Stock prices and transactions are simulated. No real money or actual stock-market transactions are involved.

## Author

Flutter Developer

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
