package com.yoshi.rain.widget

import android.content.Context
import android.content.res.ColorStateList
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.PorterDuff
import android.os.Build
import android.util.Log
import android.view.View
import android.widget.RemoteViews
import androidx.annotation.ColorInt
import androidx.annotation.DrawableRes
import androidx.annotation.IdRes
import androidx.core.content.ContextCompat
import androidx.core.graphics.drawable.DrawableCompat
import com.yoshi.rain.R
import kotlin.math.roundToInt

object WidgetIconHelper {
    private const val TAG = "WidgetIconHelper"
    private const val MAX_BACKGROUND_PX = 1024

    /** Decodes a cached icon file and sets it on a widget [RemoteViews] image slot. */
    fun setIcon(views: RemoteViews, viewId: Int, path: String?) {
        if (path.isNullOrEmpty()) return
        try {
            android.graphics.BitmapFactory.decodeFile(path)?.let {
                views.setImageViewBitmap(viewId, it)
            }
        } catch (t: Throwable) {
            Log.w(TAG, "Failed to decode icon: $path", t)
        }
    }

    /** Applies widget text colors. */
    fun applyTextColors(
        context: Context,
        views: RemoteViews,
        textIds: IntArray,
        settings: WidgetSettings,
    ) {
        val defaults = defaults(context, settings)
        if (settings.themeMode == "system" &&
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.S
        ) {
            val light =
                WidgetColorUtils.parseColorOrNull(settings.textColorLight)
                    ?: defaults.textLight
            val dark =
                WidgetColorUtils.parseColorOrNull(settings.textColorDark)
                    ?: defaults.textDark
            textIds.forEach { views.setColorInt(it, "setTextColor", light, dark) }
            return
        }
        val custom =
            WidgetColorUtils.parseColorOrNull(
                if (settings.useDarkPalette) settings.textColorDark else settings.textColorLight,
            )
        val textColor = custom ?: defaults.text
        textIds.forEach { views.setTextColor(it, textColor) }
    }

    /** Applies custom or default widget background and text colors. */
    fun applyColors(
        context: Context,
        views: RemoteViews,
        @IdRes backgroundViewId: Int,
        @DrawableRes shapeDrawable: Int,
        settings: WidgetSettings,
        textIds: IntArray,
        size: WidgetSize,
        @IdRes containerViewId: Int = View.NO_ID,
    ) {
        if (settings.themeMode == "system" &&
            Build.VERSION.SDK_INT >= Build.VERSION_CODES.S &&
            !hasCustomTransparentBackground(settings)
        ) {
            applyDualToneColors(
                context,
                views,
                backgroundViewId,
                shapeDrawable,
                settings,
                textIds,
                containerViewId,
            )
            return
        }
        applyFixedPaletteColors(
            context,
            views,
            backgroundViewId,
            shapeDrawable,
            settings,
            textIds,
            containerViewId,
            size,
        )
    }

    /** Applies light and dark widget colors for the launcher theme. */
    private fun applyDualToneColors(
        context: Context,
        views: RemoteViews,
        @IdRes backgroundViewId: Int,
        @DrawableRes shapeDrawable: Int,
        settings: WidgetSettings,
        textIds: IntArray,
        @IdRes containerViewId: Int,
    ) {
        val (lightBg, darkBg) = resolveBackgroundColors(context, settings)
        if (WidgetColorUtils.isFullyTransparent(lightBg) &&
            WidgetColorUtils.isFullyTransparent(darkBg)
        ) {
            hideWidgetBackground(views, backgroundViewId, containerViewId)
            applyDualToneText(views, context, settings, textIds)
            return
        }
        setBackgroundVisible(views, backgroundViewId, visible = true)
        views.setImageViewResource(backgroundViewId, tintableDrawable(shapeDrawable))
        views.setColorStateList(
            backgroundViewId,
            "setImageTintList",
            ColorStateList.valueOf(lightBg),
            ColorStateList.valueOf(darkBg),
        )
        applyDualToneText(views, context, settings, textIds)
    }

    private fun applyDualToneText(
        views: RemoteViews,
        context: Context,
        settings: WidgetSettings,
        textIds: IntArray,
    ) {
        val (lightText, darkText) = resolveTextColors(context, settings)
        textIds.forEach { views.setColorInt(it, "setTextColor", lightText, darkText) }
    }

    /** Fixed app or system palette when dual-tone RemoteViews APIs are unavailable. */
    private fun applyFixedPaletteColors(
        context: Context,
        views: RemoteViews,
        @IdRes backgroundViewId: Int,
        @DrawableRes shapeDrawable: Int,
        settings: WidgetSettings,
        textIds: IntArray,
        @IdRes containerViewId: Int,
        size: WidgetSize,
    ) {
        val customBackground =
            WidgetColorUtils.parseColorOrNull(
                if (settings.useDarkPalette) {
                    settings.backgroundColorDark
                } else {
                    settings.backgroundColorLight
                },
            )
        val customText =
            WidgetColorUtils.parseColorOrNull(
                if (settings.useDarkPalette) settings.textColorDark else settings.textColorLight,
            )
        val defaults = defaults(context, settings)
        val resolvedBackground =
            WidgetColorUtils.withOpacity(
                customBackground ?: defaults.background,
                settings.backgroundOpacity,
            )

        applyShapeBackground(
            context,
            views,
            backgroundViewId,
            shapeDrawable,
            resolvedBackground,
            containerViewId,
            size,
            // Shape colors follow the launcher theme with the system app theme.
            useShapeResource =
                customBackground == null &&
                    settings.backgroundOpacity == 100 &&
                    settings.themeMode == "system",
        )

        val textColor = customText ?: defaults.text
        textIds.forEach { views.setTextColor(it, textColor) }
    }

    private fun resolveBackgroundColors(
        context: Context,
        settings: WidgetSettings,
    ): Pair<Int, Int> {
        val defaults = defaults(context, settings)
        return Pair(
            WidgetColorUtils.withOpacity(
                WidgetColorUtils.parseColorOrNull(settings.backgroundColorLight)
                    ?: defaults.backgroundLight,
                settings.backgroundOpacity,
            ),
            WidgetColorUtils.withOpacity(
                WidgetColorUtils.parseColorOrNull(settings.backgroundColorDark)
                    ?: defaults.backgroundDark,
                settings.backgroundOpacity,
            ),
        )
    }

    private fun resolveTextColors(
        context: Context,
        settings: WidgetSettings,
    ): Pair<Int, Int> {
        val defaults = defaults(context, settings)
        return Pair(
            WidgetColorUtils.parseColorOrNull(settings.textColorLight)
                ?: defaults.textLight,
            WidgetColorUtils.parseColorOrNull(settings.textColorDark)
                ?: defaults.textDark,
        )
    }

    private fun defaults(context: Context, settings: WidgetSettings): WidgetDefaultColors =
        settings.defaults ?: WidgetDefaults.resolve(context, settings.useDarkPalette)

    @DrawableRes
    private fun tintableDrawable(@DrawableRes shapeDrawable: Int): Int =
        when (shapeDrawable) {
            R.drawable.widget_m3_current_background ->
                R.drawable.widget_m3_current_background_tint
            R.drawable.widget_m3_background -> R.drawable.widget_m3_background_tint
            else -> shapeDrawable
        }

    private fun hasCustomTransparentBackground(settings: WidgetSettings): Boolean {
        val light = WidgetColorUtils.parseColorOrNull(settings.backgroundColorLight)
        val dark = WidgetColorUtils.parseColorOrNull(settings.backgroundColorDark)
        return WidgetColorUtils.isFullyTransparent(light) ||
            WidgetColorUtils.isFullyTransparent(dark)
    }

    private fun applyShapeBackground(
        context: Context,
        views: RemoteViews,
        @IdRes backgroundViewId: Int,
        @DrawableRes shapeDrawable: Int,
        @ColorInt resolvedColor: Int,
        @IdRes containerViewId: Int,
        size: WidgetSize,
        useShapeResource: Boolean,
    ) {
        if (WidgetColorUtils.isFullyTransparent(resolvedColor)) {
            hideWidgetBackground(views, backgroundViewId, containerViewId)
            return
        }
        clearContainerBackground(views, containerViewId)
        setBackgroundVisible(views, backgroundViewId, visible = true)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            views.setColorStateList(backgroundViewId, "setImageTintList", null)
        }
        if (useShapeResource) {
            views.setImageViewResource(backgroundViewId, shapeDrawable)
            return
        }
        views.setImageViewBitmap(
            backgroundViewId,
            tintedShapeBitmap(context, shapeDrawable, resolvedColor, size),
        )
    }

    private fun hideWidgetBackground(
        views: RemoteViews,
        @IdRes backgroundViewId: Int,
        @IdRes containerViewId: Int,
    ) {
        setBackgroundVisible(views, backgroundViewId, visible = false)
        clearContainerBackground(views, containerViewId)
    }

    private fun setBackgroundVisible(
        views: RemoteViews,
        @IdRes backgroundViewId: Int,
        visible: Boolean,
    ) {
        views.setViewVisibility(
            backgroundViewId,
            if (visible) View.VISIBLE else View.GONE,
        )
    }

    private fun clearContainerBackground(views: RemoteViews, @IdRes containerViewId: Int) {
        if (containerViewId == View.NO_ID) return
        views.setInt(containerViewId, "setBackgroundColor", Color.TRANSPARENT)
    }

    private fun tintedShapeBitmap(
        context: Context,
        @DrawableRes drawableRes: Int,
        @ColorInt color: Int,
        size: WidgetSize,
    ): Bitmap {
        val drawable =
            ContextCompat.getDrawable(context, drawableRes)
                ?.constantState
                ?.newDrawable()
                ?.mutate()
                ?: throw IllegalArgumentException("Missing drawable $drawableRes")
        DrawableCompat.setTintList(drawable, null)
        DrawableCompat.setTintMode(drawable, PorterDuff.Mode.SRC_IN)
        DrawableCompat.setTint(drawable, color)

        val density = context.resources.displayMetrics.density
        val width = (size.widthDp * density).roundToInt().coerceIn(1, MAX_BACKGROUND_PX)
        val height = (size.heightDp * density).roundToInt().coerceIn(1, MAX_BACKGROUND_PX)
        val bitmap = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        drawable.setBounds(0, 0, width, height)
        drawable.draw(canvas)
        return bitmap
    }
}
