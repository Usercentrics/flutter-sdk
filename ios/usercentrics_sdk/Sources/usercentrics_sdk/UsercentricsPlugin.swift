import Flutter
import UIKit
import Usercentrics

@objc(UsercentricsPlugin)
public class UsercentricsPlugin: NSObject, FlutterPlugin {

  private static var gppStreamHandler: GppSectionChangeStreamHandler?
  private static var consentUpdatedStreamHandler: ConsentUpdatedStreamHandler?
  private static var loginClickedStreamHandler: LoginClickedStreamHandler?
  private static var subscribeClickedStreamHandler: SubscribeClickedStreamHandler?

  public static func register(with registrar: FlutterPluginRegistrar) {
    // XCTest bootstraps app plugins differently; avoid channel registration there.
    // Plugin behavior is covered by dedicated bridge tests.
    if ProcessInfo.processInfo.environment["XCTestConfigurationFilePath"] != nil {
      return
    }

    let messenger = registrar.messenger()
    let channel = FlutterMethodChannel(name: "usercentrics", binaryMessenger: messenger)
    let consentOrPayEventNotifier = ConsentOrPayEventNotifier()
    let instance = UsercentricsPlugin(assetProvider: FlutterAssetProviderImpl(registrar: registrar),
                                       consentOrPayEventNotifier: consentOrPayEventNotifier)
    registrar.addMethodCallDelegate(instance, channel: channel)

    let gppEventChannel = FlutterEventChannel(name: "usercentrics/onGppSectionChange", binaryMessenger: messenger)
    let streamHandler = GppSectionChangeStreamHandler()
    gppEventChannel.setStreamHandler(streamHandler)
    gppStreamHandler = streamHandler

    let consentUpdatedEventChannel = FlutterEventChannel(name: "usercentrics/onConsentUpdated", binaryMessenger: messenger)
    let consentUpdatedHandler = ConsentUpdatedStreamHandler()
    consentUpdatedEventChannel.setStreamHandler(consentUpdatedHandler)
    consentUpdatedStreamHandler = consentUpdatedHandler

    let loginClickedEventChannel = FlutterEventChannel(name: "usercentrics/onLoginClicked", binaryMessenger: messenger)
    let loginHandler = LoginClickedStreamHandler(notifier: consentOrPayEventNotifier)
    loginClickedEventChannel.setStreamHandler(loginHandler)
    loginClickedStreamHandler = loginHandler

    let subscribeClickedEventChannel = FlutterEventChannel(name: "usercentrics/onSubscribeClicked", binaryMessenger: messenger)
    let subscribeHandler = SubscribeClickedStreamHandler(notifier: consentOrPayEventNotifier)
    subscribeClickedEventChannel.setStreamHandler(subscribeHandler)
    subscribeClickedStreamHandler = subscribeHandler
  }

    let assetProvider: FlutterAssetProvider
    let usercentrics: UsercentricsProxyProtocol
    let consentOrPayEventNotifier: ConsentOrPayEventNotifier

    init(assetProvider: FlutterAssetProvider,
         usercentrics: UsercentricsProxyProtocol = UsercentricsProxy(),
         consentOrPayEventNotifier: ConsentOrPayEventNotifier = ConsentOrPayEventNotifier()) {
        self.assetProvider = assetProvider
        self.usercentrics = usercentrics
        self.consentOrPayEventNotifier = consentOrPayEventNotifier
    }

    lazy var methods: [String : MethodBridge] = {
        let bridges: [MethodBridge] = [
            InitializeBridge(usercentrics: usercentrics),
            IsReadyBridge(usercentrics: usercentrics),
            ShowFirstLayerBridge(assetProvider: assetProvider,
                                 bannerProxy: UsercentricsBannerProxy(consentOrPayEventNotifier: consentOrPayEventNotifier)),
            ShowSecondLayerBridge(assetProvider: assetProvider),
            GetControllerIdBridge(usercentrics: usercentrics),
            GetConsentsBridge(usercentrics: usercentrics),
            RestoreUserSessionBridge(usercentrics: usercentrics),
            GetCMPDataBridge(usercentrics: usercentrics),
            ChangeLanguageBridge(usercentrics: usercentrics),
            AcceptAllBridge(usercentrics: usercentrics),
            AcceptAllForTCFBridge(usercentrics: usercentrics),
            DenyAllBridge(usercentrics: usercentrics),
            DenyAllForTCFBridge(usercentrics: usercentrics),
            SaveDecisionsBridge(usercentrics: usercentrics),
            SaveDecisionsForTCFBridge(usercentrics: usercentrics),
            SaveOptOutForCCPABridge(usercentrics: usercentrics),
            SetCMPIdBridge(usercentrics: usercentrics),
            GetUSPDataBridge(usercentrics: usercentrics),
            GetTCFDataBridge(usercentrics: usercentrics),
            GetUserSessionDataBridge(usercentrics: usercentrics),
            SetABTestingVariantBridge(usercentrics: usercentrics),
            GetABTestingVariantBridge(usercentrics: usercentrics),
            TrackBridge(usercentrics: usercentrics),
            GetAdditionalConsentModeBridge(usercentrics: usercentrics),
            ClearUserSessionBridge(usercentrics: usercentrics),
            GetGPPDataBridge(usercentrics: usercentrics),
            GetGPPStringBridge(usercentrics: usercentrics),
            SetGPPConsentBridge(usercentrics: usercentrics),
            GetDpsMetadataBridge(usercentrics: usercentrics),
            NotifyLoginSuccessBridge(usercentrics: usercentrics),
            NotifySubscribeSuccessBridge(usercentrics: usercentrics),
            NotifySubscriptionLapsedBridge(usercentrics: usercentrics),
            SetAgeSignalBridge(usercentrics: usercentrics)
        ]
        return bridges.reduce([String : MethodBridge]()) { dict, value in
            var dict = dict
            dict[value.name] = value
            return dict
        }
    }()

  public func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    guard let method = methods[call.method] else {
        result(FlutterMethodNotImplemented)
        return
    }
    method.invoke(call, result)
  }
}
