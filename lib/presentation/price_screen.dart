import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:price_watch/presentation/bloc/price_bloc.dart';
import 'package:price_watch/presentation/bloc/price_event.dart';
import 'package:price_watch/presentation/bloc/price_state.dart';

class PriceScreen extends StatefulWidget {
  const PriceScreen({super.key});

  @override
  State<PriceScreen> createState() => _PriceScreenState();
}

class _PriceScreenState extends State<PriceScreen> {
  late bool _cachedFirst;

  @override
  void initState() {
    super.initState();
    _cachedFirst = context.read<PriceBloc>().cachedFirst;


    context.read<PriceBloc>().add(FetchPrices());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Price Watch'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<PriceBloc>().add(RefreshPrices());
            },
          ),
        ],
      ),
      body: Column(
        children: [
          SwitchListTile(
            title: const Text('Cache First Strategy'),
            subtitle: const Text('Show cached data before refreshing'),
            value: _cachedFirst,
            onChanged: (value) {
              setState(() {
                _cachedFirst = value;
              });
              context.read<PriceBloc>().add(ToggleCachedFirst(enabled: value));
            },
          ),
          Expanded(
            child: BlocBuilder<PriceBloc, PriceState>(
              builder: (context, state) {
                if (state is PriceLoading) {
                  return const Center(child: CircularProgressIndicator());
                } else if (state is PriceLoaded) {
                  return ListView.separated(
                    itemCount: state.prices.length,
                    separatorBuilder: (context, index) => const Divider(),
                    itemBuilder: (context, index) {
                      final assetPrice = state.prices[index];
                      return ListTile(
                        leading: CircleAvatar(
                          child: Text(assetPrice.name[0]),
                        ),
                        title: Text(assetPrice.name),
                        subtitle: Text('\$${assetPrice.price.toStringAsFixed(2)}'),
                        trailing: state.isStale
                            ? const Tooltip(
                                message: 'Stale data (Cached)',
                                child: Icon(Icons.warning_amber_rounded,
                                    color: Colors.orange),
                              )
                            : const Icon(Icons.check_circle, color: Colors.green),
                      );
                    },
                  );
                } else if (state is PriceError) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.error_outline, size: 48, color: Colors.red),
                          const SizedBox(height: 16),
                          Text(
                            'Error: ${state.message}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.red),
                          ),
                          const SizedBox(height: 16),
                          ElevatedButton(
                            onPressed: () {
                              context.read<PriceBloc>().add(FetchPrices());
                            },
                            child: const Text("Retry"),
                          )
                        ],
                      ),
                    ),
                  );
                } else {
                  return const Center(child: Text('Press refresh to load data'));
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}
