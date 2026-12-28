import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vialink_flutter_plugin/src/generated/messages.g.dart';
import 'package:vialink_flutter_plugin/vialink_flutter_plugin.dart';

/// 네이티브가 Dart 로 보내는 콜백 메시지를 실제 Pigeon 채널로 흉내 낸다.
Future<void> _sendFromNative(String method, List<Object?> args) async {
  const codec = ViaLinkFlutterApi.pigeonChannelCodec;
  await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .handlePlatformMessage(
    'dev.flutter.pigeon.vialink_flutter_plugin.ViaLinkFlutterApi.$method',
    codec.encodeMessage(args),
    (_) {},
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    // configure() 의 네이티브 호출에 빈 성공 응답을 준다
    const codec = ViaLinkHostApi.pigeonChannelCodec;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMessageHandler(
      'dev.flutter.pigeon.vialink_flutter_plugin.ViaLinkHostApi.configure',
      (ByteData? _) async => codec.encodeMessage(<Object?>[null]),
    );
    await ViaLinkSDK.instance.configure(apiKey: 'test');
  });

  test('onDeepLink 등록 전에 도착한 딥링크는 등록할 때 한 번만 전달된다', () async {
    await _sendFromNative('onDeepLink', [
      VLDeepLinkData(path: '/late', params: {'ref': 'A'}),
    ]);

    final received = <DeepLinkData>[];
    ViaLinkSDK.instance.onDeepLink(received.add);
    await pumpEventQueue();
    expect(received.map((d) => d.path), ['/late']);
    expect(received.single.params, {'ref': 'A'});

    // 콜백을 다시 등록해도 이미 전달한 링크를 또 보내지 않는다
    ViaLinkSDK.instance.onDeepLink(received.add);
    await pumpEventQueue();
    expect(received, hasLength(1));
  });

  test('onDeferredDeepLink 등록 전에 오류 뒤 매칭이 성공하면 마지막 결과만 전달된다', () async {
    await _sendFromNative('onDeferredDeepLink', [null, 'timeout']);
    await _sendFromNative('onDeferredDeepLink', [
      VLDeepLinkData(path: '/deferred', params: {}),
      null,
    ]);

    final received = <(String?, String?)>[];
    void callback(DeepLinkData? data, String? error) =>
        received.add((data?.path, error));
    ViaLinkSDK.instance.onDeferredDeepLink(callback);
    await pumpEventQueue();
    expect(received, [('/deferred', null)]);

    ViaLinkSDK.instance.onDeferredDeepLink(callback);
    await pumpEventQueue();
    expect(received, hasLength(1));
  });
}
