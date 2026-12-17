import 'dart:async';

import 'package:usercentrics_sdk/src/model/additional_consent_mode_data.dart';
import 'package:usercentrics_sdk/src/model/age_signal_decision.dart';
import 'package:usercentrics_sdk/src/model/gpp_data.dart';
import 'package:usercentrics_sdk/src/model/gpp_section_change_payload.dart';
import 'package:usercentrics_sdk/src/model/analytics_event_type.dart';
import 'package:usercentrics_sdk/src/model/banner_init_customization.dart';
import 'package:usercentrics_sdk/src/model/banner_settings.dart';
import 'package:usercentrics_sdk/src/model/ccpa_data.dart';
import 'package:usercentrics_sdk/src/model/cmp_data.dart';
import 'package:usercentrics_sdk/src/model/consent_type.dart';
import 'package:usercentrics_sdk/src/model/logger_level.dart';
import 'package:usercentrics_sdk/src/model/network_mode.dart';
import 'package:usercentrics_sdk/src/model/publisher_age_signal.dart';
import 'package:usercentrics_sdk/src/model/ready_status.dart';
import 'package:usercentrics_sdk/src/model/second_layer_tab.dart';
import 'package:usercentrics_sdk/src/model/service_consent.dart';
import 'package:usercentrics_sdk/src/model/tcf_data.dart';
import 'package:usercentrics_sdk/src/model/tcf_decision_ui_layer.dart';
import 'package:usercentrics_sdk/src/model/user_decision.dart';
import 'package:usercentrics_sdk/src/model/user_response.dart';
import 'package:usercentrics_sdk/src/platform/usercentrics_platform.dart';

// Mock UsercentricsPlatform implementation
class FakeUsercentricsPlatform extends UsercentricsPlatform {
  FakeUsercentricsPlatform(
      {this.consentsAnswer,
      this.controllerIdAnswer,
      this.restoreUserSessionAnswer,
      this.showFirstLayerAnswer,
      this.showSecondLayerAnswer,
      this.statusAnswer,
      this.cmpDataAnswer,
      this.acceptAllAnswer,
      this.acceptAllForTCFAnswer,
      this.denyAllAnswer,
      this.denyAllForTCFAnswer,
      this.saveDecisionsAnswer,
      this.saveDecisionsForTCFAnswer,
      this.saveOptOutForCCPAAnswer,
      this.ccpaDataAnswer,
      this.tcfDataAnswer,
      this.userSessionDataAnswer,
      this.aBTestingVariantAnswer,
      this.acmDataAnswer,
      this.clearUserSessionAnswer,
      this.setAgeSignalAnswer,
      this.onConsentUpdatedAnswer});

  final List<UsercentricsServiceConsent>? consentsAnswer;
  var consentsCount = 0;

  @override
  Future<List<UsercentricsServiceConsent>> get consents {
    consentsCount++;
    return Future.value(consentsAnswer!);
  }

  final String? controllerIdAnswer;
  var controllerIdCount = 0;

  @override
  Future<String> get controllerId {
    controllerIdCount++;
    return Future.value(controllerIdAnswer!);
  }

  var initializeCount = 0;
  String? initializeSettingsIdArgument;
  String? initializeRuleSetIdArgument;
  String? initializeDefaultLanguageArgument;
  UsercentricsLoggerLevel? initializeLoggerLevelArgument;
  int? initializeTimeoutMillisArgument;
  String? initializeVersionArgument;
  NetworkMode? networkModeArgument;
  bool? consentMediationArgument;
  int? initializeInitTimeoutMillisArgument;
  String? initializeControllerIdArgument;
  // ignore: deprecated_member_use_from_same_package
  BannerInitCustomization? initializeBannerCustomizationArgument;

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
    // ignore: deprecated_member_use_from_same_package
    BannerInitCustomization? bannerCustomization,
  }) {
    initializeCount++;
    initializeSettingsIdArgument = settingsId;
    initializeRuleSetIdArgument = ruleSetId;
    initializeDefaultLanguageArgument = defaultLanguage;
    initializeLoggerLevelArgument = loggerLevel;
    initializeTimeoutMillisArgument = timeoutMillis;
    initializeVersionArgument = version;
    networkModeArgument = networkMode;
    consentMediationArgument = consentMediation;
    initializeInitTimeoutMillisArgument = initTimeoutMillis;
    initializeControllerIdArgument = controllerId;
    initializeBannerCustomizationArgument = bannerCustomization;
  }

  final UsercentricsReadyStatus? restoreUserSessionAnswer;
  var restoreUserSessionCount = 0;
  String? restoreUserSessionControllerIdArgument;

  @override
  Future<UsercentricsReadyStatus> restoreUserSession({
    required String controllerId,
  }) {
    restoreUserSessionCount++;
    restoreUserSessionControllerIdArgument = controllerId;
    return Future.value(restoreUserSessionAnswer!);
  }

  final UsercentricsConsentUserResponse? showFirstLayerAnswer;
  var showFirstLayerCount = 0;
  BannerSettings? showFirstLayerSettingsArgument;

  @override
  Future<UsercentricsConsentUserResponse?> showFirstLayer({
    BannerSettings? settings,
  }) {
    showFirstLayerCount++;
    showFirstLayerSettingsArgument = settings;
    return Future.value(showFirstLayerAnswer!);
  }

  final UsercentricsConsentUserResponse? showSecondLayerAnswer;
  var showSecondLayerCount = 0;
  BannerSettings? showSecondLayerSettingsArgument;
  SecondLayerTab? showSecondLayerTabArgument;

  @override
  Future<UsercentricsConsentUserResponse?> showSecondLayer({
    BannerSettings? settings,
    SecondLayerTab? tab,
  }) {
    showSecondLayerCount++;
    showSecondLayerSettingsArgument = settings;
    showSecondLayerTabArgument = tab;
    return Future.value(showSecondLayerAnswer!);
  }

  final UsercentricsReadyStatus? statusAnswer;
  var statusCount = 0;

  @override
  Future<UsercentricsReadyStatus> get status {
    statusCount++;
    return Future.value(statusAnswer!);
  }

  final UsercentricsCMPData? cmpDataAnswer;
  var cmpDataCount = 0;

  @override
  Future<UsercentricsCMPData> get cmpData {
    cmpDataCount++;
    return Future.value(cmpDataAnswer!);
  }

  final List<UsercentricsServiceConsent>? acceptAllAnswer;
  var acceptAllCount = 0;
  UsercentricsConsentType? acceptAllConsentTypeArgument;

  @override
  Future<List<UsercentricsServiceConsent>> acceptAll({
    required UsercentricsConsentType consentType,
  }) {
    acceptAllConsentTypeArgument = consentType;
    acceptAllCount++;
    return Future.value(acceptAllAnswer!);
  }

  final List<UsercentricsServiceConsent>? acceptAllForTCFAnswer;
  var acceptAllForTCFCount = 0;
  UsercentricsConsentType? acceptAllForTCFConsentTypeArgument;
  TCFDecisionUILayer? acceptAllForTCFFromLayerArgument;

  @override
  Future<List<UsercentricsServiceConsent>> acceptAllForTCF({
    required UsercentricsConsentType consentType,
    required TCFDecisionUILayer fromLayer,
  }) {
    acceptAllForTCFConsentTypeArgument = consentType;
    acceptAllForTCFFromLayerArgument = fromLayer;
    acceptAllForTCFCount++;
    return Future.value(acceptAllForTCFAnswer!);
  }

  final List<UsercentricsServiceConsent>? denyAllAnswer;
  var denyAllCount = 0;
  UsercentricsConsentType? denyAllConsentTypeArgument;

  @override
  Future<List<UsercentricsServiceConsent>> denyAll({
    required UsercentricsConsentType consentType,
  }) {
    denyAllConsentTypeArgument = consentType;
    denyAllCount++;
    return Future.value(denyAllAnswer!);
  }

  final List<UsercentricsServiceConsent>? denyAllForTCFAnswer;
  var denyAllForTCFCount = 0;
  UsercentricsConsentType? denyAllForTCFConsentTypeArgument;
  TCFDecisionUILayer? denyAllForTCFFromLayerArgument;
  Map<int, bool>? denyAllForTCFUnsavedPurposeLIDecisionsArgument;

  @override
  Future<List<UsercentricsServiceConsent>> denyAllForTCF({
    required UsercentricsConsentType consentType,
    required TCFDecisionUILayer fromLayer,
    Map<int, bool>? unsavedPurposeLIDecisions,
    Map<int, bool>? unsavedVendorLIDecisions,
  }) {
    denyAllForTCFFromLayerArgument = fromLayer;
    denyAllForTCFConsentTypeArgument = consentType;
    denyAllForTCFUnsavedPurposeLIDecisionsArgument = unsavedPurposeLIDecisions;
    denyAllForTCFCount++;
    return Future.value(denyAllForTCFAnswer!);
  }

  final List<UsercentricsServiceConsent>? saveDecisionsAnswer;
  var saveDecisionsCount = 0;
  UsercentricsConsentType? saveDecisionsConsentTypeArgument;
  List<UserDecision>? saveDecisionsDecisionsArgument;

  @override
  Future<List<UsercentricsServiceConsent>> saveDecisions({
    required List<UserDecision> decisions,
    required UsercentricsConsentType consentType,
  }) {
    saveDecisionsDecisionsArgument = decisions;
    saveDecisionsConsentTypeArgument = consentType;
    saveDecisionsCount++;
    return Future.value(saveDecisionsAnswer!);
  }

  final List<UsercentricsServiceConsent>? saveDecisionsForTCFAnswer;
  var saveDecisionsForTCFCount = 0;
  UsercentricsConsentType? saveDecisionsForTCFConsentTypeArgument;
  TCFUserDecisions? saveDecisionsForTCFDecisionsArgument;
  TCFDecisionUILayer? saveDecisionsForTCFFromLayerArgument;
  List<UserDecision>? saveDecisionsForTCFServiceDecisionsArgument;

  @override
  Future<List<UsercentricsServiceConsent>> saveDecisionsForTCF({
    required TCFUserDecisions tcfDecisions,
    required TCFDecisionUILayer fromLayer,
    required List<UserDecision> serviceDecisions,
    required UsercentricsConsentType consentType,
  }) {
    saveDecisionsForTCFDecisionsArgument = tcfDecisions;
    saveDecisionsForTCFFromLayerArgument = fromLayer;
    saveDecisionsForTCFServiceDecisionsArgument = serviceDecisions;
    saveDecisionsConsentTypeArgument = consentType;
    saveDecisionsForTCFCount++;
    return Future.value(saveDecisionsForTCFAnswer!);
  }

  final List<UsercentricsServiceConsent>? saveOptOutForCCPAAnswer;
  var saveOptOutForCCPACount = 0;
  UsercentricsConsentType? saveOptOutForCCPAConsentTypeArgument;
  bool? saveOptOutForCCPAIsOptedOutArgument;

  @override
  Future<List<UsercentricsServiceConsent>> saveOptOutForCCPA({
    required bool isOptedOut,
    required UsercentricsConsentType consentType,
  }) {
    saveOptOutForCCPAIsOptedOutArgument = isOptedOut;
    saveOptOutForCCPAConsentTypeArgument = consentType;
    saveOptOutForCCPACount++;
    return Future.value(saveOptOutForCCPAAnswer!);
  }

  String? changeLanguageArgument;
  var changeLanguageCount = 0;

  @override
  Future<void> changeLanguage({
    required String language,
  }) {
    changeLanguageArgument = language;
    changeLanguageCount++;
    return Future.value(null);
  }

  int? setCmpIdForTCFArgument;
  var setCmpIdForTCFCount = 0;

  @override
  Future<void> setCmpIdForTCF({
    required int id,
  }) {
    setCmpIdForTCFArgument = id;
    setCmpIdForTCFCount++;
    return Future.value(null);
  }

  final CCPAData? ccpaDataAnswer;
  var ccpaDataCount = 0;

  @override
  Future<CCPAData> get ccpaData {
    ccpaDataCount++;
    return Future.value(ccpaDataAnswer!);
  }

  final TCFData? tcfDataAnswer;
  var tcfDataCount = 0;

  @override
  Future<TCFData> get tcfData {
    tcfDataCount++;
    return Future.value(tcfDataAnswer!);
  }

  final String? userSessionDataAnswer;
  var userSessionDataCount = 0;

  @override
  Future<String> get userSessionData {
    userSessionDataCount++;
    return Future.value(userSessionDataAnswer!);
  }

  final String? aBTestingVariantAnswer;
  var aBTestingVariantCount = 0;

  @override
  Future<String?> get aBTestingVariant {
    aBTestingVariantCount++;
    return Future.value(aBTestingVariantAnswer);
  }

  String? setABTestingVariantArgument;
  var setABTestingVariantCount = 0;

  @override
  Future<void> setABTestingVariant({required String variant}) {
    setABTestingVariantArgument = variant;
    setABTestingVariantCount++;
    return Future.value(null);
  }

  List<UsercentricsAnalyticsEventType> trackCalls = [];

  @override
  Future<void> track({required UsercentricsAnalyticsEventType event}) {
    trackCalls.add(event);
    return Future.value(null);
  }

  final AdditionalConsentModeData? acmDataAnswer;
  var acmDataCount = 0;
  @override
  Future<AdditionalConsentModeData> get additionalConsentModeData {
    acmDataCount++;
    return Future.value(acmDataAnswer!);
  }

  final UsercentricsReadyStatus? clearUserSessionAnswer;
  var clearUserSessionCount = 0;

  @override
  Future<UsercentricsReadyStatus> clearUserSession() {
    clearUserSessionCount++;
    return Future.value(clearUserSessionAnswer!);
  }

  var gppDataCount = 0;

  @override
  Future<GppData> get gppData {
    gppDataCount++;
    return Future.value(const GppData(
      gppString: '',
      applicableSections: [],
      sections: {},
    ));
  }

  var gppStringCount = 0;

  @override
  Future<String?> get gppString {
    gppStringCount++;
    return Future.value(null);
  }

  var setGPPConsentCount = 0;

  @override
  Future<void> setGPPConsent({
    required String sectionName,
    required String fieldName,
    required dynamic value,
  }) {
    setGPPConsentCount++;
    return Future.value(null);
  }

  @override
  Stream<GppSectionChangePayload> get onGppSectionChange {
    return const Stream.empty();
  }

  final Stream<List<UsercentricsServiceConsent>>? onConsentUpdatedAnswer;
  var onConsentUpdatedCount = 0;

  @override
  Stream<List<UsercentricsServiceConsent>> get onConsentUpdated {
    onConsentUpdatedCount++;
    return onConsentUpdatedAnswer ?? const Stream.empty();
  }

  Map<String, dynamic>? dpsMetadataAnswer;
  var dpsMetadataCount = 0;
  String? dpsMetadataTemplateIdArgument;

  @override
  Future<Map<String, dynamic>?> getDpsMetadata({
    required String templateId,
  }) {
    dpsMetadataCount++;
    dpsMetadataTemplateIdArgument = templateId;
    return Future.value(dpsMetadataAnswer);
  }

  @override
  Stream<String?> get onLoginClicked => const Stream.empty();

  @override
  Stream<String?> get onSubscribeClicked => const Stream.empty();

  var notifyLoginSuccessCount = 0;

  @override
  Future<void> notifyLoginSuccess() {
    notifyLoginSuccessCount++;
    return Future.value(null);
  }

  var notifySubscribeSuccessCount = 0;

  @override
  Future<void> notifySubscribeSuccess() {
    notifySubscribeSuccessCount++;
    return Future.value(null);
  }

  var notifySubscriptionLapsedCount = 0;

  @override
  Future<void> notifySubscriptionLapsed() {
    notifySubscriptionLapsedCount++;
    return Future.value(null);
  }

  final UsercentricsAgeSignalDecision? setAgeSignalAnswer;
  var setAgeSignalCount = 0;
  UsercentricsPublisherAgeSignal? setAgeSignalSignalArgument;

  @override
  Future<UsercentricsAgeSignalDecision> setAgeSignal({
    required UsercentricsPublisherAgeSignal signal,
  }) {
    setAgeSignalCount++;
    setAgeSignalSignalArgument = signal;
    return Future.value(setAgeSignalAnswer!);
  }
}
