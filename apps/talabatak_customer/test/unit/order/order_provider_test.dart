import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:talabatak_customer/core/errors/failures.dart';
import 'package:talabatak_customer/domain/entities/order_entity.dart';
import 'package:talabatak_customer/domain/usecases/order/order_usecases.dart';
import 'package:talabatak_customer/presentation/providers/order_provider.dart';
import 'package:talabatak_customer/presentation/providers/order_state.dart';

import 'order_provider_test.mocks.dart';

@GenerateMocks([
  CreateOrderUseCase,
  GetOrderUseCase,
  WatchOrderUseCase,
  WatchUserOrdersUseCase,
  CancelOrderUseCase,
])
void main() {
  late OrderProvider provider;
  late MockCreateOrderUseCase mockCreateOrder;
  late MockWatchOrderUseCase mockWatchOrder;
  late MockWatchUserOrdersUseCase mockWatchUserOrders;
  late MockCancelOrderUseCase mockCancelOrder;

  setUp(() {
    mockCreateOrder = MockCreateOrderUseCase();
    mockWatchOrder = MockWatchOrderUseCase();
    mockWatchUserOrders = MockWatchUserOrdersUseCase();
    mockCancelOrder = MockCancelOrderUseCase();

    provider = OrderProvider(
      createOrder: mockCreateOrder,
      watchOrder: mockWatchOrder,
      watchUserOrders: mockWatchUserOrders,
      cancelOrder: mockCancelOrder,
    );
  });

  final tDate = DateTime(2026, 1, 1);
  final tOrder = OrderEntity(
    id: 'o1',
    userId: 'u1',
    restaurantId: 'r1',
    restaurantName: 'Test Res',
    addressId: 'a1',
    addressText: 'Street 1',
    items: const [],
    subtotal: 100.0,
    deliveryFee: 15.0,
    taxes: 5.0,
    total: 120.0,
    status: OrderStatus.orderReceived,
    createdAt: tDate,
    updatedAt: tDate,
  );

  test('initial state is OrderInitial', () {
    expect(provider.state, const OrderInitial());
  });

  group('createOrder', () {
    test('should transition to OrderLoading then OrderCreated on success', () async {
      when(mockCreateOrder(any)).thenAnswer((_) async => Right(tOrder));

      final future = provider.createOrder(tOrder);
      expect(provider.state, const OrderLoading());

      final result = await future;

      expect(result, tOrder);
      expect(provider.state, const OrderCreated('o1'));
      verify(mockCreateOrder(CreateOrderParams(order: tOrder)));
    });

    test('should transition to OrderError on failure', () async {
      when(mockCreateOrder(any)).thenAnswer((_) async => Left(FirestoreFailure.unknown()));

      final result = await provider.createOrder(tOrder);

      expect(result, isNull);
      expect(provider.state, isA<OrderError>());
    });
  });

  group('watchUserOrders', () {
    test('should emit OrderLoaded when stream yields data', () async {
      when(mockWatchUserOrders(any)).thenAnswer((_) => Stream.value(Right([tOrder])));

      provider.watchUserOrders('u1');
      
      // Allow stream to emit
      await Future.delayed(Duration.zero);

      expect(provider.state, isA<OrderLoaded>());
      expect((provider.state as OrderLoaded).orders, [tOrder]);
    });
  });

  group('cancelOrder', () {
    test('calls usecase', () async {
      when(mockCancelOrder(any)).thenAnswer((_) async => const Right(null));

      await provider.cancelOrder('o1');

      verify(mockCancelOrder('o1'));
    });
  });
}
