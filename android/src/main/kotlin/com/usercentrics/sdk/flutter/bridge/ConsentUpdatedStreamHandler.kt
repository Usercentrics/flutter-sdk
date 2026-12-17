package com.usercentrics.sdk.flutter.bridge

import com.usercentrics.sdk.UpdatedConsentPayload
import com.usercentrics.sdk.UsercentricsDisposableEvent
import com.usercentrics.sdk.UsercentricsEvent
import com.usercentrics.sdk.flutter.serializer.serialize
import io.flutter.plugin.common.EventChannel

/**
 * Serves the `usercentrics/onConsentUpdated` EventChannel: every native consent update is sent to
 * Dart as the consents list, serialized exactly like the `getConsents` result.
 *
 * Like `onGppSectionChange`, the native subscription lives as long as the Dart stream has a
 * listener (subscribed in [onListen], disposed in [onCancel]) and is also disposed when the plugin
 * detaches from the engine ([dispose]). The native SDK calls back on the main thread, which is the
 * thread an [EventChannel.EventSink] needs.
 */
internal class ConsentUpdatedStreamHandler(
    // The native event is only touched when a Dart listener subscribes.
    private val subscribe: ((UpdatedConsentPayload) -> Unit) -> UsercentricsDisposableEvent<UpdatedConsentPayload> =
        { callback -> UsercentricsEvent.onConsentUpdated(callback) },
) : EventChannel.StreamHandler {

    private var subscription: UsercentricsDisposableEvent<UpdatedConsentPayload>? = null

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        dispose()
        subscription = subscribe { payload ->
            events?.success(payload.consents.map { it.serialize() })
        }
    }

    override fun onCancel(arguments: Any?) {
        dispose()
    }

    fun dispose() {
        subscription?.dispose()
        subscription = null
    }
}
