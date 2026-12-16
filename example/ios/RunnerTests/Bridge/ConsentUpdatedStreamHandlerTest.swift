import Flutter
import XCTest

@testable import Usercentrics
@testable import usercentrics_sdk

class ConsentUpdatedStreamHandlerTest: XCTestCase {

    // Stands for UsercentricsEvent.shared.onConsentUpdated: keeps the callback the handler registers
    private var subscribeCount = 0
    private var nativeCallback: ((UpdatedConsentPayload) -> Void)?
    private var handler: ConsentUpdatedStreamHandler!
    private var received: [Any?] = []

    private var sink: FlutterEventSink {
        return { [unowned self] event in self.received.append(event) }
    }

    override func setUp() {
        subscribeCount = 0
        nativeCallback = nil
        received = []
        handler = ConsentUpdatedStreamHandler(subscribe: { [unowned self] callback in
            self.subscribeCount += 1
            self.nativeCallback = callback
            return UsercentricsDisposableEvent<UpdatedConsentPayload>(callback: nil)
        })

        super.setUp()
    }

    override func tearDown() {
        handler = nil
        nativeCallback = nil
    }

    private func payload(_ consents: [UsercentricsServiceConsent]) -> UpdatedConsentPayload {
        return UpdatedConsentPayload(consents: consents,
                                     controllerId: "controllerId",
                                     tcString: nil,
                                     uspString: nil,
                                     acString: nil)
    }

    private func consent() -> UsercentricsServiceConsent {
        return UsercentricsServiceConsent(templateId: "ABC",
                                          status: false,
                                          history: [
                                            UsercentricsConsentHistoryEntry(status: true, type: .explicit_, timestampInMillis: 123)
                                          ],
                                          type: .explicit_,
                                          dataProcessor: "TheProcessor",
                                          version: "1.3.4",
                                          isEssential: true,
                                          category: "essential",
                                          isExempt: false)
    }

    func testNothingIsSubscribedUntilTheDartStreamIsListened() {
        XCTAssertEqual(subscribeCount, 0)
        XCTAssertNil(handler.subscription)
    }

    func testOnListenSubscribesToTheNativeEventOnce() {
        XCTAssertNil(handler.onListen(withArguments: nil, eventSink: sink))

        XCTAssertEqual(subscribeCount, 1)
        XCTAssertNotNil(handler.subscription)
    }

    func testTheUpdatedConsentsAreSentLikeGetConsentsReturnsThem() {
        _ = handler.onListen(withArguments: nil, eventSink: sink)

        nativeCallback?(payload([consent()]))

        XCTAssertEqual(received.count, 1)
        guard
            let consentsMap = received.first as? [[String: Any]],
            let consent = consentsMap.first
        else {
            XCTFail("The event is not a list of consent maps: \(received)")
            return
        }
        XCTAssertEqual(consentsMap.count, 1)
        XCTAssertEqual(consent["version"] as? String, "1.3.4")
        XCTAssertEqual(consent["dataProcessor"] as? String, "TheProcessor")
        XCTAssertEqual(consent["templateId"] as? String, "ABC")
        let historyMap = consent["history"] as? [[String: Any]]
        XCTAssertEqual(historyMap?.count, 1)
        XCTAssertEqual(historyMap?.first?["status"] as? Bool, true)
        XCTAssertEqual(historyMap?.first?["type"] as? String, "EXPLICIT")
        XCTAssertEqual(historyMap?.first?["timestampInMillis"] as? Int64, 123)
        XCTAssertEqual(consent["type"] as? String, "EXPLICIT")
        XCTAssertEqual(consent["status"] as? Bool, false)
        XCTAssertEqual(consent["isEssential"] as? Bool, true)
        XCTAssertEqual(consent["category"] as? String, "essential")
        XCTAssertEqual(consent["isExempt"] as? Bool, false)
    }

    func testEveryUpdateIsSentInOrder() {
        _ = handler.onListen(withArguments: nil, eventSink: sink)

        nativeCallback?(payload([consent()]))
        nativeCallback?(payload([]))

        XCTAssertEqual(received.count, 2)
        XCTAssertEqual((received[0] as? [[String: Any]])?.count, 1)
        XCTAssertEqual((received[1] as? [[String: Any]])?.count, 0)
    }

    func testOnCancelReleasesTheNativeSubscription() {
        _ = handler.onListen(withArguments: nil, eventSink: sink)
        XCTAssertNotNil(handler.subscription)

        XCTAssertNil(handler.onCancel(withArguments: nil))

        XCTAssertNil(handler.subscription)
    }

    func testOnCancelWithoutListenerDoesNothing() {
        XCTAssertNil(handler.onCancel(withArguments: nil))

        XCTAssertEqual(subscribeCount, 0)
        XCTAssertNil(handler.subscription)
    }

    func testListeningAgainReplacesThePreviousSubscription() {
        _ = handler.onListen(withArguments: nil, eventSink: sink)
        let first = handler.subscription

        _ = handler.onListen(withArguments: nil, eventSink: sink)

        XCTAssertEqual(subscribeCount, 2)
        XCTAssertNotNil(handler.subscription)
        XCTAssertFalse(first === handler.subscription)
    }
}
