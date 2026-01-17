import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:price_watch/data/coin_gecko_api_client.dart';
import 'package:price_watch/data/price_repository_impl.dart';
import 'package:price_watch/domain/price_repository.dart';
import 'package:price_watch/presentation/bloc/price_bloc.dart';
import 'package:price_watch/presentation/price_screen.dart';

void main() {
  final PriceRepository priceRepository = PriceRepositoryImpl(
    apiClient: CoinGeckoApiClient(),
  );

  runApp(MyApp(priceRepository: priceRepository));
}

class MyApp extends StatelessWidget {
  final PriceRepository priceRepository;

  const MyApp({super.key, required this.priceRepository});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Price Watch',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: BlocProvider(
        create: (context) => PriceBloc(priceRepository: priceRepository),
        child: const PriceScreen(),
      ),
    );
  }
}
