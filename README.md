# 📈 ApexTrader - Real-Time Simulated Flutter Trading App

**ApexTrader** is a high-performance, real-time simulated stock trading platform built with Flutter. It delivers continuous market data streaming, multi-watchlist management with drag reordering, simulated market order tickets with real-time margin/holding validation, live P&L portfolio tracking, and persistent state across app restarts.

---

## ⚡ Quick Start & Run Instructions

No extra setup required. Simply clone the repository and run:

```bash
# 1. Fetch dependencies
flutter pub get

# 2. Run application (iOS, Android, macOS, or Web)
flutter run
```

To run unit & widget tests:
```bash
flutter test
```

---

## 🏛️ Project Architecture & Directory Structure

Built using Provider state management and clean modular architecture:

```
apex_trader/
├── lib/
│   ├── models/             # Immutable data models (Stock, Watchlist, Holding, OrderRecord)
│   ├── services/           # Market feed simulator engine & SharedPreferences storage service
│   ├── providers/          # Reactive providers (MarketProvider, WatchlistProvider, PortfolioProvider)
│   ├── utils/              # 2-decimal financial formatter & Trading Desk dark theme
│   ├── widgets/            # Streaming stock row tiles, tick flash cells, price chips, empty states
│   ├── screens/            # Core features (Watchlists, Live Market, Trade Ticket, Holdings, Orders)
│   └── main.dart           # App entry point
├── test/
│   ├── unit_test.dart      # Business logic, P&L math, wallet validation & serialization tests
│   └── widget_test.dart    # Smoke tests for app navigation and layout rendering
└── pubspec.yaml
```

---

## 🌟 Features Overview

### 1. Watchlists
- **Multi-Watchlist Support**: Create, rename, delete, and switch between custom watchlists.
- **Stock Picker**: Add any of the 10 bluechip stocks (`RELIANCE`, `TCS`, `INFY`, `HDFCBANK`, `ICICIBANK`, `SBIN`, `ITC`, `LT`, `BHARTIARTL`, `AXISBANK`).
- **Drag Reordering**: Reorder stock symbols via drag gestures with steady price binding.
- **Swipe to Delete**: Remove stocks with undo support.
- **Persistence**: Saved watchlists and stock orders automatically persist across app restarts.

### 2. Live Market Feed Mimic & Stress Testing
- **Continuous Tick Engine**: Single source of price data streaming real-time ticks across the app.
- **Configurable Speed Controls**:
  - **Normal**: ~1.6 ticks/sec
  - **Fast**: ~10 ticks/sec
  - **🔥 Stress Mode**: 50+ ticks/sec overall (5+ ticks/sec per stock)
- **Zero Jank & Efficient Rendering**: Individual stock rows use dedicated `ValueNotifier<Stock>` instances so tick updates flash and repaint *only* the affected cells without re-rendering the entire widget tree.

### 3. Buy/Sell Order Ticket
- **Pre-filled Selection**: Opened directly from any Watchlist or Holding tile.
- **Live LTP Updating**: Real-time LTP updates continuously while the order form is active.
- **Dynamic Projected Order Value**: Calculated as `Quantity × Live LTP` in real time.
- **Margin & Balance Validation**:
  - **BUY**: Validates `Order Value ≤ Available Wallet Balance`.
  - **SELL**: Validates `Quantity ≤ Quantity Held`.
- **Inline Error Feedback**: Immediate user guidance for invalid quantities or insufficient balance.
- **Order Execution**: Deducts/adds balance, updates average holding prices, records digital receipt.

### 4. Live P&L Holdings Portfolio
- **Aggregate Summary Header**: Real-time Total Invested (₹), Current Portfolio Value (₹), Total P&L (₹ and %).
- **Dynamic Sorting**: Sort by P&L (High to Low), Current Value, or Symbol (A-Z). Automatically re-sorts in real time as market prices fluctuate.
- **Persistence**: Holdings, wallet balance, and order history persist across restarts.

---

## 💰 Money & Decimal Handling

All monetary amounts (prices, order values, wallet balances, weighted average cost, and P&L) use the `decimal` package (`DecimalUtils`) for exact fixed-point arithmetic, preventing floating-point precision errors (such as `0.1 + 0.2 != 0.3` class bugs). Formatting is handled via `intl` currency formatting (`₹#,##0.00`).

---

## 🧪 Testing

Comprehensive unit and widget tests verify:
- `DecimalUtils` precision & weighted average cost calculations.
- Financial math (P&L calculations, signed formatting, percentage changes).
- Wallet balance validation & order execution contracts.
- Serialization and local storage atomic persistence.

Run tests:
```bash
flutter test
```
