import 'package:price_watch/domain/asset_price.dart';

abstract class PriceRepository {
  Future<List<AssetPrice>> fetchAssetPrices();
  List<AssetPrice> getCachedPrices();
}
