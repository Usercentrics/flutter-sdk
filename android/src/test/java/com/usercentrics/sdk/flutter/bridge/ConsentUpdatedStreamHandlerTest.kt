package com.usercentrics.sdk.flutter.bridge

import com.usercentrics.sdk.UpdatedConsentPayload
import com.usercentrics.sdk.UsercentricsDisposableEvent
import com.usercentrics.sdk.flutter.api.FakeEventSink
import com.usercentrics.sdk.flutter.mock.GetConsentsMock
import io.mockk.mockk
import io.mockk.verify
import org.junit.Assert.assertEquals
import org.junit.Test

class ConsentUpdatedStreamHandlerTest {

    // Stands for UsercentricsEvent.onConsentUpdated: keeps the callback the handler registers
    private class FakeNativeEvent {
        var subscribeCount = 0
            private set
        val subscriptions = mutableListOf<UsercentricsDisposableEvent<UpdatedConsentPayload>>()
        private var callback: ((UpdatedConsentPayload) -> Unit)? = null

        fun subscribe(callback: (UpdatedConsentPayload) -> Unit): UsercentricsDisposableEvent<UpdatedConsentPayload> {
            subscribeCount++
            this.callback = callback
            return mockk<UsercentricsDisposableEvent<UpdatedConsentPayload>>(relaxed = true)
                .also { subscriptions.add(it) }
        }

        fun emit(payload: UpdatedConsentPayload) {
            callback!!.invoke(payload)
        }
    }

    private val nativeEvent = FakeNativeEvent()
    private val instance = ConsentUpdatedStreamHandler(subscribe = nativeEvent::subscribe)

    private fun payload(consents: List<com.usercentrics.sdk.UsercentricsServiceConsent>) =
        UpdatedConsentPayload(consents = consents, controllerId = "controllerId")

    @Test
    fun testNothingIsSubscribedUntilTheDartStreamIsListened() {
        assertEquals(0, nativeEvent.subscribeCount)
    }

    @Test
    fun testOnListenSubscribesToTheNativeEventOnce() {
        instance.onListen(null, FakeEventSink())

        assertEquals(1, nativeEvent.subscribeCount)
    }

    @Test
    fun testTheUpdatedConsentsAreSentLikeGetConsentsReturnsThem() {
        val sink = FakeEventSink()
        instance.onListen(null, sink)

        nativeEvent.emit(payload(GetConsentsMock.fakeWithData))

        assertEquals(1, sink.successArguments.size)
        assertEquals(GetConsentsMock.expectedWithData, sink.successArguments.first())
    }

    @Test
    fun testEveryUpdateIsSentInOrder() {
        val sink = FakeEventSink()
        instance.onListen(null, sink)

        nativeEvent.emit(payload(GetConsentsMock.fakeWithData))
        nativeEvent.emit(payload(GetConsentsMock.fakeWithoutData))

        assertEquals(
            listOf<Any?>(GetConsentsMock.expectedWithData, GetConsentsMock.expectedWithoutData),
            sink.successArguments
        )
        assertEquals(0, sink.errorCount)
        assertEquals(0, sink.endOfStreamCount)
    }

    @Test
    fun testOnCancelDisposesTheNativeSubscription() {
        instance.onListen(null, FakeEventSink())

        instance.onCancel(null)

        verify(exactly = 1) { nativeEvent.subscriptions.single().dispose() }
    }

    @Test
    fun testOnCancelWithoutListenerDoesNothing() {
        instance.onCancel(null)

        assertEquals(0, nativeEvent.subscribeCount)
    }

    @Test
    fun testDisposeDisposesTheNativeSubscriptionOnlyOnce() {
        instance.onListen(null, FakeEventSink())

        instance.dispose()
        instance.dispose()
        instance.onCancel(null)

        verify(exactly = 1) { nativeEvent.subscriptions.single().dispose() }
    }

    @Test
    fun testListeningAgainDisposesThePreviousSubscription() {
        instance.onListen(null, FakeEventSink())
        instance.onListen(null, FakeEventSink())

        assertEquals(2, nativeEvent.subscribeCount)
        verify(exactly = 1) { nativeEvent.subscriptions.first().dispose() }
        verify(exactly = 0) { nativeEvent.subscriptions.last().dispose() }
    }

}
