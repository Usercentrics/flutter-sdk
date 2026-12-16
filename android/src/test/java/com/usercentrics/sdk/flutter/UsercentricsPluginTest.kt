package com.usercentrics.sdk.flutter

import com.usercentrics.sdk.flutter.api.FakeFlutterResult
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.mockk.every
import io.mockk.mockk
import io.mockk.verify
import org.junit.Assert.assertEquals
import org.junit.Test

class UsercentricsPluginTest {

    @Test
    fun testTheConsentUpdatedEventChannelIsServedWhileTheEngineIsAttached() {
        val messenger = mockk<BinaryMessenger>(relaxed = true)
        val binding = mockk<FlutterPlugin.FlutterPluginBinding>()
        every { binding.binaryMessenger } returns messenger
        every { binding.flutterAssets } returns mockk()
        val plugin = UsercentricsPlugin()

        plugin.onAttachedToEngine(binding)

        verify(exactly = 1) {
            messenger.setMessageHandler("usercentrics/onConsentUpdated", isNull(inverse = true))
        }
        verify(exactly = 0) { messenger.setMessageHandler("usercentrics/onConsentUpdated", null) }

        plugin.onDetachedFromEngine(binding)

        verify(exactly = 1) { messenger.setMessageHandler("usercentrics/onConsentUpdated", null) }
    }

    @Test
    fun testSetAgeSignalIsRegistered() {
        val result = FakeFlutterResult()

        // No arguments: the bridge itself refuses the call, before it reaches the native SDK
        UsercentricsPlugin().onMethodCall(MethodCall("setAgeSignal", null), result)

        assertEquals(0, result.notImplementedCount)
        assertEquals(1, result.errorCount)
        assertEquals("usercentrics_flutter_setAgeSignal_error", result.errorCodeArgument)
    }

    @Test
    fun testAnUnknownMethodIsNotImplemented() {
        val result = FakeFlutterResult()

        UsercentricsPlugin().onMethodCall(MethodCall("unknownMethod", null), result)

        assertEquals(1, result.notImplementedCount)
        assertEquals(0, result.errorCount)
    }
}
