import 'package:usercentrics_sdk/usercentrics_sdk.dart';

// You can use your own Usercentrics implementation to test the integration.
// Optionally, you can use a mock library such as `mockito`.
// Feel free to take a look to our own test implementation:
// test/platform/fake_usercentrics_platform.dart
class FakeUsercentrics extends UsercentricsPlatform {
  var initializeCount = 0;

  @override
  void initialize({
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
    // ignore: deprecated_member_use
    BannerInitCustomization? bannerCustomization,
  }) {
    initializeCount++;
  }

  @override
  Future<List<UsercentricsServiceConsent>> get consents {
    throw UnimplementedError();
  }

  @override
  Future<String> get controllerId {
    throw UnimplementedError();
  }

  @override
  Future<UsercentricsReadyStatus> restoreUserSession(
      {required String controllerId}) {
    throw UnimplementedError();
  }

  @override
  Future<UsercentricsReadyStatus> get status => throw UnimplementedError();

  @override
  Future<UsercentricsCMPData> get cmpData {
    throw UnimplementedError();
  }

  @override
  Future<List<UsercentricsServiceConsent>> acceptAll({
    required UsercentricsConsentType consentType,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<List<UsercentricsServiceConsent>> acceptAllForTCF({
    required UsercentricsConsentType consentType,
    required TCFDecisionUILayer fromLayer,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<CCPAData> get ccpaData => throw UnimplementedError();

  @override
  Future<void> changeLanguage({required String language}) {
    throw UnimplementedError();
  }

  @override
  Future<List<UsercentricsServiceConsent>> denyAll({
    required UsercentricsConsentType consentType,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<List<UsercentricsServiceConsent>> denyAllForTCF({
    required UsercentricsConsentType consentType,
    required TCFDecisionUILayer fromLayer,
    Map<int, bool>? unsavedPurposeLIDecisions,
    Map<int, bool>? unsavedVendorLIDecisions,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<List<UsercentricsServiceConsent>> saveDecisions({
    required List<UserDecision> decisions,
    required UsercentricsConsentType consentType,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<List<UsercentricsServiceConsent>> saveDecisionsForTCF({
    required TCFUserDecisions tcfDecisions,
    required TCFDecisionUILayer fromLayer,
    required List<UserDecision> serviceDecisions,
    required UsercentricsConsentType consentType,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<List<UsercentricsServiceConsent>> saveOptOutForCCPA({
    required bool isOptedOut,
    required UsercentricsConsentType consentType,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<void> setCmpIdForTCF({required int id}) {
    throw UnimplementedError();
  }

  @override
  Future<TCFData> get tcfData => throw UnimplementedError();

  @override
  Future<String> get userSessionData => throw UnimplementedError();

  @override
  Future<UsercentricsConsentUserResponse?> showFirstLayer({
    BannerSettings? settings,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<UsercentricsConsentUserResponse?> showSecondLayer({
    BannerSettings? settings,
    SecondLayerTab? tab,
  }) {
    throw UnimplementedError();
  }

  @override
  Future<String?> get aBTestingVariant => throw UnimplementedError();

  @override
  Future<void> setABTestingVariant({required String variant}) {
    throw UnimplementedError();
  }

  @override
  Future<void> track({required UsercentricsAnalyticsEventType event}) {
    throw UnimplementedError();
  }

  @override
  Future<AdditionalConsentModeData> get additionalConsentModeData {
    throw UnimplementedError();
  }

  @override
  Future<UsercentricsReadyStatus> clearUserSession() {
    throw UnimplementedError();
  }

  @override
  Future<GppData> get gppData => throw UnimplementedError();

  @override
  Future<String?> get gppString => throw UnimplementedError();

  @override
  Future<void> setGPPConsent({
    required String sectionName,
    required String fieldName,
    required dynamic value,
  }) {
    throw UnimplementedError();
  }

  @override
  Stream<GppSectionChangePayload> get onGppSectionChange =>
      throw UnimplementedError();

  @override
  Stream<List<UsercentricsServiceConsent>> get onConsentUpdated =>
      throw UnimplementedError();

  @override
  Future<Map<String, dynamic>?> getDpsMetadata({required String templateId}) {
    throw UnimplementedError();
  }

  @override
  Stream<String?> get onLoginClicked => throw UnimplementedError();

  @override
  Stream<String?> get onSubscribeClicked => throw UnimplementedError();

  @override
  Future<void> notifyLoginSuccess() {
    throw UnimplementedError();
  }

  @override
  Future<void> notifySubscribeSuccess() {
    throw UnimplementedError();
  }

  @override
  Future<void> notifySubscriptionLapsed() {
    throw UnimplementedError();
  }

  @override
  Future<UsercentricsAgeSignalDecision> setAgeSignal({
    required UsercentricsPublisherAgeSignal signal,
  }) {
    throw UnimplementedError();
  }
}
