part of 'pro_cubit.dart';

enum PriceStatus { loading, ready, failure }

enum ProActivity { idle, purchasing, restoring }

/// One-off outcomes the UI reacts to (snack bars).
enum ProEvent { none, purchased, purchaseFailed, restored, nothingToRestore }

class ProState extends Equatable {
  const ProState({
    this.priceStatus = PriceStatus.loading,
    this.price,
    this.isPro = false,
    this.activity = ProActivity.idle,
    this.event = ProEvent.none,
    this.eventId = 0,
  });

  final PriceStatus priceStatus;
  final String? price;
  final bool isPro;
  final ProActivity activity;
  final ProEvent event;

  /// Incremented for every event so identical events still notify listeners.
  final int eventId;

  bool get isBusy => activity != ProActivity.idle;

  ProState copyWith({
    PriceStatus? priceStatus,
    String? price,
    bool? isPro,
    ProActivity? activity,
    ProEvent? event,
  }) {
    return ProState(
      priceStatus: priceStatus ?? this.priceStatus,
      price: price ?? this.price,
      isPro: isPro ?? this.isPro,
      activity: activity ?? this.activity,
      event: event ?? this.event,
      eventId: event == null ? eventId : eventId + 1,
    );
  }

  @override
  List<Object?> get props => [priceStatus, price, isPro, activity, event, eventId];
}
