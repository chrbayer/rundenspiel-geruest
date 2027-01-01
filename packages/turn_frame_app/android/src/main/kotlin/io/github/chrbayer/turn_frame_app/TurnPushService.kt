package io.github.chrbayer.turn_frame_app

import org.unifiedpush.android.connector.FailedReason
import org.unifiedpush.android.connector.PushService
import org.unifiedpush.android.connector.data.PushEndpoint
import org.unifiedpush.android.connector.data.PushMessage

/**
 * Is woken by the push app the player has installed. Messages say nothing by themselves, they
 * only cause a check.
 */
class TurnPushService : PushService() {
    override fun onNewEndpoint(endpoint: PushEndpoint, instance: String) = Alerts.setAddress(this, endpoint.url)

    override fun onMessage(message: PushMessage, instance: String) = Alerts.check(this, retry = true)

    override fun onRegistrationFailed(reason: FailedReason, instance: String) = Alerts.setAddress(this, null)

    override fun onUnregistered(instance: String) = Alerts.setAddress(this, null)
}
