package com.yoshi.rain.widget

import android.content.Context
import android.content.SharedPreferences
import android.content.res.Configuration
import android.util.Log
import org.json.JSONObject

data class WidgetCurrent(
    val location: String,
    val temperature: String,
    val icon: String?,
    val condition: String,
)

data class WidgetHourly(
    val timeMs: Long,
    val temperature: String,
    val icon: String?,
    val condition: String,
)

data class WidgetSettings(
    val timeformat: String,
    val themeMode: String,
    val backgroundColorLight: String?,
    val backgroundColorDark: String?,
    val textColorLight: String?,
    val textColorDark: String?,
    val useDarkPalette: Boolean,
    val backgroundOpacity: Int = 100,
    val paddingDp: Int = 0,
    val font: String = "system",
    val defaults: WidgetDefaultColors? = null,
)

data class WidgetBundle(
    val current: WidgetCurrent?,
    val settings: WidgetSettings,
) {
    val hasData: Boolean get() = current != null
}

object WidgetDataBridge {
    private const val TAG = "WidgetDataBridge"

    /** Loads widget weather payload and appearance settings from HomeWidget prefs. */
    fun load(
        context: Context,
        prefs: SharedPreferences,
        configuration: Configuration = context.resources.configuration,
    ): WidgetBundle {
        val settings = readSettings(context, prefs, configuration)
        val json = prefs.getString("widget_bundle", null) ?: return WidgetBundle(
            current = null,
            settings = settings,
        )

        return try {
            val root = JSONObject(json)
            val current = parseCurrent(root.optJSONObject("current"))
            val hourly = parseHourly(root.optJSONArray("hourly"))
            val skewMs = root.optInt("clockSkewSeconds", 0) * 1000L
            WidgetBundle(
                current = selectCurrent(current, hourly, System.currentTimeMillis() + skewMs),
                settings = settings,
            )
        } catch (e: Exception) {
            Log.w(TAG, "Failed to parse widget_bundle", e)
            WidgetBundle(current = null, settings = settings)
        }
    }

    private fun readSettings(
        context: Context,
        prefs: SharedPreferences,
        configuration: Configuration,
    ): WidgetSettings {
        // Theme mode comes from Flutter; palette slot follows device when mode is `system`.
        val themeMode = prefs.getString("widget_theme_mode", "system") ?: "system"
        val useDarkPalette = WidgetPalette.useDarkPalette(themeMode, configuration)
        return WidgetSettings(
            timeformat = prefs.getString("timeformat", "24") ?: "24",
            themeMode = themeMode,
            backgroundColorLight = prefs.getString("background_color_light", null),
            backgroundColorDark = prefs.getString("background_color_dark", null),
            textColorLight = prefs.getString("text_color_light", null),
            textColorDark = prefs.getString("text_color_dark", null),
            useDarkPalette = useDarkPalette,
            backgroundOpacity = prefInt(prefs, "widget_background_opacity", 100).coerceIn(0, 100),
            paddingDp = prefInt(prefs, "widget_padding", 0).coerceIn(0, 24),
            font = WidgetFonts.resolve(prefs.getString("widget_font", "system")),
            defaults = WidgetDefaults.resolve(context, useDarkPalette),
        )
    }

    private fun prefInt(prefs: SharedPreferences, key: String, default: Int): Int {
        if (!prefs.contains(key)) return default
        return try {
            prefs.getInt(key, default)
        } catch (_: ClassCastException) {
            prefs.getLong(key, default.toLong()).toInt()
        }
    }

    private fun parseCurrent(currentObj: JSONObject?): WidgetCurrent? {
        if (currentObj == null) return null
        return WidgetCurrent(
            location = currentObj.optString("location", ""),
            temperature = currentObj.optString("temperature", "--°"),
            icon = currentObj.optString("icon", null).ifBlankNull(),
            condition = currentObj.optString("condition", ""),
        )
    }

    private fun parseHourly(array: org.json.JSONArray?): List<WidgetHourly> {
        if (array == null) return emptyList()
        val slots = ArrayList<WidgetHourly>(array.length())
        for (i in 0 until array.length()) {
            val obj = array.optJSONObject(i) ?: continue
            val timeMs = obj.optLong("timeMs", Long.MIN_VALUE)
            if (timeMs == Long.MIN_VALUE) continue
            slots.add(
                WidgetHourly(
                    timeMs = timeMs,
                    temperature = obj.optString("temperature", "--°"),
                    icon = obj.optString("icon", null).ifBlankNull(),
                    condition = obj.optString("condition", ""),
                ),
            )
        }
        slots.sortBy { it.timeMs }
        return slots
    }

    /** Selects the hourly slot for the current time. */
    private fun selectCurrent(
        current: WidgetCurrent?,
        hourly: List<WidgetHourly>,
        nowMs: Long,
    ): WidgetCurrent? {
        if (current == null) return null
        if (hourly.isEmpty()) return current
        var chosen = hourly.first()
        for (slot in hourly) {
            if (slot.timeMs <= nowMs) {
                chosen = slot
            } else {
                break
            }
        }
        return current.copy(
            temperature = chosen.temperature.ifBlank { current.temperature },
            icon = chosen.icon ?: current.icon,
            condition = chosen.condition.ifBlank { current.condition },
        )
    }

    private fun String?.ifBlankNull(): String? =
        if (this.isNullOrBlank() || this == "null") null else this
}
