package io.github.chrbayer.turn_frame_app

import android.Manifest
import android.app.Activity
import android.app.Application
import android.app.NotificationManager
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.PluginRegistry
import org.unifiedpush.android.connector.UnifiedPush

/** What the Dart part of the app may ask of [Alerts]. */
class AlertChannel(private val context: Context, messenger: BinaryMessenger) :
    MethodChannel.MethodCallHandler,
    PluginRegistry.NewIntentListener,
    PluginRegistry.RequestPermissionsResultListener,
    Application.ActivityLifecycleCallbacks {
    private val channel = MethodChannel(messenger, "turn_frame/alerts")
    private val app = context.applicationContext as Application
    private var binding: ActivityPluginBinding? = null
    private var asking: MethodChannel.Result? = null

    /** A link that arrived while the app was starting and may have been missed. */
    private var link: String? = null

    init {
        channel.setMethodCallHandler(this)
        app.registerActivityLifecycleCallbacks(this)
        Alerts.onChange = { channel.invokeMethod("changed", state()) }
    }

    fun release() {
        channel.setMethodCallHandler(null)
        app.unregisterActivityLifecycleCallbacks(this)
        Alerts.onChange = null
        Alerts.visible = false
    }

    fun attach(to: ActivityPluginBinding) {
        binding = to
        to.addOnNewIntentListener(this)
        to.addRequestPermissionsResultListener(this)
    }

    fun detach() {
        binding?.removeOnNewIntentListener(this)
        binding?.removeRequestPermissionsResultListener(this)
        binding = null
        // Nobody can answer that any more.
        asking?.success(state())
        asking = null
    }

    override fun onNewIntent(intent: Intent): Boolean {
        link = intent.dataString
        return false
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "games" -> {
                Alerts.setGames(context, call.argument("games")!!, call.argument("version")!!)
                if (Alerts.isEnabled(context)) Alerts.check(context)
                result.success(null)
            }
            "state" -> {
                if (Alerts.isEnabled(context)) {
                    Alerts.schedule(context)
                    connectPush(ask = false)
                }
                result.success(state())
            }
            "link" -> result.success(link)
            "enable" -> enable(result)
            "disable" -> {
                Alerts.setEnabled(context, false)
                UnifiedPush.unregister(context)
                Alerts.setAddress(context, null)
                result.success(state())
            }
            "seen" -> {
                Alerts.seen(context, call.argument("ticket")!!, call.argument("round")!!)
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    private val permitted
        get() = context.getSystemService(NotificationManager::class.java).areNotificationsEnabled()

    private fun state(): Map<String, Any?> = mapOf(
        "decided" to Alerts.isDecided(context),
        "enabled" to Alerts.isEnabled(context),
        "permitted" to permitted,
        "service" to UnifiedPush.getAckDistributor(context)?.let(::nameOf),
    )

    private fun nameOf(name: String) = try {
        val apps = context.packageManager
        apps.getApplicationLabel(apps.getApplicationInfo(name, 0)).toString()
    } catch (e: PackageManager.NameNotFoundException) {
        name
    }

    private fun enable(result: MethodChannel.Result) {
        val activity = binding?.activity
        if (permitted || Build.VERSION.SDK_INT < 33 || activity == null) return enabled(result, permitted)
        // Only one question at a time.
        if (asking != null) return result.success(state())
        asking = result
        activity.requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), CODE)
    }

    override fun onRequestPermissionsResult(code: Int, permissions: Array<out String>, results: IntArray): Boolean {
        if (code != CODE) return false
        val result = asking ?: return true
        asking = null
        enabled(result, results.firstOrNull() == PackageManager.PERMISSION_GRANTED)
        return true
    }

    private fun enabled(result: MethodChannel.Result, allowed: Boolean) {
        Alerts.setEnabled(context, allowed)
        if (allowed) {
            connectPush(ask = true)
            Alerts.check(context)
        }
        result.success(state())
    }

    /** Uses the push app of the player, if there is one. With several, Android may [ask] which. */
    private fun connectPush(ask: Boolean) {
        if (UnifiedPush.getSavedDistributor(context) != null) return UnifiedPush.register(context)
        val apps = UnifiedPush.getDistributors(context)
        if (apps.isEmpty() || apps.size > 1 && !ask) return
        if (apps.size == 1) {
            UnifiedPush.saveDistributor(context, apps.single())
            return UnifiedPush.register(context)
        }
        val activity = binding?.activity ?: return
        UnifiedPush.tryUseDefaultDistributor(activity) { if (it) UnifiedPush.register(context) }
    }

    // Whether the player is looking at the app.

    override fun onActivityStarted(activity: Activity) {
        if (activity == binding?.activity) Alerts.visible = true
    }

    override fun onActivityStopped(activity: Activity) {
        if (activity == binding?.activity) Alerts.visible = false
    }

    override fun onActivityCreated(activity: Activity, state: Bundle?) = Unit

    override fun onActivityResumed(activity: Activity) = Unit

    override fun onActivityPaused(activity: Activity) = Unit

    override fun onActivitySaveInstanceState(activity: Activity, state: Bundle) = Unit

    override fun onActivityDestroyed(activity: Activity) = Unit

    private companion object {
        /** Unlikely to be used by the app or another plugin. */
        const val CODE = 7302
    }
}
