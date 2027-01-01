package io.github.chrbayer.turn_frame_app

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/**
 * Goes on asking after the app was updated, even if nobody opens it: the version before may have
 * had another service for it, and Android drops the jobs of services that are gone.
 */
class AlertUpdate : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != Intent.ACTION_MY_PACKAGE_REPLACED) return
        if (Alerts.isEnabled(context)) Alerts.schedule(context)
    }
}
