package io.github.chrbayer.turn_frame_app

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.graphics.Color
import android.os.Build
import android.view.Window
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.PluginRegistry
import java.io.IOException

/** Saves a file where the player likes, passes on texts to other apps, has [Music] played and passes on wishes to [Alerts]. */
class TurnFramePlugin :
    FlutterPlugin,
    ActivityAware,
    MethodChannel.MethodCallHandler,
    PluginRegistry.ActivityResultListener {
    private var channel: MethodChannel? = null
    private var audio: MethodChannel? = null
    private var music: Music? = null
    private var alerts: AlertChannel? = null
    private var binding: ActivityPluginBinding? = null
    private var waiting: MethodChannel.Result? = null
    private var data = ByteArray(0)

    override fun onAttachedToEngine(engine: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(engine.binaryMessenger, "turn_frame/files").also { it.setMethodCallHandler(this) }
        val player = Music(engine.applicationContext).also { music = it }
        audio = MethodChannel(engine.binaryMessenger, "turn_frame/audio").also { it.setMethodCallHandler(player) }
        alerts = AlertChannel(engine.applicationContext, engine.binaryMessenger)
    }

    override fun onDetachedFromEngine(engine: FlutterPlugin.FlutterPluginBinding) {
        channel?.setMethodCallHandler(null)
        channel = null
        audio?.setMethodCallHandler(null)
        audio = null
        music?.release()
        music = null
        alerts?.release()
        alerts = null
    }

    override fun onAttachedToActivity(activity: ActivityPluginBinding) {
        followGame(activity.activity.window)
        binding = activity.also { it.addActivityResultListener(this) }
        alerts?.attach(activity)
    }

    override fun onDetachedFromActivity() {
        binding?.removeActivityResultListener(this)
        alerts?.detach()
        binding = null
    }

    override fun onReattachedToActivityForConfigChanges(activity: ActivityPluginBinding) = onAttachedToActivity(activity)

    override fun onDetachedFromActivityForConfigChanges() = onDetachedFromActivity()

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "save" -> save(call.argument("name")!!, call.argument("data")!!, result)
            "share" -> share(call.arguments as String, result)
            else -> result.notImplemented()
        }
    }

    /**
     * Since Android 15 the navigation bar is as bright as the window was at the start, which goes by
     * the device. Once a color was set, whatever it is, the bar follows the wishes of the game.
     */
    private fun followGame(window: Window) {
        @Suppress("DEPRECATION")
        if (Build.VERSION.SDK_INT >= 35) window.navigationBarColor = Color.TRANSPARENT
    }

    /** Lets the player choose the app that gets [text]. */
    private fun share(text: String, result: MethodChannel.Result) {
        val activity = binding?.activity ?: return result.error("files", "No activity", null)
        val intent = Intent(Intent.ACTION_SEND).setType("text/plain").putExtra(Intent.EXTRA_TEXT, text)
        activity.startActivity(Intent.createChooser(intent, null))
        result.success(null)
    }

    /** Answers whether the file was saved; false if the player goes back. */
    private fun save(name: String, data: ByteArray, result: MethodChannel.Result) {
        val activity = binding?.activity ?: return result.error("files", "No activity", null)
        // Only one at a time.
        if (waiting != null) return result.success(false)
        val intent = Intent(Intent.ACTION_CREATE_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType("application/json")
            .putExtra(Intent.EXTRA_TITLE, name)
        try {
            @Suppress("DEPRECATION")
            activity.startActivityForResult(intent, CODE)
            waiting = result
            this.data = data
        } catch (e: ActivityNotFoundException) {
            result.error("files", e.message, null)
        }
    }

    override fun onActivityResult(code: Int, resultCode: Int, answer: Intent?): Boolean {
        if (code != CODE) return false
        val result = waiting ?: return true
        val uri = answer?.data
        val bytes = data
        waiting = null
        data = ByteArray(0)
        val activity = binding?.activity
        if (resultCode != Activity.RESULT_OK || uri == null || activity == null) {
            result.success(false)
            return true
        }
        try {
            val stream = activity.contentResolver.openOutputStream(uri, "wt") ?: throw IOException("No stream")
            stream.use { it.write(bytes) }
            result.success(true)
        } catch (e: Exception) {
            // Cloud storage and full devices fail in many ways.
            result.error("files", e.message, null)
        }
        return true
    }

    private companion object {
        /** Unlikely to be used by the app or another plugin. */
        const val CODE = 7301
    }
}
