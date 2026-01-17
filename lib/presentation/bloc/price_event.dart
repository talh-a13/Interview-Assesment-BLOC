import 'package:equatable/equatable.dart';

abstract class PriceEvent extends Equatable {
  const PriceEvent();

  @override
  List<Object?> get props => [];
}

class FetchPrices extends PriceEvent {}

class RefreshPrices extends PriceEvent {}

class ToggleCachedFirst extends PriceEvent {
  final bool enabled;

  const ToggleCachedFirst({required this.enabled});

  @override
  List<Object?> get props => [enabled];
}
