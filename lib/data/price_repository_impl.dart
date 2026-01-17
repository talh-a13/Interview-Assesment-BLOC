import 'package:price_watch/data/coin_gecko_api_client.dart';
import 'package:price_watch/domain/asset_price.dart';
import 'package:price_watch/domain/price_repository.dart';

class PriceRepositoryImpl implements PriceRepository {
  final CoinGeckoApiClient apiClient;
  final List<AssetPrice> _cachedPrices = [];
  
  static const List<String> _assetIds = [
    'bitcoin',
    'ethereum',
    'ripple',
    'litecoin',
    'cardano'
  ];

  PriceRepositoryImpl({required this.apiClient});

  @override
  Future<List<AssetPrice>> fetchAssetPrices() async {
    final prices = await apiClient.fetchPrices(_assetIds);
    _cachedPrices.clear();
    _cachedPrices.addAll(prices);
    return prices;
  }

  @override
  List<AssetPrice> getCachedPrices() {
    return List.unmodifiable(_cachedPrices);
  }
}
