package io.github.chrbayer.turn_frame_app

import android.app.job.JobParameters
import android.app.job.JobService

/** Asks the servers from time to time, as a push service may be missing or fail. */
class AlertJob : JobService() {
    override fun onStartJob(params: JobParameters): Boolean {
        Alerts.check(this) { jobFinished(params, false) }
        return true
    }

    // The next regular check comes anyway.
    override fun onStopJob(params: JobParameters) = false
}
