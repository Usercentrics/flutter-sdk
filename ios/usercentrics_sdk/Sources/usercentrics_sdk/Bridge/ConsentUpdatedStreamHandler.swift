import Flutter
import Usercentrics

/// Serves the `usercentrics/onConsentUpdated` FlutterEventChannel: every native consent update is
/// sent to Dart as the consents list, serialized exactly like the `getConsents` result.
///
/// Like `GppSectionChangeStreamHandler`, the native subscription lives as long as the Dart stream
/// has a listener (subscribed in `onListen`, disposed in `onCancel`). The native SDK calls back on
/// the main thread, which is where a `FlutterEventSink` has to be used.
class ConsentUpdatedStreamHandler: NSObject, FlutterStreamHandler {

    typealias Subscribe = (@escaping (UpdatedConsentPayload) -> Void) -> UsercentricsDisposableEvent<UpdatedConsentPayload>

    private let subscribe: Subscribe
    private(set) var subscription: UsercentricsDisposableEvent<UpdatedConsentPayload>?

    // The native event is only touched when a Dart listener subscribes.
    init(subscribe: @escaping Subscribe = { UsercentricsEvent.shared.onConsentUpdated(callback: $0) }) {
        self.subscribe = subscribe
    }

    func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
        subscription?.dispose()
        subscription = subscribe { payload in
            events(payload.consents.map { $0.serialize() })
        }
        return nil
    }

    func onCancel(withArguments arguments: Any?) -> FlutterError? {
        subscription?.dispose()
        subscription = nil
        return nil
    }
}
