import 'package:flutter_test/flutter_test.dart';
import 'package:talabatak_customer/presentation/screens/role/driver/driver_order_logic.dart';

void main() {
  group('isOfferForDriver', () {
    test('unclaimed offer without notification is visible', () {
      final visible = isOfferForDriver({'status': 'readyForPickup'}, 'd1');
      expect(visible, isTrue);
    });

    test('already claimed sub_order is never visible', () {
      final visible = isOfferForDriver(
          {'status': 'readyForPickup', 'driverId': 'd2'}, 'd1');
      expect(visible, isFalse);
    });

    test('offer notified to another driver is hidden', () {
      final visible = isOfferForDriver(
          {'notifiedDriverId': 'd2'}, 'd1');
      expect(visible, isFalse);
    });

    test('offer notified to the same driver stays visible', () {
      final visible = isOfferForDriver(
          {'notifiedDriverId': 'd1'}, 'd1');
      expect(visible, isTrue);
    });

    test('rejected driver does not see the offer again', () {
      final visible = isOfferForDriver(
          {'rejectedDrivers': ['d1']}, 'd1');
      expect(visible, isFalse);
    });

    test('other drivers still see an offer the driver rejected', () {
      final visible = isOfferForDriver(
          {'rejectedDrivers': ['d1']}, 'd2');
      expect(visible, isTrue);
    });
  });

  group('pickBestDriver', () {
    final order = {
      'merchantLat': 30.0,
      'merchantLng': 31.0,
      'rejectedDrivers': <String>[],
    };

    test('zero candidates yields null', () {
      final best = pickBestDriver(orderData: order, candidateDrivers: {});
      expect(best, isNull);
    });

    test('nearest driver wins at equal rating and workload', () {
      final best = pickBestDriver(
        orderData: order,
        candidateDrivers: {
          'far': {'lat': 30.10, 'lng': 31.0, 'rating': 5.0, 'activeOrders': 0},
          'near': {'lat': 30.01, 'lng': 31.0, 'rating': 5.0, 'activeOrders': 0},
        },
      );
      expect(best, 'near');
    });

    test('higher rating beats proximity when distance gap is tiny', () {
      final best = pickBestDriver(
        orderData: order,
        candidateDrivers: {
          // distSq ≈ 0.0001 → penalty 0.1 (low), lower rating.
          'near5': {'lat': 30.01, 'lng': 31.0, 'rating': 4.0, 'activeOrders': 0},
          // distSq = 0.0004 → penalty 0.4, higher rating (+10).
          'far45': {'lat': 30.02, 'lng': 31.0, 'rating': 4.5, 'activeOrders': 0},
        },
      );
      expect(best, 'far45');
    });

    test('lower workload breaks a full tie with the same distance', () {
      final best = pickBestDriver(
        orderData: order,
        candidateDrivers: {
          'busy': {'lat': 30.01, 'lng': 31.0, 'rating': 5.0, 'activeOrders': 7},
          'free': {'lat': 30.01, 'lng': 31.0, 'rating': 5.0, 'activeOrders': 2},
        },
      );
      expect(best, 'free');
    });

    test('rejected drivers are excluded from scoring', () {
      final best = pickBestDriver(
        orderData: {
          ...order,
          'rejectedDrivers': ['near'],
        },
        candidateDrivers: {
          'near': {'lat': 30.001, 'lng': 31.0, 'rating': 5.0, 'activeOrders': 0},
          'far': {'lat': 30.20, 'lng': 31.0, 'rating': 5.0, 'activeOrders': 0},
        },
      );
      expect(best, 'far');
    });

    test('missing rating/workload fall back to 5.0 and 0', () {
      final best = pickBestDriver(
        orderData: order,
        candidateDrivers: {
          'plain': {'lat': 30.05, 'lng': 31.0},
        },
      );
      expect(best, 'plain');
    });
  });

  group('driverStatusAr', () {
    test('maps the full delivery ladder to Arabic', () {
      const expectations = {
        'driverAssigned': 'تم التعيين',
        'onTheWayToMerchant': 'في الطريق للمحل',
        'atMerchant': 'وصل المحل',
        'pickedUp': 'تم الاستلام',
        'onTheWay': 'في الطريق للعميل',
        'arrived': 'وصل العميل',
        'delivered': 'تم التسليم',
      };
      expectations.forEach((status, label) {
        expect(driverStatusAr(status), label, reason: status);
      });
    });

    test('unknown status passes through unchanged', () {
      expect(driverStatusAr('weirdStatus'), 'weirdStatus');
    });
  });

  group('driverStageAction', () {
    test('walks the whole ladder from assignment to delivery', () {
      final visited = <String>[];
      String? status = 'driverAssigned';
      while (status != null) {
        final action = driverStageAction(status);
        if (action == null) {
          visited.add(status);
          break;
        }
        visited.add(status);
        status = action.nextStatus;
      }
      expect(visited, const [
        'driverAssigned',
        'onTheWayToMerchant',
        'atMerchant',
        'pickedUp',
        'onTheWay',
        'arrived',
        'delivered',
      ]);
      expect(driverStageAction('delivered'), isNull);
    });

    test('labels match the previous hard-coded buttons', () {
      expect(driverStageAction('driverAssigned')!.label, 'في الطريق للمحل');
      expect(driverStageAction('arrived')!.label, 'تم التسليم');
    });

    test('busy terminal statuses give no action', () {
      expect(driverStageAction('delivered'), isNull);
      expect(driverStageAction('readyForPickup'), isNull);
      expect(driverStageAction('cancelled'), isNull);
    });
  });

  group('driverActiveStatuses', () {
    test('covers every staged status and excludes terminal ones', () {
      expect(driverActiveStatuses, const [
        'driverAssigned',
        'onTheWayToMerchant',
        'atMerchant',
        'pickedUp',
        'onTheWay',
        'arrived',
      ]);
      expect(driverActiveStatuses.contains('delivered'), isFalse);
      expect(driverActiveStatuses.contains('readyForPickup'), isFalse);
    });
  });
}
