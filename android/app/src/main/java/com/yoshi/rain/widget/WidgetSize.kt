package com.yoshi.rain.widget

import android.appwidget.AppWidgetManager
import android.os.Bundle

/** Home-screen widget size. */
data class WidgetSize(
    val widthDp: Int,
    val heightDp: Int,
) {
    val minSideDp: Int get() = minOf(widthDp, heightDp)

    companion object {
        fun from(options: Bundle?, fallbackWidthDp: Int, fallbackHeightDp: Int): WidgetSize {
            val width =
                options?.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, 0) ?: 0
            val height =
                options?.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT, 0) ?: 0
            return WidgetSize(
                widthDp = if (width > 0) width else fallbackWidthDp,
                heightDp = if (height > 0) height else fallbackHeightDp,
            )
        }
    }
}
