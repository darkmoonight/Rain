package com.yoshi.rain.tile

import android.content.Context
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.Typeface
import android.graphics.drawable.Icon
import kotlin.math.roundToInt

/** Builds a tintable white-on-alpha QS tile icon with a short temperature string. */
object QsTemperatureIcon {

    private val tempNumber = Regex("""-?\d+(?:[.,]\d+)?""")

    /** Returns an [Icon] showing [temperature] as e.g. `21°` for the Quick Settings tile. */
    fun create(context: Context, temperature: String): Icon {
        val density = context.resources.displayMetrics.density
        val size = (24f * density).roundToInt().coerceAtLeast(24)
        val text = shortTemperature(temperature)

        val bitmap = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        val paint =
            Paint(Paint.ANTI_ALIAS_FLAG).apply {
                color = Color.WHITE
                typeface = Typeface.create(Typeface.DEFAULT_BOLD, Typeface.BOLD)
                textAlign = Paint.Align.CENTER
            }

        // Fit longer values (e.g. -10°) without clipping the 24dp tile icon.
        var textSizePx = 14f * density
        paint.textSize = textSizePx
        while (textSizePx > 8f * density && paint.measureText(text) > size * 0.92f) {
            textSizePx -= density
            paint.textSize = textSizePx
        }

        val x = size / 2f
        val y = size / 2f - (paint.descent() + paint.ascent()) / 2f
        canvas.drawText(text, x, y, paint)
        return Icon.createWithBitmap(bitmap)
    }

    /** Normalizes prefs text like `21°C` / `70°F` to a compact `21°` for the icon. */
    internal fun shortTemperature(raw: String): String {
        if (raw.isBlank() || raw == "--°") return "--°"
        val number =
            tempNumber
                .find(raw)
                ?.value
                ?.replace(',', '.')
                ?.toDoubleOrNull()
                ?: return raw.take(4)
        return "${number.roundToInt()}°"
    }
}
