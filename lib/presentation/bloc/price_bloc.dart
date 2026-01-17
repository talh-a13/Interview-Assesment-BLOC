import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:price_watch/domain/price_repository.dart';
import 'package:price_watch/presentation/bloc/price_event.dart';
import 'package:price_watch/presentation/bloc/price_state.dart';

class PriceBloc extends Bloc<PriceEvent, PriceState> {
  final PriceRepository priceRepository;
  bool _useCacheFirst = true;

  bool get cachedFirst => _useCacheFirst;

  PriceBloc({required this.priceRepository}) : super(PriceInitial()) {
    on<FetchPrices>(_onFetchPrices);
    on<RefreshPrices>(_onRefreshPrices);
    on<ToggleCachedFirst>(_onToggleCachedFirst);
  }

  Future<void> _onFetchPrices(FetchPrices event, Emitter<PriceState> emit) async {
    if (_useCacheFirst) {
      final cachedPrices = priceRepository.getCachedPrices();
      if (cachedPrices.isNotEmpty) {
        emit(PriceLoaded(prices: cachedPrices, isStale: true));
      }
    }

    bool showedCache = _useCacheFirst && priceRepository.getCachedPrices().isNotEmpty;
    
    if (!showedCache) {
      emit(PriceLoading());
    }

    try {
      final prices = await priceRepository.fetchAssetPrices();
      emit(PriceLoaded(prices: prices, isStale: false));
    } catch (e) {
      emit(PriceError(message: e.toString()));
    }
  }

  Future<void> _onRefreshPrices(RefreshPrices event, Emitter<PriceState> emit) async {
    emit(PriceLoading());
    try {
      final prices = await priceRepository.fetchAssetPrices();
      emit(PriceLoaded(prices: prices, isStale: false));
    } catch (e) {
      emit(PriceError(message: e.toString()));
    }
  }

  void _onToggleCachedFirst(ToggleCachedFirst event, Emitter<PriceState> emit) {
    _useCacheFirst = event.enabled;
  }
}
