package com.usercentrics.sdk.flutter.api

import io.flutter.plugin.common.EventChannel

internal class FakeEventSink : EventChannel.EventSink {

    val successArguments = mutableListOf<Any?>()

    override fun success(event: Any?) {
        successArguments.add(event)
    }

    var errorCount: Int = 0
        private set

    override fun error(errorCode: String?, errorMessage: String?, errorDetails: Any?) {
        errorCount++
    }

    var endOfStreamCount: Int = 0
        private set

    override fun endOfStream() {
        endOfStreamCount++
    }

}
