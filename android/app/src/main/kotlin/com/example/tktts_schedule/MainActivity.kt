package com.example.tktts_schedule

import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.view.RoundedCorner
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "tktts_schedule/file_open"
    private var initialFileBytes: ByteArray? = null
    private var methodChannel: MethodChannel? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        initialFileBytes = extractBytesFromIntent(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        extractBytesFromIntent(intent)?.let { bytes ->
            methodChannel?.invokeMethod("onFileOpened", bytes)
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        methodChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
        methodChannel?.setMethodCallHandler { call, result ->
            when (call.method) {
                "getInitialFile" -> {
                    result.success(initialFileBytes)
                    initialFileBytes = null
                }
                "getBottomRadius" -> {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                        val density = resources.displayMetrics.density
                        val existingInsets = window.decorView.rootWindowInsets
                        
                        if (existingInsets != null) {
                            val bottomLeft = existingInsets.getRoundedCorner(RoundedCorner.POSITION_BOTTOM_LEFT)?.radius ?: 0
                            val bottomRight = existingInsets.getRoundedCorner(RoundedCorner.POSITION_BOTTOM_RIGHT)?.radius ?: 0
                            result.success(mapOf(
                                "bottomLeft" to (bottomLeft / density).toDouble(),
                                "bottomRight" to (bottomRight / density).toDouble()
                            ))
                        } else {
                            window.decorView.setOnApplyWindowInsetsListener { view, insets ->
                                view.setOnApplyWindowInsetsListener(null)
                                val bottomLeft = insets.getRoundedCorner(RoundedCorner.POSITION_BOTTOM_LEFT)?.radius ?: 0
                                val bottomRight = insets.getRoundedCorner(RoundedCorner.POSITION_BOTTOM_RIGHT)?.radius ?: 0
                                result.success(mapOf(
                                    "bottomLeft" to (bottomLeft / density).toDouble(),
                                    "bottomRight" to (bottomRight / density).toDouble()
                                ))
                                insets
                            }
                        }
                    } else {
                        result.success(null)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun extractBytesFromIntent(intent: Intent?): ByteArray? {
        if (intent?.action == Intent.ACTION_VIEW) {
            val uri: Uri = intent.data ?: return null
            return try {
                contentResolver.openInputStream(uri)?.use { it.readBytes() }
            } catch (e: Exception) {
                null
            }
        }
        return null
    }
}