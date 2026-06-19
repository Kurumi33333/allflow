package com.example.allflow

import android.os.Build
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            DISPLAY_REFRESH_RATE_CHANNEL
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "setHighRefreshRateEnabled" -> {
                    val enabled = call.argument<Boolean>("enabled") ?: true
                    result.success(applyHighRefreshRate(enabled))
                }

                else -> result.notImplemented()
            }
        }
    }

    private fun applyHighRefreshRate(enabled: Boolean): Boolean {
        val targetRefreshRate = if (enabled) highestRefreshRate() else DEFAULT_REFRESH_RATE
        val attributes = window.attributes
        if (attributes.preferredRefreshRate == targetRefreshRate) {
            return targetRefreshRate > DEFAULT_REFRESH_RATE
        }
        attributes.preferredRefreshRate = targetRefreshRate
        window.attributes = attributes
        return targetRefreshRate > DEFAULT_REFRESH_RATE
    }

    private fun highestRefreshRate(): Float {
        val activeDisplay = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            display
        } else {
            @Suppress("DEPRECATION")
            windowManager.defaultDisplay
        } ?: return DEFAULT_REFRESH_RATE

        val fallback = activeDisplay.refreshRate.coerceAtLeast(DEFAULT_REFRESH_RATE)
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) {
            return fallback
        }

        val currentMode = activeDisplay.mode ?: return fallback
        val supportedModes = activeDisplay.supportedModes
        if (supportedModes.isEmpty()) {
            return fallback
        }
        val sameSizeModes = supportedModes.filter { mode ->
            mode.physicalWidth == currentMode.physicalWidth &&
                mode.physicalHeight == currentMode.physicalHeight
        }
        val candidateModes = sameSizeModes.ifEmpty { supportedModes.toList() }
        return candidateModes.maxOf { mode -> mode.refreshRate }.coerceAtLeast(fallback)
    }

    private companion object {
        const val DISPLAY_REFRESH_RATE_CHANNEL = "allflow/display_refresh_rate"
        const val DEFAULT_REFRESH_RATE = 0f
    }
}
