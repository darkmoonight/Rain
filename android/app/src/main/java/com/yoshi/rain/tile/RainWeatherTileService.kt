package com.yoshi.rain.tile

import android.app.PendingIntent
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.drawable.Icon
import android.os.Build
import android.service.quicksettings.Tile
import android.service.quicksettings.TileService
import com.yoshi.rain.MainActivity
import com.yoshi.rain.R
import com.yoshi.rain.widget.WidgetDataBridge
import es.antonborri.home_widget.HomeWidgetPlugin

/** Quick Settings tile showing current temperature and condition from HomeWidget prefs. */
class RainWeatherTileService : TileService() {

    override fun onStartListening() {
        super.onStartListening()
        updateTile()
    }

    override fun onClick() {
        super.onClick()
        val launch = Intent(this, MainActivity::class.java).apply {
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            val flags = PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            startActivityAndCollapse(
                PendingIntent.getActivity(this, 0, launch, flags),
            )
        } else {
            @Suppress("DEPRECATION")
            startActivityAndCollapse(launch)
        }
    }

    private fun updateTile() {
        val qsTile = qsTile ?: return
        val bundle = WidgetDataBridge.load(this, HomeWidgetPlugin.getData(this))
        val current = bundle.current

        if (current == null) {
            qsTile.icon = Icon.createWithResource(this, R.drawable.ic_notification)
            qsTile.label = getString(R.string.qs_tile_label)
            qsTile.state = Tile.STATE_INACTIVE
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                qsTile.subtitle = null
            }
        } else {
            val temperature = current.temperature.ifBlank { "--°" }
            qsTile.icon = QsTemperatureIcon.create(this, temperature)
            qsTile.label = getString(R.string.qs_tile_label)
            qsTile.state = Tile.STATE_ACTIVE
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                qsTile.subtitle = current.condition.ifBlank { null }
            }
        }

        qsTile.updateTile()
    }

    companion object {
        /** Nudges the system to call [onStartListening] after widget prefs change. */
        fun requestRefresh(context: Context) {
            try {
                requestListeningState(
                    context.applicationContext,
                    ComponentName(context.applicationContext, RainWeatherTileService::class.java),
                )
            } catch (_: Exception) {
                // Tile may not be added yet; ignore.
            }
        }
    }
}
