import 'package:flutter_test/flutter_test.dart';
import 'package:talabatak_customer/presentation/screens/role/merchant/merchant_hub_logic.dart';

void main() {
  group('computeMerchantStats', () {
    test('empty snapshot yields zeros', () {
      final stats = computeMerchantStats(const []);
      expect(stats.pending, 0);
      expect(stats.preparing, 0);
      expect(stats.completed, 0);
      expect(stats.todayRevenue, 0.0);
    });

    test('buckets each status into the right counter', () {
      final stats = computeMerchantStats(const [
        {'status': 'orderReceived', 'total': 50.0},
        {'status': 'accepted', 'total': 60.0},
        {'status': 'preparing', 'total': 70.0},
        {'status': 'delivered', 'total': 120.0},
        {'status': 'delivered', 'total': 80.5},
        {'status': 'cancelled', 'total': 999.0},
      ]);
      expect(stats.pending, 2);
      expect(stats.preparing, 1);
      expect(stats.completed, 2);
      expect(stats.todayRevenue, 200.5);
    });

    test('cancelled/rejected orders never count into revenue', () {
      final stats = computeMerchantStats(const [
        {'status': 'rejected', 'total': 300.0},
        {'status': 'delivered', 'total': 40.0},
      ]);
      expect(stats.todayRevenue, 40.0);
      expect(stats.completed, 1);
    });

    test('missing total counts as zero for delivered revenue', () {
      final stats = computeMerchantStats(const [
        {'status': 'delivered'},
      ]);
      expect(stats.todayRevenue, 0.0);
      expect(stats.completed, 1);
    });
  });

  group('isActiveOrderStatus', () {
    test('active until terminal', () {
      for (final s in ['orderReceived', 'accepted', 'preparing',
          'readyForPickup', 'driverAssigned', 'onTheWay']) {
        expect(isActiveOrderStatus(s), isTrue, reason: s);
      }
      for (final s in ['delivered', 'cancelled', 'rejected']) {
        expect(isActiveOrderStatus(s), isFalse, reason: s);
      }
    });
  });

  group('merchantStatusAr', () {
    test('maps merchant statuses to Arabic', () {
      const expectations = {
        'orderReceived': 'طلب وارد',
        'accepted': 'مقبول',
        'preparing': 'قيد التحضير',
        'readyForPickup': 'جاهز للاستلام',
        'delivered': 'تم التسليم',
        'cancelled': 'ملغي',
        'rejected': 'مرفوض',
      };
      expectations.forEach((status, label) {
        expect(merchantStatusAr(status), label, reason: status);
      });
    });

    test('unknown status passes through unchanged', () {
      expect(merchantStatusAr('x'), 'x');
    });
  });

  group('merchantStageAction', () {
    test('orderReceived offers accept AND reject', () {
      final action = merchantStageAction('orderReceived')!;
      expect(action.acceptLabel, 'قبول');
      expect(action.nextStatus, 'accepted');
      expect(action.rejectStatus, 'rejected');
    });

    test('accepted advances to preparing without reject', () {
      final action = merchantStageAction('accepted')!;
      expect(action.acceptLabel, 'بدء التحضير');
      expect(action.nextStatus, 'preparing');
      expect(action.rejectStatus, isNull);
    });

    test('preparing marks the order readyForPickup', () {
      final action = merchantStageAction('preparing')!;
      expect(action.acceptLabel, 'جاهز للاستلام');
      expect(action.nextStatus, 'readyForPickup');
      expect(action.rejectStatus, isNull);
    });

    test('no further action after handing off (or terminal)', () {
      for (final s in ['readyForPickup', 'delivered', 'cancelled', 'rejected']) {
        expect(merchantStageAction(s), isNull, reason: s);
      }
    });
  });
}
