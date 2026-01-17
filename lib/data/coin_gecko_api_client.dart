import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:price_watch/domain/asset_price.dart';

class CoinGeckoApiClient {
  static const String _baseUrl = 'https://api.coingecko.com/api/v3';
  final http.Client httpClient;

  CoinGeckoApiClient({http.Client? httpClient})
      : httpClient = httpClient ?? http.Client();

  Future<List<AssetPrice>> fetchPrices(List<String> assetIds) async {
    final ids = assetIds.join(',');
    final url = Uri.parse(
        '$_baseUrl/simple/price?ids=$ids&vs_currencies=usd');

    final response = await httpClient.get(url);

    if (response.statusCode != 200) {
      throw Exception('Failed to fetch price data');
    }

    final data = json.decode(response.body) as Map<String, dynamic>;
    
    return data.entries.map((entry) {
      return AssetPrice(
        name: _capitalize(entry.key),
        price: (entry.value['usd'] as num).toDouble(),
      );
    }).toList();
  }

  String _capitalize(String s) => s.isNotEmpty ? '${s[0].toUpperCase()}${s.substring(1)}' : '';
}
