import 'package:usercentrics_sdk/src/internal/platform/method_channel_usercentrics.dart';
import 'package:usercentrics_sdk/src/model/model.dart';

abstract class UsercentricsPlatform {
  const UsercentricsPlatform();

  static UsercentricsPlatform instance = MethodChannelUsercentrics();

  void initialize({
    String settingsId,
    String ruleSetId,
    String? defaultLanguage,
    UsercentricsLoggerLevel? loggerLevel,
    int? timeoutMillis,
    String? version,
    NetworkMode? networkMode,
    bool? consentMediation,
    int? initTimeoutMillis,
    String? controllerId,
    // ignore: deprecated_member_use_from_same_package
    BannerInitCustomization? bannerCustomization,
  });

  Future<UsercentricsReadyStatus> get status;

  Future<UsercentricsConsentUserResponse?> showFirstLayer({
    BannerSettings? settings,
  });

  Future<UsercentricsConsentUserResponse?> showSecondLayer({
    BannerSettings? settings,
    SecondLayerTab? tab,
  });

  Future<List<UsercentricsServiceConsent>> get consents;

  Future<String> get controllerId;

  Future<UsercentricsReadyStatus> restoreUserSession({
    required String controllerId,
  });

  Future<UsercentricsCMPData> get cmpData;

  Future<TCFData> get tcfData;

  Future<CCPAData> get ccpaData;

  Future<String> get userSessionData;

  Future<AdditionalConsentModeData> get additionalConsentModeData;

  Future<void> setCmpIdForTCF({
    required int id,
  });

  Future<void> changeLanguage({
    required String language,
  });

  Future<List<UsercentricsServiceConsent>> acceptAll({
    required UsercentricsConsentType consentType,
  });

  Future<List<UsercentricsServiceConsent>> acceptAllForTCF({
    required UsercentricsConsentType consentType,
    required TCFDecisionUILayer fromLayer,
  });

  Future<List<UsercentricsServiceConsent>> denyAll({
    required UsercentricsConsentType consentType,
  });

  Future<List<UsercentricsServiceConsent>> denyAllForTCF({
    required UsercentricsConsentType consentType,
    required TCFDecisionUILayer fromLayer,
    Map<int, bool>? unsavedPurposeLIDecisions,
    Map<int, bool>? unsavedVendorLIDecisions,
  });

  Future<List<UsercentricsServiceConsent>> saveDecisions({
    required List<UserDecision> decisions,
    required UsercentricsConsentType consentType,
  });

  Future<List<UsercentricsServiceConsent>> saveDecisionsForTCF({
    required TCFUserDecisions tcfDecisions,
    required TCFDecisionUILayer fromLayer,
    required List<UserDecision> serviceDecisions,
    required UsercentricsConsentType consentType,
  });

  Future<List<UsercentricsServiceConsent>> saveOptOutForCCPA({
    required bool isOptedOut,
    required UsercentricsConsentType consentType,
  });

  Future<String?> get aBTestingVariant;

  Future<void> setABTestingVariant({
    required String variant,
  });

  Future<void> track({
    required UsercentricsAnalyticsEventType event,
  });

  Future<UsercentricsReadyStatus> clearUserSession();

  Future<GppData> get gppData;

  Future<String?> get gppString;

  Future<void> setGPPConsent({
    required String sectionName,
    required String fieldName,
    required dynamic value,
  });

  Stream<GppSectionChangePayload> get onGppSectionChange;

  /// Fires every time the SDK saves the user's consent: after the user answers
  /// the banner, and after [acceptAll], [denyAll], [saveDecisions],
  /// [saveOptOutForCCPA] and their TCF variants. The event carries the updated
  /// consents, in the same shape as [consents].
  Stream<List<UsercentricsServiceConsent>> get onConsentUpdated;

  Future<Map<String, dynamic>?> getDpsMetadata({
    required String templateId,
  });

  /// Fires when the user taps the Consent-or-Pay 1st-layer subscriber-login link.
  /// The banner is not dismissed automatically — call [notifyLoginSuccess] once the
  /// host app confirms login, then dismiss the banner yourself.
  Stream<String?> get onLoginClicked;

  /// Fires when the user taps the Consent-or-Pay 1st-layer Reject & Subscribe button.
  /// The banner is not dismissed automatically — call [notifySubscribeSuccess] once the
  /// host app confirms the subscription, then dismiss the banner yourself.
  Stream<String?> get onSubscribeClicked;

  /// Clears stored TCF consent data after a successful Consent-or-Pay login.
  Future<void> notifyLoginSuccess();

  /// Clears stored TCF consent data after a successful Consent-or-Pay subscription.
  Future<void> notifySubscribeSuccess();

  /// Notifies the SDK that the host app's user is no longer an active Consent-or-Pay
  /// subscriber (e.g. their subscription lapsed or was cancelled). Resets the subscriber
  /// flag and clears TCF consent storage, so the user is presented a fresh consent banner
  /// next time, exactly as a new user would see it.
  Future<void> notifySubscriptionLapsed();

  /// **Experimental.** Hands the SDK an age range the host app already knows about its user.
  /// See `Usercentrics.setAgeSignal`.
  Future<UsercentricsAgeSignalDecision> setAgeSignal({
    required UsercentricsPublisherAgeSignal signal,
  });
}
