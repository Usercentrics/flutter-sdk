import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:usercentrics_sdk/src/internal/internal.dart';
import 'package:usercentrics_sdk/src/model/model.dart';

void main() {
  // The same data as the getConsents bridge test: the event carries the
  // consents serialized exactly like the getConsents result.
  const nativeConsents = [
    {
      "templateId": "SJKM9Ns_ibQ",
      "status": true,
      "type": "EXPLICIT",
      "version": "10.4.5",
      "dataProcessor": "Facebook Connect",
      "isEssential": true,
      "history": [
        {
          "status": true,
          "timestampInMillis": 123,
          "type": "EXPLICIT",
        }
      ],
      "category": "essential",
      "isExempt": false
    },
  ];
  const expectedConsents = [
    UsercentricsServiceConsent(
        templateId: "SJKM9Ns_ibQ",
        status: true,
        dataProcessor: "Facebook Connect",
        version: "10.4.5",
        type: UsercentricsConsentType.explicit,
        isEssential: true,
        history: [
          UsercentricsConsentHistoryEntry(
            status: true,
            timestampInMillis: 123,
            type: UsercentricsConsentType.explicit,
          )
        ],
        category: "essential",
        isExempt: false)
  ];

  const channel = EventChannel('usercentrics/onConsentUpdated');
  TestWidgetsFlutterBinding.ensureInitialized();

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockStreamHandler(channel, null);
  });

  test('emits the updated consents like getConsents returns them', () async {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockStreamHandler(
      channel,
      MockStreamHandler.inline(onListen: (arguments, events) {
        events.success(nativeConsents);
        events.success(const <Object>[]);
        events.endOfStream();
      }),
    );

    final result = await MethodChannelUsercentrics().onConsentUpdated.toList();

    expect(result, [expectedConsents, const <UsercentricsServiceConsent>[]]);
  });

  test('subscribes natively when listened to and cancels with the listener',
      () async {
    var listenCount = 0;
    var cancelCount = 0;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockStreamHandler(
      channel,
      MockStreamHandler.inline(
        onListen: (arguments, events) {
          listenCount++;
          events.success(nativeConsents);
        },
        onCancel: (arguments) {
          cancelCount++;
        },
      ),
    );

    final stream = MethodChannelUsercentrics().onConsentUpdated;
    await pumpEventQueue();
    expect(listenCount, 0,
        reason: 'nothing is subscribed until someone listens');

    final received = <List<UsercentricsServiceConsent>>[];
    final subscription = stream.listen(received.add);
    await pumpEventQueue();
    expect(listenCount, 1);
    expect(received, [expectedConsents]);
    expect(cancelCount, 0);

    await subscription.cancel();
    await pumpEventQueue();
    expect(cancelCount, 1);
  });
}
