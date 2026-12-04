# CoinPulse 📈

A crypto price tracker and paper-trading app built with **Flutter**. It shows a live-updating market list with sparklines, interactive price charts, a personal watchlist, and a buy/sell flow backed by a simulated USD wallet.

All market data is mocked locally, so the app runs offline with no API keys. The data layer sits behind a repository interface, so a real API such as CoinGecko or Binance can be plugged in without touching the UI.

## Screenshots

| Markets | Coin detail | Buy / sell |
|:---:|:---:|:---:|
| <img src="screenshots/01_markets.png" width="240"> | <img src="screenshots/02_coin_detail.png" width="240"> | <img src="screenshots/03_buy_sheet.png" width="240"> |

| Watchlist | Portfolio |
|:---:|:---:|
| <img src="screenshots/04_watchlist.png" width="240"> | <img src="screenshots/05_portfolio.png" width="240"> |

## Features

- **Live market list**: prices tick every 2 seconds and flash green or red on each change. Every row has a 24h sparkline and a change badge.
- **Search and sort**: filter by name or ticker, and sort by market cap, top gainers, top losers or price.
- **Interactive charts**: `fl_chart` line chart with 1H / 1D / 1W / 1M / 1Y ranges, a touch crosshair and a price tooltip.
- **Watchlist**: star coins from the detail screen, swipe to remove, with an undo snackbar.
- **Buy / sell bottom sheet**: custom numeric keypad, 25% / 50% / 75% / Max shortcuts, live coin-amount preview, validation for insufficient balance, and haptic feedback.
- **Portfolio**: animated total balance, profit and loss against average buy price, allocation donut chart, holdings list and recent activity.
- **Polish**: Hero transitions on coin avatars, a pulsing LIVE badge, pull to refresh, and loading, empty and error states.

## Architecture

```
lib/
├── core/
│   ├── theme/            # Colours and the dark Material 3 theme
│   └── utils/            # Currency, percent and amount formatters
├── data/
│   ├── models/           # Coin, Holding, Trade, ChartRange
│   ├── mock/             # Seed data for 12 coins
│   └── repositories/     # MarketRepository interface + mock implementation
└── presentation/
    ├── state/            # MarketController, PortfolioController (ChangeNotifier)
    ├── screens/          # Markets, CoinDetail, Watchlist, Portfolio, HomeShell
    └── widgets/          # CoinTile, Sparkline, PriceChart, TradeSheet, ...
```

- **State management**: `provider` with two `ChangeNotifier` controllers. `MarketController` owns prices, search, sort and the watchlist. `PortfolioController` owns cash, holdings and trades, and its buy/sell rules.
- **Data layer**: `MarketRepository` exposes `fetchCoins()`, `watchPrices()` (a stream of price ticks) and `fetchHistory()`. `MockMarketRepository` generates seeded random-walk history that always ends at the current price.
- **Testing**: unit tests for portfolio maths and chart history, plus a widget test for the markets screen.

## Tech stack

Flutter 3.50 · Dart 3.14 · Material 3 · `fl_chart` · `provider` · `intl` · Inter font

## Getting started

```bash
git clone https://github.com/Zunairshaikh19/coinpulse.git
cd coinpulse
flutter pub get
flutter run            # Android, iOS or Chrome
flutter test           # run the test suite
```

## Roadmap

- Real prices from a public crypto API, with WebSocket ticks
- Persist the watchlist and portfolio locally
- Price alerts with local notifications
- Light theme

## Credits

The Inter typeface is by The Inter Project Authors, used under the SIL Open Font License (see `assets/fonts/OFL.txt`). Coin prices in the app are sample data, not financial information.

## License

MIT
