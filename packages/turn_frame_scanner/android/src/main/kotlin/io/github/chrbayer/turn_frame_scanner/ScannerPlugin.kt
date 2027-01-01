package io.github.chrbayer.turn_frame_scanner

import android.Manifest
import android.app.Activity
import android.content.Intent
import android.content.pm.PackageManager
import com.journeyapps.barcodescanner.ScanIntentResult
import com.journeyapps.barcodescanner.ScanOptions
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.PluginRegistry

/** Reads QR codes with the camera. */
class ScannerPlugin :
    FlutterPlugin,
    ActivityAware,
    MethodChannel.MethodCallHandler,
    PluginRegistry.ActivityResultListener,
    PluginRegistry.RequestPermissionsResultListener {
    private var channel: MethodChannel? = null
    private var binding: ActivityPluginBinding? = null
    private var waiting: MethodChannel.Result? = null
    private var prompt = ""

    override fun onAttachedToEngine(engine: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(engine.binaryMessenger, "turn_frame/scanner").also { it.setMethodCallHandler(this) }
    }

    override fun onDetachedFromEngine(engine: FlutterPlugin.FlutterPluginBinding) {
        channel?.setMethodCallHandler(null)
        channel = null
    }

    override fun onAttachedToActivity(activity: ActivityPluginBinding) {
        binding = activity.also {
            it.addActivityResultListener(this)
            it.addRequestPermissionsResultListener(this)
        }
    }

    override fun onDetachedFromActivity() {
        binding?.removeActivityResultListener(this)
        binding?.removeRequestPermissionsResultListener(this)
        binding = null
    }

    override fun onReattachedToActivityForConfigChanges(activity: ActivityPluginBinding) = onAttachedToActivity(activity)

    override fun onDetachedFromActivityForConfigChanges() = onDetachedFromActivity()

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method == "scan") scan(call.arguments as String, result) else result.notImplemented()
    }

    /** Answers with the text of a QR code, or null if the player goes back. */
    private fun scan(prompt: String, result: MethodChannel.Result) {
        val activity = binding?.activity ?: return result.error("camera", "No activity", null)
        // Only one at a time.
        if (waiting != null) return result.success(null)
        waiting = result
        this.prompt = prompt
        // The library would ask as well, but stays open if the answer is no.
        if (activity.checkSelfPermission(Manifest.permission.CAMERA) == PackageManager.PERMISSION_GRANTED) {
            open(activity)
        } else {
            activity.requestPermissions(arrayOf(Manifest.permission.CAMERA), CODE)
        }
    }

    private fun open(activity: Activity) {
        val options = ScanOptions()
            .setCaptureActivity(ScannerActivity::class.java)
            .setDesiredBarcodeFormats(ScanOptions.QR_CODE)
            .setPrompt(prompt)
            .setBeepEnabled(false)
            .setOrientationLocked(false)
        @Suppress("DEPRECATION")
        activity.startActivityForResult(options.createScanIntent(activity), CODE)
    }

    override fun onRequestPermissionsResult(code: Int, permissions: Array<out String>, results: IntArray): Boolean {
        if (code != CODE) return false
        val activity = binding?.activity
        if (activity != null && results.firstOrNull() == PackageManager.PERMISSION_GRANTED) {
            open(activity)
        } else {
            waiting?.error("camera", "No permission", null)
            waiting = null
        }
        return true
    }

    override fun onActivityResult(code: Int, resultCode: Int, answer: Intent?): Boolean {
        if (code != CODE) return false
        waiting?.success(ScanIntentResult.parseActivityResult(resultCode, answer).contents)
        waiting = null
        return true
    }

    private companion object {
        /** Unlikely to be used by the app or another plugin. */
        const val CODE = 7303
    }
}
