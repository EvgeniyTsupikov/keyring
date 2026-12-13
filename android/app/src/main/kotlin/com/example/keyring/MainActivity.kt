package com.example.keyring

import android.os.Bundle
import android.view.WindowManager
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// FlutterFragmentActivity нужна пакету local_auth (системное окно биометрии).
class MainActivity : FlutterFragmentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        // Запрет скриншотов, записи экрана и превью в списке недавних
        // приложений — до первого кадра, по настройке «Разрешить скриншоты».
        // shared_preferences хранит её в FlutterSharedPreferences с префиксом
        // «flutter.».
        val prefs = getSharedPreferences("FlutterSharedPreferences", MODE_PRIVATE)
        applySecureScreen(!prefs.getBoolean("flutter.allowScreenshots", false))
        super.onCreate(savedInstanceState)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "setSecureScreen" -> {
                        applySecureScreen(call.argument<Boolean>("secure") ?: true)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun applySecureScreen(secure: Boolean) {
        if (secure) {
            window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
        } else {
            window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
        }
    }

    private companion object {
        const val CHANNEL = "com.example.keyring/native"
    }
}
