package com.becoming.becoming

import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Intent
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var channel: MethodChannel? = null

    /** Talks to lib/core/services/widget_service.dart. */
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        channel = MethodChannel(messenger, "becoming/widget").apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "save" -> {
                        SmallStreakWidget.save(this@MainActivity, call.arguments as String)
                        result.success(null)
                    }
                    "canPin" -> result.success(canPin())
                    "pin" -> result.success(canPin() && pin())
                    else -> result.notImplemented()
                }
            }
        }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        channel?.setMethodCallHandler(null)
        channel = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    /** The widget was tapped while the app was still open somewhere. */
    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        if (intent.action == SmallStreakWidget.OPEN) channel?.invokeMethod("open", null)
    }

    private fun canPin() = Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&
        AppWidgetManager.getInstance(this).isRequestPinAppWidgetSupported

    private fun pin(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return false
        return AppWidgetManager.getInstance(this).requestPinAppWidget(
            ComponentName(this, SmallStreakWidget::class.java), null, null,
        )
    }
}
