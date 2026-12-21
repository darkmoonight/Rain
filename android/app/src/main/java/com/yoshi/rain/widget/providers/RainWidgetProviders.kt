package com.yoshi.rain.widget.providers

import android.content.Context
import android.widget.RemoteViews
import com.yoshi.rain.widget.RainHomeWidgetProvider
import com.yoshi.rain.widget.WidgetBinders
import com.yoshi.rain.widget.WidgetBundle
import com.yoshi.rain.widget.WidgetSize

/** Thin [RainHomeWidgetProvider] subclasses mapped to [WidgetBinders]. */
class WidgetMaterialYouForecast1x1Provider : RainHomeWidgetProvider() {
    override fun buildViews(context: Context, bundle: WidgetBundle, size: WidgetSize): RemoteViews =
        WidgetBinders.materialYouForecast1x1(context, bundle, size)

    override fun fallbackSize(): WidgetSize = WidgetSize(86, 86)
}

class WidgetMaterialYouCurrentProvider : RainHomeWidgetProvider() {
    override fun buildViews(context: Context, bundle: WidgetBundle, size: WidgetSize): RemoteViews =
        WidgetBinders.materialYouCurrent(context, bundle, size)

    override fun fallbackSize(): WidgetSize = WidgetSize(182, 182)
}

class WidgetClockDayHorizontalProvider : RainHomeWidgetProvider() {
    override fun buildViews(context: Context, bundle: WidgetBundle, size: WidgetSize): RemoteViews =
        WidgetBinders.clockHorizontal(context, bundle, size)

    override fun fallbackSize(): WidgetSize = WidgetSize(250, 56)
}
