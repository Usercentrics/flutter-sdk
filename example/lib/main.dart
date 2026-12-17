import 'dart:async';

import 'package:flutter/material.dart';
import 'package:usercentrics_example/gpp_testing.dart';
import 'package:usercentrics_example/webview_integration.dart';
import 'package:usercentrics_sdk/usercentrics_sdk.dart';

import 'build_your_own_ui.dart';
import 'customization_example_1.dart';
import 'customization_example_2.dart';
import 'window_fullscreen_example.dart';

// Build-time flag — shows the consent mediation toggle when true.
// Usage: flutter run --dart-define=MEDIATION_TEST=true
// Omit (or false) for normal builds — safe to publish.
const bool _kMediationTestEnabled =
    bool.fromEnvironment('MEDIATION_TEST', defaultValue: true);

// Settings ID for the sample app. When testing consent mediation this must be a
// settings ID that has the target 3rd-party SDKs configured in the Usercentrics dashboard.
const String _kSettingsId = 'Yi9N3aXia';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: HomePage(),
    );
  }
}

enum _SdkStatus { idle, loading, ready, error }

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  HomePageState createState() => HomePageState();
}

class HomePageState extends State<HomePage> {
  _SdkStatus _sdkStatus = _SdkStatus.idle;
  String? _statusMessage;
  StreamSubscription<List<UsercentricsServiceConsent>>?
      _consentUpdatedSubscription;
  int _consentUpdatedCount = 0;
  String? _lastConsentUpdate;

  @override
  void dispose() {
    _consentUpdatedSubscription?.cancel();
    super.dispose();
  }

  void _initializeUsercentrics() async {
    setState(() {
      _sdkStatus = _SdkStatus.loading;
      _statusMessage = null;
    });

    try {
      Usercentrics.initialize(
        settingsId: _kSettingsId,
        loggerLevel: UsercentricsLoggerLevel.debug,
        consentMediation: _kMediationTestEnabled,
      );

      // Consent-or-Pay: notify the SDK once the host app confirms a successful login/subscription
      // so it can clear stored TCF consent data. The banner is not dismissed automatically.
      Usercentrics.onLoginClicked.listen((url) async {
        await Usercentrics.notifyLoginSuccess();
      });
      Usercentrics.onSubscribeClicked.listen((url) async {
        await Usercentrics.notifySubscribeSuccess();
      });

      // Fires every time the SDK saves consent: after a banner answer and after saveDecisions().
      await _consentUpdatedSubscription?.cancel();
      _consentUpdatedSubscription =
          Usercentrics.onConsentUpdated.listen(_handleConsentUpdated);

      final status = await Usercentrics.status;

      setState(() {
        _sdkStatus = _SdkStatus.ready;
        _statusMessage =
            'SDK ready. shouldCollectConsent: ${status.shouldCollectConsent}';
      });

      if (status.shouldCollectConsent) {
        _showFirstLayer();
      } else {
        applyConsent(status.consents);
      }
    } catch (error) {
      setState(() {
        _sdkStatus = _SdkStatus.error;
        _statusMessage = error.toString();
      });
    }
  }

  void _showFirstLayer({
    BannerSettings? settings,
  }) async {
    try {
      final response = await Usercentrics.showFirstLayer(
        settings: settings,
      );

      _handleUserResponse(response);
    } catch (error) {
      // Handle error
    }
  }

  void _showSecondLayer() async {
    try {
      final response = await Usercentrics.showSecondLayer(
        settings: BannerSettings(
          secondLayer: SecondLayerStyleSettings(
            showCloseButton: true,
            buttonLayout: ButtonLayout.row(
              buttons: [
                const ButtonSettings(type: ButtonType.save),
                const ButtonSettings(type: ButtonType.acceptAll),
              ],
            ),
          ),
        ),
      );

      _handleUserResponse(response);
    } catch (error) {
      // Handle error
    }
  }

  void _handleConsentUpdated(List<UsercentricsServiceConsent> consents) {
    final accepted = consents.where((consent) => consent.status).length;
    final time = DateTime.now().toIso8601String().substring(11, 19);
    setState(() {
      _consentUpdatedCount++;
      _lastConsentUpdate = '#$_consentUpdatedCount at $time: '
          '${consents.length} consents, $accepted accepted';
    });
  }

  // Saves a decision for every non-essential service from code, without the banner: accepts all
  // of them, or denies all of them when they are all accepted already.
  void _saveDecisions() async {
    try {
      final consents = await Usercentrics.consents;
      final services = consents.where((consent) => !consent.isEssential);
      final accept = services.any((consent) => !consent.status);
      await Usercentrics.saveDecisions(
        decisions: services
            .map((consent) =>
                UserDecision(serviceId: consent.templateId, consent: accept))
            .toList(),
        consentType: UsercentricsConsentType.explicit,
      );
    } catch (error) {
      setState(() {
        _statusMessage = error.toString();
      });
    }
  }

  void _handleUserResponse(UsercentricsConsentUserResponse? response) {
    print("Consents -> ${response?.consents}");
    print("User Interaction -> ${response?.userInteraction}");
    print("Controller Id -> ${response?.controllerId}");

    applyConsent(response?.consents);
  }

  static Future<BannerSettings> get abTestingBannerSettings async {
    // 'Activate with Usercentrics' option
    final variant = await Usercentrics.aBTestingVariant;
    switch (variant) {
      case "variantA":
        return const BannerSettings(/* variantA Settings */);
      case "variantB":
        return const BannerSettings(/* variantB Settings */);
      default:
        return const BannerSettings(/* Default Settings */);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isSdkReady = _sdkStatus == _SdkStatus.ready;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Usercentrics Flutter Sample'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              color: _statusColor,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'SDK status: ${_sdkStatus.name.toUpperCase()}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    if (_statusMessage != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        _statusMessage!,
                        style: const TextStyle(fontSize: 12),
                      ),
                    ],
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _sdkStatus == _SdkStatus.loading
                          ? null
                          : _initializeUsercentrics,
                      child: _sdkStatus == _SdkStatus.loading
                          ? const SizedBox(
                              height: 16,
                              width: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Initialize SDK'),
                    ),
                  ],
                ),
              ),
            ),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Last onConsentUpdated event',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _lastConsentUpdate ?? 'No events yet',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: isSdkReady ? () => _showFirstLayer() : null,
              child: const Text("Show First Layer"),
            ),
            ElevatedButton(
              onPressed: isSdkReady ? () => _showSecondLayer() : null,
              child: const Text("Show Second Layer"),
            ),
            ElevatedButton(
              onPressed: isSdkReady ? _saveDecisions : null,
              child: const Text("Save Decisions (toggle all)"),
            ),
            ElevatedButton(
              onPressed: isSdkReady
                  ? () => _showFirstLayer(
                        settings: bannerSettingsCustomizationExample1,
                      )
                  : null,
              child: const Text("Customization Example 1"),
            ),
            ElevatedButton(
              onPressed: isSdkReady
                  ? () => _showFirstLayer(
                        settings: bannerSettingsCustomizationExample2,
                      )
                  : null,
              child: const Text("Customization Example 2"),
            ),
            ElevatedButton(
              onPressed: isSdkReady
                  ? () => _showFirstLayer(
                        settings: bannerSettingsWindowFullscreenExample,
                      )
                  : null,
              child: const Text("Window Fullscreen (Android)"),
            ),
            ElevatedButton(
              onPressed: isSdkReady
                  ? () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const CustomUIPage()),
                      )
                  : null,
              child: const Text("Custom UI"),
            ),
            ElevatedButton(
              onPressed: isSdkReady
                  ? () => Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) =>
                                const WebViewIntegrationPage()),
                      )
                  : null,
              child: const Text("Webview Integration"),
            ),
            ElevatedButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const GppTestingPage()),
              ),
              child: const Text("GPP Testing"),
            ),
            ElevatedButton(
              onPressed: isSdkReady
                  ? () async {
                      await Usercentrics.notifySubscriptionLapsed();
                      setState(() {
                        _statusMessage = 'notifySubscriptionLapsed() called';
                      });
                    }
                  : null,
              child: const Text("Notify Subscription Lapsed"),
            ),
          ],
        ),
      ),
    );
  }

  Color get _statusColor {
    switch (_sdkStatus) {
      case _SdkStatus.idle:
        return Colors.grey.shade200;
      case _SdkStatus.loading:
        return Colors.blue.shade50;
      case _SdkStatus.ready:
        return Colors.green.shade100;
      case _SdkStatus.error:
        return Colors.red.shade100;
    }
  }
}

void applyConsent(List<UsercentricsServiceConsent>? consents) {
  // https://docs.usercentrics.com/cmp_in_app_sdk/latest/apply_consent/apply-consent/#apply-consent-to-each-service
}
