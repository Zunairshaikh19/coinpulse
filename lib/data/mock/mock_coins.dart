import 'package:material_ui/material_ui.dart';

/// Seed data for the mock market. Prices are illustrative, not live.
class CoinSeed {
  const CoinSeed(this.id, this.name, this.symbol, this.price, this.change,
      this.marketCap, this.volume, this.supply, this.color, this.description);

  final String id;
  final String name;
  final String symbol;
  final double price;
  final double change;
  final double marketCap;
  final double volume;
  final double supply;
  final Color color;
  final String description;
}

const mockCoins = <CoinSeed>[
  CoinSeed('bitcoin', 'Bitcoin', 'BTC', 97250.40, 2.14, 1.92e12, 3.81e10,
      19.78e6, Color(0xFFF7931A),
      'The first decentralised digital currency, secured by proof-of-work and capped at 21 million coins.'),
  CoinSeed('ethereum', 'Ethereum', 'ETH', 3645.12, -1.08, 4.38e11, 1.92e10,
      120.3e6, Color(0xFF7B8CFF),
      'A programmable blockchain for smart contracts and decentralised apps, running on proof-of-stake.'),
  CoinSeed('solana', 'Solana', 'SOL', 228.76, 5.42, 1.09e11, 4.6e9, 476e6,
      Color(0xFF14F195),
      'A high-throughput layer-1 chain built for fast, low-cost transactions.'),
  CoinSeed('bnb', 'BNB', 'BNB', 684.30, 0.62, 9.86e10, 1.9e9, 144e6,
      Color(0xFFF3BA2F),
      'Utility token of a large exchange ecosystem and its smart-contract chain.'),
  CoinSeed('xrp', 'XRP', 'XRP', 2.41, -2.73, 1.38e11, 8.1e9, 57.2e9,
      Color(0xFF9AA4B2),
      'A digital asset designed for fast cross-border settlement.'),
  CoinSeed('cardano', 'Cardano', 'ADA', 1.07, 3.95, 3.76e10, 1.4e9, 35.1e9,
      Color(0xFF3468D1),
      'A research-driven proof-of-stake blockchain with a layered architecture.'),
  CoinSeed('avalanche', 'Avalanche', 'AVAX', 48.92, -0.44, 2.0e10, 9.2e8,
      409e6, Color(0xFFE84142),
      'A platform of interoperable subnets with near-instant finality.'),
  CoinSeed('dogecoin', 'Dogecoin', 'DOGE', 0.4123, 7.81, 6.07e10, 5.3e9,
      147e9, Color(0xFFC2A633),
      'The original meme coin, now a widely used payments token.'),
  CoinSeed('polkadot', 'Polkadot', 'DOT', 9.34, 1.27, 1.42e10, 6.1e8, 1.52e9,
      Color(0xFFE6007A),
      'A multi-chain network that connects specialised parachains.'),
  CoinSeed('chainlink', 'Chainlink', 'LINK', 24.68, -3.12, 1.55e10, 1.1e9,
      627e6, Color(0xFF2A5ADA),
      'A decentralised oracle network that feeds real-world data to smart contracts.'),
  CoinSeed('litecoin', 'Litecoin', 'LTC', 118.45, 0.91, 8.9e9, 7.4e8, 75.2e6,
      Color(0xFFBFBBBB),
      'One of the earliest Bitcoin forks, tuned for faster block times.'),
  CoinSeed('shiba', 'Shiba Inu', 'SHIB', 0.00002871, 4.36, 1.69e10, 1.2e9,
      589e12, Color(0xFFFFA409),
      'A community-driven token with its own DEX and layer-2 network.'),
];
