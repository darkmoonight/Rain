package com.yoshi.rain.widget

import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import android.text.format.DateFormat
import android.util.TypedValue
import android.view.Gravity
import android.widget.RemoteViews
import androidx.annotation.DimenRes
import androidx.annotation.IdRes
import com.yoshi.rain.MainActivity
import com.yoshi.rain.R
import java.util.Locale
import kotlin.math.roundToInt

/**
 * Binds cached weather data into Material You home-screen widget layouts.
 */
object WidgetBinders {

    private const val COMPACT_BASE_DP = 86f
    private const val CURRENT_BASE_DP = 182f

    private fun temperatureWithDegreeOnly(raw: String): String {
        if (raw.isBlank() || raw == "--°") return raw
        val number = Regex("""-?\d+(?:[.,]\d+)?""")
            .find(raw)
            ?.value
            ?.replace(',', '.')
            ?.toDoubleOrNull()
            ?: return raw
        return "${number.roundToInt()}°"
    }

    /** Builds the 1x1 Material You forecast widget. */
    fun materialYouForecast1x1(
        context: Context,
        bundle: WidgetBundle,
        size: WidgetSize,
    ): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.widget_material_you_forecast_1x1)
        applyClick(context, views, android.R.id.background)
        applyExtraPadding(
            context,
            views,
            R.id.widget_material_you_forecast_content,
            R.dimen.widget_forecast_content_padding,
            bundle.settings.paddingDp,
        )
        val current = bundle.current ?: return views

        val scale = scaleFor(size.minSideDp, COMPACT_BASE_DP)
        setSquareSize(
            views,
            R.id.widget_material_you_forecast_currentIcon,
            dimenDp(context, R.dimen.widget_icon_compact_size) * scale,
        )
        attachText(
            context,
            views,
            R.id.widget_material_you_forecast_temp_slot,
            bundle.settings,
            temperatureWithDegreeOnly(current.temperature),
            dimenSp(context, R.dimen.widget_degree_compact_text_size) * scale,
            Gravity.CENTER,
            bold = true,
            unit = TypedValue.COMPLEX_UNIT_SP,
        )
        WidgetIconHelper.setIcon(views, R.id.widget_material_you_forecast_currentIcon, current.icon)
        WidgetIconHelper.applyColors(
            context,
            views,
            R.id.widget_material_you_forecast_bg,
            R.drawable.widget_m3_background,
            bundle.settings,
            intArrayOf(),
            size,
            containerViewId = android.R.id.background,
        )
        return views
    }

    /** Builds the Material You current-conditions widget. */
    fun materialYouCurrent(
        context: Context,
        bundle: WidgetBundle,
        size: WidgetSize,
    ): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.widget_material_you_current)
        applyClick(context, views, R.id.widget_material_you_current)
        applyExtraPadding(
            context,
            views,
            R.id.widget_material_you_current_content,
            basePaddingDimen = 0,
            paddingDp = bundle.settings.paddingDp,
        )
        val current = bundle.current ?: return views

        val scale = scaleFor(size.minSideDp, CURRENT_BASE_DP)
        val iconMargin = dimenDp(context, R.dimen.widget_current_icon_margin) * scale
        setSquareSize(
            views,
            R.id.widget_material_you_current_currentIcon,
            dimenDp(context, R.dimen.widget_current_icon_size) * scale,
        )
        setMarginDp(
            views,
            R.id.widget_material_you_current_currentIcon,
            startDp = iconMargin,
            bottomDp = dimenDp(context, R.dimen.widget_current_icon_margin_bottom) * scale,
        )
        setMarginDp(
            views,
            R.id.widget_material_you_current_temp_slot,
            topDp = dimenDp(context, R.dimen.widget_current_temp_margin_top) * scale,
        )
        setHorizontalPaddingDp(
            context,
            views,
            R.id.widget_material_you_current_temp_slot,
            startDp = iconMargin,
            endDp = dimenDp(context, R.dimen.widget_current_temp_padding_end) * scale,
        )
        attachText(
            context,
            views,
            R.id.widget_material_you_current_temp_slot,
            bundle.settings,
            temperatureWithDegreeOnly(current.temperature),
            dimenDp(context, R.dimen.widget_current_temp_text_size) * scale,
            Gravity.CENTER,
            unit = TypedValue.COMPLEX_UNIT_DIP,
        )
        WidgetIconHelper.setIcon(views, R.id.widget_material_you_current_currentIcon, current.icon)
        WidgetIconHelper.applyColors(
            context,
            views,
            R.id.widget_material_you_current_bg,
            R.drawable.widget_m3_current_background,
            bundle.settings,
            intArrayOf(),
            size,
            containerViewId = R.id.widget_material_you_current,
        )
        return views
    }

    fun clockHorizontal(
        context: Context,
        bundle: WidgetBundle,
        size: WidgetSize,
    ): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.widget_clock_day_horizontal)
        applyClick(context, views, R.id.widget_clock_day)
        applyClockPadding(context, views, bundle.settings.paddingDp)
        val current = bundle.current ?: return views

        val scale = clockScale(size.heightDp)
        setSquareSize(
            views,
            R.id.widget_clock_day_icon,
            dimenDp(context, R.dimen.widget_clock_bar_icon_size) * scale,
        )
        attachClock(
            context,
            views,
            R.id.widget_clock_day_clock_slot,
            bundle.settings,
            bundle.settings.timeformat,
            dimenSp(context, R.dimen.widget_clock_bar_time_text_size) * scale,
            light = true,
        )
        val datePattern =
            DateFormat.getBestDateTimePattern(Locale.getDefault(), "EEEdMMM")
        val dateSize = dimenSp(context, R.dimen.widget_content_text_size) * scale
        attachClock(
            context,
            views,
            R.id.widget_clock_day_date_slot,
            bundle.settings,
            timeformat = null,
            sizeSp = dateSize,
            format12 = datePattern,
            format24 = datePattern,
        )

        val subtitleText = buildString {
            if (current.location.isNotBlank()) append(current.location)
            val temp = temperatureWithDegreeOnly(current.temperature)
            if (temp.isNotBlank()) {
                if (isNotEmpty()) append(' ')
                append(temp)
            }
        }
        attachText(
            context,
            views,
            R.id.widget_clock_day_subtitle_slot,
            bundle.settings,
            subtitleText,
            dateSize,
            Gravity.END or Gravity.CENTER_VERTICAL,
        )

        WidgetIconHelper.setIcon(views, R.id.widget_clock_day_icon, current.icon)

        WidgetIconHelper.applyColors(
            context,
            views,
            R.id.widget_clock_day_bg,
            R.drawable.widget_m3_background,
            bundle.settings,
            intArrayOf(),
            size,
            containerViewId = R.id.widget_clock_day,
        )
        return views
    }

    private fun attachText(
        context: Context,
        parent: RemoteViews,
        @IdRes slotId: Int,
        settings: WidgetSettings,
        text: CharSequence,
        size: Float,
        gravity: Int,
        bold: Boolean = false,
        unit: Int = TypedValue.COMPLEX_UNIT_SP,
    ) {
        val nested = RemoteViews(context.packageName, WidgetFonts.textLayout(settings.font, bold))
        nested.setTextViewText(R.id.widget_font_text, text)
        nested.setTextViewTextSize(R.id.widget_font_text, unit, size)
        nested.setInt(R.id.widget_font_text, "setGravity", gravity)
        WidgetIconHelper.applyTextColors(
            context,
            nested,
            intArrayOf(R.id.widget_font_text),
            settings,
        )
        parent.removeAllViews(slotId)
        parent.addView(slotId, nested)
    }

    private fun attachClock(
        context: Context,
        parent: RemoteViews,
        @IdRes slotId: Int,
        settings: WidgetSettings,
        timeformat: String?,
        sizeSp: Float,
        format12: String? = null,
        format24: String? = null,
        light: Boolean = false,
    ) {
        val nested = RemoteViews(context.packageName, WidgetFonts.clockLayout(settings.font, light))
        nested.setTextViewTextSize(R.id.widget_font_clock, TypedValue.COMPLEX_UNIT_SP, sizeSp)
        val use12 = timeformat == "12"
        val twelve = format12 ?: if (use12) "h:mm" else "HH:mm"
        val twentyFour = format24 ?: "HH:mm"
        nested.setCharSequence(R.id.widget_font_clock, "setFormat12Hour", twelve)
        nested.setCharSequence(R.id.widget_font_clock, "setFormat24Hour", twentyFour)
        WidgetIconHelper.applyTextColors(
            context,
            nested,
            intArrayOf(R.id.widget_font_clock),
            settings,
        )
        parent.removeAllViews(slotId)
        parent.addView(slotId, nested)
    }

    private fun scaleFor(actualDp: Int, baseDp: Float): Float =
        (actualDp / baseDp).coerceIn(0.55f, 1.7f)

    private fun clockScale(heightDp: Int): Float =
        (heightDp / 72f).coerceIn(0.7f, 1f)

    private fun applyClockPadding(context: Context, views: RemoteViews, paddingDp: Int) {
        val basePx = context.resources.getDimensionPixelSize(R.dimen.widget_content_padding)
        val extraPx = (paddingDp * context.resources.displayMetrics.density).roundToInt()
        val px = basePx + extraPx
        views.setViewPadding(R.id.widget_clock_day_weather, px, 0, px, 0)
    }

    private fun applyExtraPadding(
        context: Context,
        views: RemoteViews,
        @IdRes viewId: Int,
        @DimenRes basePaddingDimen: Int,
        paddingDp: Int,
    ) {
        val basePx =
            if (basePaddingDimen == 0) {
                0
            } else {
                context.resources.getDimensionPixelSize(basePaddingDimen)
            }
        val extraPx = (paddingDp * context.resources.displayMetrics.density).roundToInt()
        val px = basePx + extraPx
        views.setViewPadding(viewId, px, px, px, px)
    }

    private fun dimenDp(context: Context, @DimenRes id: Int): Float =
        context.resources.getDimension(id) / context.resources.displayMetrics.density

    private fun dimenSp(context: Context, @DimenRes id: Int): Float =
        context.resources.getDimension(id) / context.resources.displayMetrics.scaledDensity

    private fun setSquareSize(views: RemoteViews, @IdRes viewId: Int, sizeDp: Float) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) return
        views.setViewLayoutWidth(viewId, sizeDp, TypedValue.COMPLEX_UNIT_DIP)
        views.setViewLayoutHeight(viewId, sizeDp, TypedValue.COMPLEX_UNIT_DIP)
    }

    private fun setMarginDp(
        views: RemoteViews,
        @IdRes viewId: Int,
        startDp: Float? = null,
        topDp: Float? = null,
        bottomDp: Float? = null,
    ) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) return
        startDp?.let {
            views.setViewLayoutMargin(viewId, RemoteViews.MARGIN_START, it, TypedValue.COMPLEX_UNIT_DIP)
        }
        topDp?.let {
            views.setViewLayoutMargin(viewId, RemoteViews.MARGIN_TOP, it, TypedValue.COMPLEX_UNIT_DIP)
        }
        bottomDp?.let {
            views.setViewLayoutMargin(viewId, RemoteViews.MARGIN_BOTTOM, it, TypedValue.COMPLEX_UNIT_DIP)
        }
    }

    private fun setHorizontalPaddingDp(
        context: Context,
        views: RemoteViews,
        @IdRes viewId: Int,
        startDp: Float,
        endDp: Float,
    ) {
        val density = context.resources.displayMetrics.density
        val startPx = (startDp * density).roundToInt()
        val endPx = (endDp * density).roundToInt()
        val rtl =
            context.resources.configuration.layoutDirection ==
                android.view.View.LAYOUT_DIRECTION_RTL
        views.setViewPadding(
            viewId,
            if (rtl) endPx else startPx,
            0,
            if (rtl) startPx else endPx,
            0,
        )
    }

    private fun applyClick(context: Context, views: RemoteViews, viewId: Int) {
        val flags = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        } else {
            PendingIntent.FLAG_UPDATE_CURRENT
        }
        views.setOnClickPendingIntent(
            viewId,
            PendingIntent.getActivity(
                context,
                0,
                Intent(context, MainActivity::class.java),
                flags,
            ),
        )
    }
}
