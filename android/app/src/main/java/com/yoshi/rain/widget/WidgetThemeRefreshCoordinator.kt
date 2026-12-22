package com.yoshi.rain.widget

import android.content.Context
import android.os.Handler
import android.os.Looper

/** Refresh uses the system configuration so palette resolution stays correct while MainActivity handles uiMode. */
object WidgetThemeRefreshCoordinator {
    private const val FOLLOW_UP_MS = 400L

    private val handler = Handler(Looper.getMainLooper())
    private var pending: Runnable? = null

    fun scheduleRefresh(context: Context) {
        refreshNow(context.applicationContext)
        scheduleFollowUp(context.applicationContext)
    }

    private fun refreshNow(appContext: Context) {
        RainHomeWidgetProvider.refreshAll(appContext, WidgetPalette.systemConfiguration())
    }

    private fun scheduleFollowUp(appContext: Context) {
        pending?.let { handler.removeCallbacks(it) }
        val runnable =
            Runnable {
                pending = null
                refreshNow(appContext)
            }
        pending = runnable
        handler.postDelayed(runnable, FOLLOW_UP_MS)
    }
}
