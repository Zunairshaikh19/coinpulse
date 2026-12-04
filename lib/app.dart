import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/theme/app_theme.dart';
import 'data/repositories/market_repository.dart';
import 'presentation/screens/home_shell.dart';
import 'presentation/state/market_controller.dart';
import 'presentation/state/portfolio_controller.dart';

class CoinPulseApp extends StatelessWidget {
  const CoinPulseApp({super.key, this.repository});

  final MarketRepository? repository;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) =>
              MarketController(repository ?? MockMarketRepository())..load(),
        ),
        ChangeNotifierProvider(create: (_) => PortfolioController()),
      ],
      child: MaterialApp(
        title: 'CoinPulse',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        home: const HomeShell(),
      ),
    );
  }
}
