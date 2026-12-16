import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:talabatak_customer/core/logger/app_logger.dart';
import 'package:talabatak_customer/domain/entities/order_entity.dart';
import 'package:talabatak_customer/domain/usecases/order/order_usecases.dart';
import 'package:talabatak_customer/presentation/providers/order_state.dart';

class OrderProvider extends ChangeNotifier {
  OrderProvider({
    required CreateOrderUseCase createOrder,
    required WatchOrderUseCase watchOrder,
    required WatchUserOrdersUseCase watchUserOrders,
    required CancelOrderUseCase cancelOrder,
  })  : _createOrder = createOrder,
        _watchOrder = watchOrder,
        _watchUserOrders = watchUserOrders,
        _cancelOrder = cancelOrder;

  final CreateOrderUseCase _createOrder;
  final WatchOrderUseCase _watchOrder;
  final WatchUserOrdersUseCase _watchUserOrders;
  final CancelOrderUseCase _cancelOrder;

  static const String _tag = 'OrderProvider';

  OrderState _state = const OrderInitial();
  OrderState get state => _state;

  StreamSubscription? _ordersSubscription;

  bool get isLoading => _state is OrderLoading;

  Future<OrderEntity?> createOrder(OrderEntity order) async {
    _setState(const OrderLoading());
    final result = await _createOrder(CreateOrderParams(order: order));
    return result.fold(
      (failure) {
        AppLogger.error('Failed to create order', tag: _tag);
        _setState(OrderError(failure));
        return null;
      },
      (newOrder) {
        _setState(OrderCreated(newOrder.id));
        return newOrder;
      },
    );
  }

  void watchUserOrders(String userId, {int limit = 20}) {
    _setState(const OrderLoading());
    _ordersSubscription?.cancel();
    _ordersSubscription = _watchUserOrders(userId, limit: limit).listen((result) {
      result.fold(
        (failure) {
          AppLogger.error('Failed to watch user orders', tag: _tag);
          _setState(OrderError(failure));
        },
        (orders) {
          _setState(OrderLoaded(orders));
        },
      );
    });
  }

  Stream<OrderEntity?> watchSingleOrder(String orderId) {
    return _watchOrder(orderId).map((result) {
      return result.fold(
        (failure) {
          AppLogger.error('Failed to watch single order', tag: _tag);
          return null;
        },
        (order) => order,
      );
    });
  }

  Future<void> cancelOrder(String orderId) async {
    final result = await _cancelOrder(orderId);
    result.fold(
      (failure) {
        AppLogger.error('Failed to cancel order', tag: _tag);
        // Maybe handle error visually
      },
      (_) {
        // Handled by stream updates
      },
    );
  }

  @override
  void dispose() {
    _ordersSubscription?.cancel();
    super.dispose();
  }

  void _setState(OrderState newState) {
    if (_state == newState) return;
    _state = newState;
    notifyListeners();
  }
}
