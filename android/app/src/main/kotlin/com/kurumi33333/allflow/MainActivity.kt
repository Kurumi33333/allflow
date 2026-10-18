package com.kurumi33333.allflow

import android.content.ClipDescription
import android.content.ClipboardManager
import android.os.Build
import android.os.Bundle
import android.graphics.Color
import android.view.View
import android.view.Window
import android.view.WindowInsetsController
import android.view.WindowManager
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        applyWhiteSystemBars(window)
    }

    private fun applyWhiteSystemBars(window: Window) {
        window.clearFlags(
            WindowManager.LayoutParams.FLAG_TRANSLUCENT_STATUS or
                WindowManager.LayoutParams.FLAG_TRANSLUCENT_NAVIGATION
        )
        window.addFlags(WindowManager.LayoutParams.FLAG_DRAWS_SYSTEM_BAR_BACKGROUNDS)
        window.statusBarColor = Color.WHITE
        window.navigationBarColor = Color.WHITE
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            window.navigationBarDividerColor = Color.WHITE
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            window.isStatusBarContrastEnforced = false
            window.isNavigationBarContrastEnforced = false
        }
        val decorView = window.decorView
        var flags = View.SYSTEM_UI_FLAG_LIGHT_STATUS_BAR
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            flags = flags or View.SYSTEM_UI_FLAG_LIGHT_NAVIGATION_BAR
        }
        decorView.systemUiVisibility = decorView.systemUiVisibility or flags
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            decorView.windowInsetsController?.setSystemBarsAppearance(
                WindowInsetsController.APPEARANCE_LIGHT_STATUS_BARS or
                    WindowInsetsController.APPEARANCE_LIGHT_NAVIGATION_BARS,
                WindowInsetsController.APPEARANCE_LIGHT_STATUS_BARS or
                    WindowInsetsController.APPEARANCE_LIGHT_NAVIGATION_BARS,
            )
        }
    }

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

                "getRefreshRateSnapshot" -> {
                    result.success(refreshRateSnapshot())
                }

                else -> result.notImplemented()
            }
        }
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CLIPBOARD_CHANNEL
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "clipInfo" -> result.success(clipInfo())
                else -> result.notImplemented()
            }
        }
    }

    // Reads only the clip description: unlike reading the clip itself, this
    // never shows Android 12+'s "pasted" toast, so it is safe on every resume.
    private fun clipInfo(): Map<String, Any>? {
        val clipboard = getSystemService(ClipboardManager::class.java) ?: return null
        if (!clipboard.hasPrimaryClip()) return null
        val description = clipboard.primaryClipDescription ?: return null
        val hasText = description.hasMimeType(ClipDescription.MIMETYPE_TEXT_PLAIN) ||
            description.hasMimeType(ClipDescription.MIMETYPE_TEXT_HTML)
        val timestamp =
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) description.timestamp else 0L
        val sensitive = Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
            description.extras?.getBoolean(ClipDescription.EXTRA_IS_SENSITIVE) == true
        return mapOf(
            "hasText" to hasText,
            "timestamp" to timestamp,
            "sensitive" to sensitive,
        )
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

    private fun refreshRateSnapshot(): Map<String, Any> {
        val activeDisplay = activeDisplay()
        return mapOf(
            "currentRefreshRate" to (activeDisplay?.refreshRate ?: DEFAULT_REFRESH_RATE).toDouble(),
            "preferredRefreshRate" to window.attributes.preferredRefreshRate.toDouble(),
            "highestRefreshRate" to highestRefreshRate().toDouble(),
        )
    }

    private fun highestRefreshRate(): Float {
        val activeDisplay = activeDisplay() ?: return DEFAULT_REFRESH_RATE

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

    private fun activeDisplay() =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            display
        } else {
            @Suppress("DEPRECATION")
            windowManager.defaultDisplay
        }

    private companion object {
        const val DISPLAY_REFRESH_RATE_CHANNEL = "allflow/display_refresh_rate"
        const val CLIPBOARD_CHANNEL = "allflow/clipboard"
        const val DEFAULT_REFRESH_RATE = 0f
    }
}
