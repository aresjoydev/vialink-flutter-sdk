import 'package:flutter_test/flutter_test.dart';
import 'package:vialink_flutter_plugin/vialink_flutter_plugin.dart';

void main() {
  group('DeepLinkData', () {
    test('기본 생성 및 toString', () {
      const data = DeepLinkData(
        path: '/product/123',
        params: {'promo_code': 'FRIEND'},
        shortCode: 'aB3xK',
        linkId: 42,
      );

      expect(data.path, '/product/123');
      expect(data.params['promo_code'], 'FRIEND');
      expect(data.shortCode, 'aB3xK');
      expect(data.linkId, 42);
      expect(data.toString(), contains('/product/123'));
    });

    test('동등성 비교', () {
      const a = DeepLinkData(
        path: '/test',
        params: {'key': 'value'},
        shortCode: 'abc',
        linkId: 1,
      );
      const b = DeepLinkData(
        path: '/test',
        params: {'key': 'value'},
        shortCode: 'abc',
        linkId: 1,
      );
      const c = DeepLinkData(
        path: '/other',
        params: {},
      );

      expect(a, equals(b));
      expect(a, isNot(equals(c)));
    });

    test('경로 값(dynamicValues)도 동등성 비교에 들어간다', () {
      const a = DeepLinkData(path: '/t', dynamicValues: ['A', 'B']);
      // const 정규화를 피하려고 런타임에 만든 목록과 비교한다
      final same = DeepLinkData(path: '/t', dynamicValues: 'A/B'.split('/'));

      expect(a, equals(same));
      expect(a.hashCode, same.hashCode);
      expect(a, isNot(equals(const DeepLinkData(path: '/t', dynamicValues: ['A']))));
      expect(a, isNot(equals(const DeepLinkData(path: '/t'))));
    });

    test('기본값', () {
      const data = DeepLinkData(path: '/');

      expect(data.params, isEmpty);
      expect(data.shortCode, isNull);
      expect(data.linkId, isNull);
      expect(data.dynamicValues, isNull);
    });
  });

  group('PaymentResult', () {
    test('기본 생성', () {
      const result = PaymentResult(
        success: true,
        paymentEventId: '12345',
      );

      expect(result.success, isTrue);
      expect(result.paymentEventId, '12345');
    });
  });

  group('ViaLinkSDK', () {
    test('싱글턴 인스턴스', () {
      final a = ViaLinkSDK.instance;
      final b = ViaLinkSDK.instance;
      expect(identical(a, b), isTrue);
    });
  });
}
