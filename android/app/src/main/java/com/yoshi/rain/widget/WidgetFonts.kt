package com.yoshi.rain.widget

import androidx.annotation.LayoutRes
import com.yoshi.rain.R

/** Widget font layouts. */
object WidgetFonts {
    const val DEFAULT = "system"

    private val textLayouts =
        mapOf(
            "system" to R.layout.widget_text_system,
            "light" to R.layout.widget_text_light,
            "medium" to R.layout.widget_text_medium,
            "condensed" to R.layout.widget_text_condensed,
            "serif" to R.layout.widget_text_serif,
            "monospace" to R.layout.widget_text_monospace,
        )

    private val clockLayouts =
        mapOf(
            "system" to R.layout.widget_clock_system,
            "light" to R.layout.widget_clock_light,
            "medium" to R.layout.widget_clock_medium,
            "condensed" to R.layout.widget_clock_condensed,
            "serif" to R.layout.widget_clock_serif,
            "monospace" to R.layout.widget_clock_monospace,
        )

    fun resolve(id: String?): String =
        if (id != null && textLayouts.containsKey(id)) id else DEFAULT

    @LayoutRes
    fun textLayout(id: String?, bold: Boolean = false): Int {
        val resolved = resolve(id)
        if (resolved == DEFAULT && bold) return R.layout.widget_text_bold
        return textLayouts.getValue(resolved)
    }

    @LayoutRes
    fun clockLayout(id: String?, light: Boolean = false): Int {
        val resolved = resolve(id)
        if (resolved == DEFAULT && light) return R.layout.widget_clock_light
        return clockLayouts.getValue(resolved)
    }
}
