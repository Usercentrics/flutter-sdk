package com.usercentrics.sdk.flutter

import android.app.Activity
import androidx.annotation.NonNull
import com.usercentrics.sdk.flutter.api.ConsentOrPayEventNotifier
import com.usercentrics.sdk.flutter.api.FlutterActivityProvider
import com.usercentrics.sdk.flutter.api.FlutterAssetsProvider
import com.usercentrics.sdk.flutter.api.FlutterMethodCallWrapper
import com.usercentrics.sdk.flutter.api.UsercentricsBannerProxyImpl
import com.usercentrics.sdk.flutter.bridge.*
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.FlutterPlugin.FlutterAssets
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import com.usercentrics.sdk.UsercentricsEvent
import com.usercentrics.sdk.services.gpp.GppSectionChangePayload
import com.usercentrics.sdk.flutter.serializer.serialize
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result

/** UsercentricsPlugin */
class UsercentricsPlugin : FlutterPlugin,
    MethodCallHandler,
    ActivityAware,
    FlutterActivityProvider,
    FlutterAssetsProvider {

    private lateinit var channel: MethodChannel
    private var gppSectionChangeEventChannel: EventChannel? = null
    private var gppSectionChangeSubscription: com.usercentrics.sdk.UsercentricsDisposableEvent<GppSectionChangePayload>? = null
    private var consentUpdatedEventChannel: EventChannel? = null
    private val consentUpdatedStreamHandler = ConsentUpdatedStreamHandler()
    private var activityBinding: ActivityPluginBinding? = null
    private var flutterAssets: FlutterAssets? = null

    private val consentOrPayEventNotifier = ConsentOrPayEventNotifier()
    private var loginClickedEventChannel: EventChannel? = null
    private var subscribeClickedEventChannel: EventChannel? = null

    private val methods: Map<String, MethodBridge> by lazy {
        listOf(
            InitializeBridge(
                activityProvider = this
            ),
            IsReadyBridge(),
            ShowFirstLayerBridge(
                assetsProvider = this,
                activityProvider = this,
                bannerProxy = UsercentricsBannerProxyImpl(this, consentOrPayEventNotifier),
            ),
            ShowSecondLayerBridge(
                assetsProvider = this,
                activityProvider = this,
                bannerProxy = UsercentricsBannerProxyImpl(this),
            ),
            GetConsentsBridge(),
            GetControllerIdBridge(),
            RestoreUserSessionBridge(),
            GetCMPDataBridge(),
            AcceptAllBridge(),
            AcceptAllForTCFBridge(),
            ChangeLanguageBridge(),
            DenyAllBridge(),
            DenyAllForTCFBridge(),
            GetTCFDataBridge(),
            GetUserSessionDataBridge(),
            GetUSPDataBridge(),
            SaveDecisionsBridge(),
            SaveDecisionsForTCFBridge(),
            SaveOptOutForCCPABridge(),
            SetCMPIdBridge(),
            GetABTestingVariantBridge(),
            SetABTestingVariantBridge(),
            TrackBridge(),
            GetAdditionalConsentModeDataBridge(),
            ClearUserSessionBridge(),
            GetGPPDataBridge(),
            GetGPPStringBridge(),
            SetGPPConsentBridge(),
            GetDpsMetadataBridge(),
            NotifyLoginSuccessBridge(),
            NotifySubscribeSuccessBridge(),
            NotifySubscriptionLapsedBridge(),
            SetAgeSignalBridge(),
        ).associateBy { it.name }
    }

    override fun onMethodCall(@NonNull call: MethodCall, @NonNull result: Result) {
        runCatching {
            val method = methods[call.method]
            if (method != null) {
                method.invoke(FlutterMethodCallWrapper(call), result)
            } else {
                result.notImplemented()
            }
        }.onFailure {
            result.error(
                "usercentrics_flutter_error",
                "An error has occurred: ${it.message}",
                it
            )
        }
    }

    override fun provide(): Activity? = activityBinding?.activity

    override fun getAssetFilePathByName(assetFileName: String): String? =
        flutterAssets?.getAssetFilePathByName(assetFileName)

    //region Plugin lifecycle
    override fun onAttachedToEngine(@NonNull binding: FlutterPlugin.FlutterPluginBinding) {
        flutterAssets = binding.flutterAssets
        channel = MethodChannel(binding.binaryMessenger, "usercentrics")
        channel.setMethodCallHandler(this)

        gppSectionChangeEventChannel = EventChannel(binding.binaryMessenger, "usercentrics/onGppSectionChange")
        gppSectionChangeEventChannel?.setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                gppSectionChangeSubscription = UsercentricsEvent.onGppSectionChange { payload ->
                    events?.success(payload.serialize())
                }
            }

            override fun onCancel(arguments: Any?) {
                gppSectionChangeSubscription?.dispose()
                gppSectionChangeSubscription = null
            }
        })

        consentUpdatedEventChannel = EventChannel(binding.binaryMessenger, "usercentrics/onConsentUpdated")
        consentUpdatedEventChannel?.setStreamHandler(consentUpdatedStreamHandler)

        loginClickedEventChannel = EventChannel(binding.binaryMessenger, "usercentrics/onLoginClicked")
        loginClickedEventChannel?.setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                consentOrPayEventNotifier.loginClickedSink = events
            }

            override fun onCancel(arguments: Any?) {
                consentOrPayEventNotifier.loginClickedSink = null
            }
        })

        subscribeClickedEventChannel = EventChannel(binding.binaryMessenger, "usercentrics/onSubscribeClicked")
        subscribeClickedEventChannel?.setStreamHandler(object : EventChannel.StreamHandler {
            override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                consentOrPayEventNotifier.subscribeClickedSink = events
            }

            override fun onCancel(arguments: Any?) {
                consentOrPayEventNotifier.subscribeClickedSink = null
            }
        })
    }

    override fun onDetachedFromEngine(@NonNull binding: FlutterPlugin.FlutterPluginBinding) {
        flutterAssets = null
        channel.setMethodCallHandler(null)
        gppSectionChangeSubscription?.dispose()
        gppSectionChangeSubscription = null
        gppSectionChangeEventChannel?.setStreamHandler(null)
        gppSectionChangeEventChannel = null
        consentUpdatedStreamHandler.dispose()
        consentUpdatedEventChannel?.setStreamHandler(null)
        consentUpdatedEventChannel = null
        consentOrPayEventNotifier.loginClickedSink = null
        consentOrPayEventNotifier.subscribeClickedSink = null
        loginClickedEventChannel?.setStreamHandler(null)
        loginClickedEventChannel = null
        subscribeClickedEventChannel?.setStreamHandler(null)
        subscribeClickedEventChannel = null
    }

    override fun onAttachedToActivity(activityBinding: ActivityPluginBinding) {
        this.activityBinding = activityBinding
    }

    override fun onDetachedFromActivity() {
        this.activityBinding = null
    }

    override fun onDetachedFromActivityForConfigChanges() = onDetachedFromActivity()

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) =
        onAttachedToActivity(binding)
    //endregion
}


