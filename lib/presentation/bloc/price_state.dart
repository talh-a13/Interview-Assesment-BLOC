import 'package:equatable/equatable.dart';
import 'package:price_watch/domain/asset_price.dart';

abstract class PriceState extends Equatable {
  const PriceState();

  @override
  List<Object?> get props => [];
}

class PriceInitial extends PriceState {}

class PriceLoading extends PriceState {}

class PriceLoaded extends PriceState {
  final List<AssetPrice> prices;
  final bool isStale;

  const PriceLoaded({
    required this.prices,
    required this.isStale,
  });

  @override
  List<Object?> get props => [prices, isStale];
}

class PriceError extends PriceState {
  final String message;

  const PriceError({required this.message});

  @override
  List<Object?> get props => [message];
}
