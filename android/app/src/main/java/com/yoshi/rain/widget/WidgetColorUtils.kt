package com.yoshi.rain.widget

import android.graphics.Color
import androidx.annotation.ColorInt

object WidgetColorUtils {
    fun parseColorOrNull(hex: String?): Int? {
        if (hex.isNullOrBlank()) return null
        return try {
            Color.parseColor(hex)
        } catch (_: IllegalArgumentException) {
            null
        }
    }

    fun isFullyTransparent(@ColorInt color: Int?): Boolean =
        color != null && Color.alpha(color) == 0

    @ColorInt
    fun withOpacity(@ColorInt color: Int, opacityPercent: Int): Int {
        val opacity = opacityPercent.coerceIn(0, 100)
        val alpha = (Color.alpha(color) * opacity) / 100
        return Color.argb(alpha, Color.red(color), Color.green(color), Color.blue(color))
    }
}
