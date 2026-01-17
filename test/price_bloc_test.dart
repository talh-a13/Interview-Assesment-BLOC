import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:price_watch/domain/asset_price.dart';
import 'package:price_watch/domain/price_repository.dart';
import 'package:price_watch/presentation/bloc/price_bloc.dart';
import 'package:price_watch/presentation/bloc/price_event.dart';
import 'package:price_watch/presentation/bloc/price_state.dart';

import 'price_bloc_test.mocks.dart';

@GenerateMocks([PriceRepository])
void main() {
  late PriceBloc priceBloc;
  late MockPriceRepository mockPriceRepository;

  setUp(() {
    mockPriceRepository = MockPriceRepository();
    priceBloc = PriceBloc(priceRepository: mockPriceRepository);
  });

  tearDown(() {
    priceBloc.close();
  });

  test('initial state is PriceInitial', () {
    expect(priceBloc.state, PriceInitial());
  });

  group('FetchPrices', () {
    final mockPrices = [
      AssetPrice(name: 'Bitcoin', price: 50000.0),
      AssetPrice(name: 'Ethereum', price: 4000.0),
    ];

    blocTest<PriceBloc, PriceState>(
      'emits [PriceLoading, PriceLoaded] when fetch is successful and cache is empty/disabled',
      setUp: () {
        when(mockPriceRepository.getCachedPrices()).thenReturn([]);
        when(mockPriceRepository.fetchAssetPrices())
            .thenAnswer((_) async => mockPrices);
      },
      build: () => priceBloc,
      act: (bloc) {
        bloc.add(FetchPrices());
      },
      expect: () => [
        PriceLoading(),
        PriceLoaded(prices: mockPrices, isStale: false),
      ],
    );

    blocTest<PriceBloc, PriceState>(
      'emits [PriceLoaded(stale), PriceLoaded(fresh)] when cache exists and fetch is successful',
      setUp: () {
        when(mockPriceRepository.getCachedPrices()).thenReturn(mockPrices);
        when(mockPriceRepository.fetchAssetPrices())
            .thenAnswer((_) async => mockPrices);
      },
      build: () => priceBloc,
      act: (bloc) => bloc.add(FetchPrices()),
      expect: () => [
        PriceLoaded(prices: mockPrices, isStale: true),
        PriceLoaded(prices: mockPrices, isStale: false),
      ],
    );

    blocTest<PriceBloc, PriceState>(
      'emits [PriceLoading, PriceError] when fetch fails',
      setUp: () {
        when(mockPriceRepository.getCachedPrices()).thenReturn([]);
        when(mockPriceRepository.fetchAssetPrices())
            .thenThrow(Exception('Failed to fetch prices'));
      },
      build: () => priceBloc,
      act: (bloc) => bloc.add(FetchPrices()),
      expect: () => [
        PriceLoading(),
        PriceError(message: 'Exception: Failed to fetch prices'),
      ],
    );
  });
}
