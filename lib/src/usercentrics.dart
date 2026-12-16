import 'package:flutter/foundation.dart';
import 'package:usercentrics_sdk/src/model/model.dart';
import 'package:usercentrics_sdk/src/platform/usercentrics_platform.dart';

/// The the entry point class for Usercentrics SDK.
class Usercentrics {
  Usercentrics._();

  /// The property is visible for testing to allow tests to set a mock
  /// instance directly as a static property since the class is not initialized.
  /// Cached & lazily loaded instance of [UsercentricsPlatform].
  /// By default, it does not get initialized until the user starts using Usercentrics.
  @visibleForTesting
  static UsercentricsPlatform? delegatePackingProperty;

  static UsercentricsPlatform get _delegate {
    return delegatePackingProperty ??= UsercentricsPlatform.instance;
  }

  /// Initialize Usercentrics with the given arguments. Call this method only once in the whole life of the application. If you want to clear user consents', please use the [clearUserSession] method.
  /// - The [settingsId] is a Usercentrics generated ID, used to identify a unique CMP configuration.
  /// - The [ruleSetId] is a Usercentrics generated ID, used to identify a set of CMP configurations.
  /// - The [defaultLanguage] sets the default language in the language selection hierarchy. E.g. "en", "de", "fr". The default value is empty.
  /// - The [loggerLevel] provides a set of logs in the standard output depending on the Level: [UsercentricsLoggerLevel.debug] (most detailed logs, includes every other level), [UsercentricsLoggerLevel.warning] (non-problematic operations) and [UsercentricsLoggerLevel.error] (relevant logs to any blocking problems). The default value is [UsercentricsLoggerLevel.none].
  /// - The [timeoutMillis] sets a timeout for network requests in milliseconds. The default value is 10000 milliseconds.
  /// - The [version] freezes the configuration version shown to your users, you may pass a specific version here. E.g. "3.0.4". The default value is "latest".
  /// - The [networkMode] sets the network operation mode. Be careful, use this option only if we have confirmed that it is ready to use because it has a significant impact on the whole system's performance. The default value is "world".
  /// - The [consentMediation] enables the feature of consent mediation, this feature works with a set of selected SDKs that you can find in the documentation.
  /// - The [initTimeoutMillis] sets a timeout for the SDK to initialize. Minimum value is 5000ms. The default value is 10000ms.
  /// - The [controllerId] can be used to inject a previously-issued controllerID at SDK
  /// initialisation. Use this to preserve user identity across login/logout flows that clear
  /// local consent storage. Store the controllerId server-side after the first successful init,
  /// then pass it here on every subsequent login. The SDK will skip generating a new ID and use
  /// this value instead. It is persisted to local storage, so subsequent re-initialisations
  /// without this option continue to use it. The value must be a 64-character lowercase
  /// hexadecimal string (the format produced internally by the SDK). Invalid values are ignored
  /// with a warning log and the SDK falls back to its normal ID resolution (stored → generated).
  /// - The [bannerCustomization] enables further programmatic customization of the predefined Banner UI, applied at init-time.
  /// **Deprecated:** [bannerCustomization] is deprecated and will be removed in a future release. Configure banner appearance via the Usercentrics dashboard instead.
  static void initialize({
    String settingsId = "",
    String ruleSetId = "",
    String? defaultLanguage,
    UsercentricsLoggerLevel? loggerLevel,
    int? timeoutMillis,
    String? version,
    NetworkMode? networkMode,
    bool? consentMediation,
    int? initTimeoutMillis,
    String? controllerId,
    @Deprecated(
        'BannerInitCustomization is deprecated and will be removed in a future release. Configure banner appearance via the Usercentrics dashboard instead.')
    BannerInitCustomization? bannerCustomization,
  }) =>
      _delegate.initialize(
          settingsId: settingsId,
          ruleSetId: ruleSetId,
          defaultLanguage: defaultLanguage,
          loggerLevel: loggerLevel,
          timeoutMillis: timeoutMillis,
          version: version,
          networkMode: networkMode,
          consentMediation: consentMediation,
          initTimeoutMillis: initTimeoutMillis,
          controllerId: controllerId,
          // ignore: deprecated_member_use_from_same_package
          bannerCustomization: bannerCustomization);

  /// Get the [UsercentricsReadyStatus] to catch the consent status of the user.
  static Future<UsercentricsReadyStatus> get status => _delegate.status;

  /// Show the Banner first layer to **collect** consents.
  /// - The [layout] of the banner.
  /// - The [settings] that enables you to style the banner programmatically.
  static Future<UsercentricsConsentUserResponse?> showFirstLayer({
    BannerSettings? settings,
    @Deprecated('Use [settings.firstLayer.layout] instead')
    UsercentricsLayout? layout,
    @Deprecated('Use [settings.general] instead')
    GeneralStyleSettings? generalStyleSettings,
    @Deprecated('Use [settings.firstLayer] instead')
    FirstLayerStyleSettings? firstLayerSettings,
    @Deprecated('Use [settings.secondLayer] instead')
    SecondLayerStyleSettings? secondLayerSettings,
  }) =>
      _delegate.showFirstLayer(
        settings: settings ??
            BannerSettings(
              general: generalStyleSettings,
              firstLayer: firstLayerSettings,
              secondLayer: secondLayerSettings,
            ),
      );

  /// Show the Banner second layer to **manage** consents.
  /// - The [settings] that enables you to style the banner programmatically.
  /// - The [tab] to open the second layer on: [SecondLayerTab.services] for GDPR/CCPA
  ///   layouts, [SecondLayerTab.partners] for TCF layouts. A tab the layout does not have,
  ///   or `null`, opens the default tab.
  static Future<UsercentricsConsentUserResponse?> showSecondLayer({
    BannerSettings? settings,
    @Deprecated('Use [settings] instead')
    GeneralStyleSettings? generalStyleSettings,
    @Deprecated('Use [settings] instead')
    SecondLayerStyleSettings? secondLayerSettings,
    SecondLayerTab? tab,
  }) =>
      _delegate.showSecondLayer(
        settings: settings ??
            BannerSettings(
              general: generalStyleSettings,
              secondLayer: secondLayerSettings,
            ),
        tab: tab,
      );

  /// Get the complete list of [UsercentricsServiceConsent] with the last status of the user.
  static Future<List<UsercentricsServiceConsent>> get consents =>
      _delegate.consents;

  /// Get a Usercentrics generated ID, used to identify a user's consent history.
  static Future<String> get controllerId => _delegate.controllerId;

  /// Restore a user session in another Usercentrics supported platform.
  /// - The [controllerId] is a Usercentrics generated ID, used to identify a user's consent history.
  static Future<UsercentricsReadyStatus> restoreUserSession({
    required String controllerId,
  }) =>
      _delegate.restoreUserSession(controllerId: controllerId);

  /// Get all the CMP Data.
  static Future<UsercentricsCMPData> get cmpData => _delegate.cmpData;

  /// Get the data that needs to be disclosed to the end-user if TCF is enabled.
  static Future<TCFData> get tcfData => _delegate.tcfData;

  /// Get the User's CCPA consent data.
  static Future<CCPAData> get ccpaData => _delegate.ccpaData;

  /// Get the User's Session Data that can be injected in a WebView with Usercentrics Browswer SDK.
  static Future<String> get userSessionData => _delegate.userSessionData;

  /// Get the a variant of the CMP to do A/B testing.
  static Future<String?> get aBTestingVariant => _delegate.aBTestingVariant;

  /// Get the additional consent mode data that needs to be disclosed to the end-user if TCF and ATP are enabled.
  static Future<AdditionalConsentModeData> get additionalConsentModeData =>
      _delegate.additionalConsentModeData;

  /// Set the CMP ID value required by IAB for custom UI.
  static Future<void> setCmpIdForTCF({
    required int id,
  }) =>
      _delegate.setCmpIdForTCF(id: id);

  /// Set the Variant for the A/B testing.
  static Future<void> setABTestingVariant({
    required String variant,
  }) =>
      _delegate.setABTestingVariant(variant: variant);

  /// Change the CMP language.
  static Future<void> changeLanguage({
    required String language,
  }) =>
      _delegate.changeLanguage(language: language);

  /// Accept all services.
  static Future<List<UsercentricsServiceConsent>> acceptAll({
    required UsercentricsConsentType consentType,
  }) =>
      _delegate.acceptAll(consentType: consentType);

  /// Accept all services and TCF.
  static Future<List<UsercentricsServiceConsent>> acceptAllForTCF({
    required TCFDecisionUILayer fromLayer,
    required UsercentricsConsentType consentType,
  }) =>
      _delegate.acceptAllForTCF(consentType: consentType, fromLayer: fromLayer);

  /// Deny all services.
  static Future<List<UsercentricsServiceConsent>> denyAll({
    required UsercentricsConsentType consentType,
  }) =>
      _delegate.denyAll(consentType: consentType);

  /// Deny all services and TCF.
  /// - The [unsavedPurposeLIDecisions] is an optional map of purpose IDs to their legitimate interest decisions that have not yet been saved.
  /// - The [unsavedVendorLIDecisions] is an optional map of vendor IDs to their legitimate interest decisions that have not yet been saved.
  static Future<List<UsercentricsServiceConsent>> denyAllForTCF({
    required TCFDecisionUILayer fromLayer,
    required UsercentricsConsentType consentType,
    Map<int, bool>? unsavedPurposeLIDecisions,
    Map<int, bool>? unsavedVendorLIDecisions,
  }) =>
      _delegate.denyAllForTCF(
        consentType: consentType,
        fromLayer: fromLayer,
        unsavedPurposeLIDecisions: unsavedPurposeLIDecisions,
        unsavedVendorLIDecisions: unsavedVendorLIDecisions,
      );

  /// Save service decisions.
  static Future<List<UsercentricsServiceConsent>> saveDecisions({
    required List<UserDecision> decisions,
    required UsercentricsConsentType consentType,
  }) =>
      _delegate.saveDecisions(decisions: decisions, consentType: consentType);

  /// Save service and TCF decisions.
  static Future<List<UsercentricsServiceConsent>> saveDecisionsForTCF({
    required TCFUserDecisions tcfDecisions,
    required TCFDecisionUILayer fromLayer,
    required List<UserDecision> serviceDecisions,
    required UsercentricsConsentType consentType,
  }) =>
      _delegate.saveDecisionsForTCF(
        tcfDecisions: tcfDecisions,
        fromLayer: fromLayer,
        serviceDecisions: serviceDecisions,
        consentType: consentType,
      );

  /// Save service and CCPA decisions.
  static Future<List<UsercentricsServiceConsent>> saveOptOutForCCPA({
    required bool isOptedOut,
    required UsercentricsConsentType consentType,
  }) =>
      _delegate.saveOptOutForCCPA(
        isOptedOut: isOptedOut,
        consentType: consentType,
      );

  /// Track
  static Future<void> track({
    required UsercentricsAnalyticsEventType event,
  }) =>
      _delegate.track(event: event);

  /// Clears the user session avoiding the sdk initialization.
  static Future<UsercentricsReadyStatus> clearUserSession() =>
      _delegate.clearUserSession();

  /// Get the GPP data including the GPP string, applicable sections, and section field values.
  static Future<GppData> get gppData => _delegate.gppData;

  /// Get the GPP string encoding the user's consent preferences.
  static Future<String?> get gppString => _delegate.gppString;

  /// Set a GPP consent value for a specific section and field.
  static Future<void> setGPPConsent({
    required String sectionName,
    required String fieldName,
    required dynamic value,
  }) =>
      _delegate.setGPPConsent(
        sectionName: sectionName,
        fieldName: fieldName,
        value: value,
      );

  /// Stream of GPP section change events.
  static Stream<GppSectionChangePayload> get onGppSectionChange =>
      _delegate.onGppSectionChange;

  /// Stream of consent updates. It fires every time the SDK saves the user's
  /// consent: after the user answers the banner, and after [acceptAll],
  /// [denyAll], [saveDecisions], [saveOptOutForCCPA] and their TCF variants.
  /// Each event carries the updated consents, in the same shape as [consents].
  ///
  /// The SDK is subscribed only while the stream has a listener. If consent was
  /// saved before anything had ever listened, the first listener receives the
  /// latest of those updates right away.
  ///
  /// Each access to this getter opens its own platform subscription, and a newer
  /// one replaces the older one. If several parts of your app need the events,
  /// keep the returned stream and add the listeners to it.
  static Stream<List<UsercentricsServiceConsent>> get onConsentUpdated =>
      _delegate.onConsentUpdated;

  /// Get the DPS metadata for a given template ID.
  /// Returns null if the templateId is not found, an empty map if metadata is absent/empty,
  /// and a parsed map for valid JSON metadata.
  static Future<Map<String, dynamic>?> getDpsMetadata({
    required String templateId,
  }) =>
      _delegate.getDpsMetadata(templateId: templateId);

  /// Fires when the user taps the Consent-or-Pay 1st-layer subscriber-login link.
  /// The banner is not dismissed automatically — call [notifyLoginSuccess] once the
  /// host app confirms login, then dismiss the banner yourself.
  static Stream<String?> get onLoginClicked => _delegate.onLoginClicked;

  /// Fires when the user taps the Consent-or-Pay 1st-layer Reject & Subscribe button.
  /// The banner is not dismissed automatically — call [notifySubscribeSuccess] once the
  /// host app confirms the subscription, then dismiss the banner yourself.
  static Stream<String?> get onSubscribeClicked => _delegate.onSubscribeClicked;

  /// Clears stored TCF consent data after a successful Consent-or-Pay login.
  static Future<void> notifyLoginSuccess() => _delegate.notifyLoginSuccess();

  /// Clears stored TCF consent data after a successful Consent-or-Pay subscription.
  static Future<void> notifySubscribeSuccess() =>
      _delegate.notifySubscribeSuccess();

  /// Notifies the SDK that the host app's user is no longer an active Consent-or-Pay
  /// subscriber (e.g. their subscription lapsed or was cancelled). Resets the subscriber
  /// flag so the host app can re-surface the Consent-or-Pay banner; does not alter any
  /// existing consent data, which remains accurate.
  static Future<void> notifySubscriptionLapsed() =>
      _delegate.notifySubscriptionLapsed();

  /// **Experimental.** Hands the SDK an age range the host app already knows about its user,
  /// for example a "16+" flag from the host's own age gate. Build the [signal] with
  /// [UsercentricsPublisherAgeSignal.atLeast], [UsercentricsPublisherAgeSignal.below] or
  /// [UsercentricsPublisherAgeSignal.between].
  ///
  /// The SDK checks the range, tags it as provided by the publisher
  /// ([UsercentricsAgeSignalTrust.publisherProvided], which the host cannot change, so it is
  /// never mistaken for an age that a platform verified), resolves the band with the same
  /// rules as the Apple and Google signals and returns the [UsercentricsAgeSignalDecision].
  /// With the default thresholds "16+" is [UsercentricsAgeBand.minor] and "under 16" is
  /// [UsercentricsAgeBand.belowMinimum].
  ///
  /// The signal counts from now on and the last call wins. Nothing is stored or sent, and
  /// consent does not change. Send it again after each start.
  ///
  /// Call it after [initialize], like the other methods: it waits for the SDK to be ready.
  /// A range that is not valid (no age, an age outside 0..120, a lower age above the upper
  /// one, a label that is not 1 to 32 characters of `A-Z`, `a-z`, `0-9`, `.`, `_` or `-`)
  /// completes the future with a `PlatformException`, with a fixed message that does not
  /// repeat what was passed.
  ///
  /// The API is experimental: signatures and behaviour may change in any release.
  static Future<UsercentricsAgeSignalDecision> setAgeSignal({
    required UsercentricsPublisherAgeSignal signal,
  }) =>
      _delegate.setAgeSignal(signal: signal);
}
