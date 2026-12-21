package com.yoshi.rain.widget

import android.content.Context
import android.content.res.Configuration
import androidx.annotation.ColorInt
import androidx.core.content.ContextCompat
import com.yoshi.rain.R

/** Default widget colors. */
data class WidgetDefaultColors(
    @ColorInt val background: Int,
    @ColorInt val text: Int,
    @ColorInt val backgroundLight: Int,
    @ColorInt val backgroundDark: Int,
    @ColorInt val textLight: Int,
    @ColorInt val textDark: Int,
)

/** Resolves default widget colors from theme resources. */
object WidgetDefaults {
    /** Resolves light, dark, and current theme colors. */
    fun resolve(context: Context, useDarkPalette: Boolean): WidgetDefaultColors {
        val backgroundLight = background(context, dark = false)
        val backgroundDark = background(context, dark = true)
        val textLight = text(context, dark = false)
        val textDark = text(context, dark = true)
        return WidgetDefaultColors(
            background = if (useDarkPalette) backgroundDark else backgroundLight,
            text = textColor(context),
            backgroundLight = backgroundLight,
            backgroundDark = backgroundDark,
            textLight = textLight,
            textDark = textDark,
        )
    }

    /** Resolves the themed text color from widget resources. */
    @ColorInt
    fun textColor(context: Context): Int =
        ContextCompat.getColor(context, R.color.widget_text)

    /** Default background for the light or dark palette. */
    @ColorInt
    fun background(context: Context, dark: Boolean): Int =
        ContextCompat.getColor(paletteContext(context, dark), R.color.widget_background)

    /** Default text color for the light or dark palette. */
    @ColorInt
    fun text(context: Context, dark: Boolean): Int =
        ContextCompat.getColor(paletteContext(context, dark), R.color.widget_text)

    private fun paletteContext(context: Context, dark: Boolean): Context {
        val config = Configuration(context.resources.configuration)
        val nightFlag =
            if (dark) Configuration.UI_MODE_NIGHT_YES else Configuration.UI_MODE_NIGHT_NO
        config.uiMode =
            (config.uiMode and Configuration.UI_MODE_NIGHT_MASK.inv()) or nightFlag
        return context.createConfigurationContext(config)
    }
}
