package com.yoshi.rain

import android.content.ActivityNotFoundException
import android.content.Intent
import android.graphics.Paint
import android.graphics.Typeface
import android.graphics.text.TextRunShaper
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            BACKGROUND_CHANNEL,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "openBatterySettings" -> result.success(openBatterySettings())
                "systemFonts" -> {
                    Thread {
                        val fonts = systemFonts()
                        runOnUiThread { result.success(fonts) }
                    }.start()
                }
                else -> result.notImplemented()
            }
        }
    }

    /** Opens Rain app info so the user can adjust battery usage manually. */
    private fun openBatterySettings(): Boolean {
        val appDetailsIntent =
            Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                data = Uri.parse("package:$packageName")
            }
        if (tryStartActivity(appDetailsIntent)) return true

        val batteryListIntent = Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS)
        return tryStartActivity(batteryListIntent)
    }

    private fun tryStartActivity(intent: Intent): Boolean {
        if (intent.resolveActivity(packageManager) == null) return false
        return try {
            startActivity(intent)
            true
        } catch (_: ActivityNotFoundException) {
            false
        } catch (_: SecurityException) {
            false
        }
    }

    /** Returns the device system font bytes when available. */
    private fun systemFonts(): List<Map<String, Any>>? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) return null
        return try {
            val fonts = LinkedHashMap<String, Map<String, Any>>()
            for (weight in intArrayOf(400, 700)) {
                val bytes = fontBytesForWeight(weight) ?: continue
                val key = bytes.contentHashCode().toString() + ":" + bytes.size
                fonts.putIfAbsent(
                    key,
                    mapOf(
                        "weight" to weight,
                        "bytes" to bytes,
                    ),
                )
            }
            fonts.values.toList().ifEmpty { null }
        } catch (_: Exception) {
            null
        }
    }

    private fun fontBytesForWeight(weight: Int): ByteArray? {
        val paint =
            Paint(Paint.ANTI_ALIAS_FLAG).apply {
                typeface = Typeface.create(Typeface.DEFAULT, weight, false)
                textSize = 16f
            }
        val sample = "Rain"
        val glyphs =
            TextRunShaper.shapeTextRun(
                sample,
                0,
                sample.length,
                0,
                sample.length,
                0f,
                0f,
                false,
                paint,
            )
        if (glyphs.glyphCount() <= 0) return null
        val font = glyphs.getFont(0)
        font.file?.let { file ->
            if (file.canRead()) return file.readBytes()
        }
        val buffer = font.buffer.duplicate()
        buffer.rewind()
        val bytes = ByteArray(buffer.remaining())
        buffer.get(bytes)
        return bytes
    }

    companion object {
        private const val BACKGROUND_CHANNEL = "com.yoshi.rain/background"
    }
}
