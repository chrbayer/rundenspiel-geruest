package io.github.chrbayer.turn_frame_scanner

import android.os.Bundle
import android.view.View
import com.journeyapps.barcodescanner.CaptureActivity

/** Keeps the prompt clear of the navigation bar. */
class ScannerActivity : CaptureActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val gap = (24 * resources.displayMetrics.density).toInt()
        findViewById<View>(com.google.zxing.client.android.R.id.zxing_status_view)
            .setOnApplyWindowInsetsListener { view, insets ->
                @Suppress("DEPRECATION")
                view.setPadding(gap, 0, gap, gap + insets.systemWindowInsetBottom)
                insets
            }
    }
}
