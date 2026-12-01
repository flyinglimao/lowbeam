package com.flyinglimao.lowbeam.platform

import android.app.job.JobParameters
import android.app.job.JobService

/** 系統定期叫起來的額度檢查。 */
class AlertJobService : JobService() {

    override fun onStartJob(params: JobParameters): Boolean {
        AlertChecker.checkAsync(applicationContext) { jobFinished(params, false) }
        return true
    }

    // 被系統中止時不用重排：週期性的工作下個週期還是會再跑。
    override fun onStopJob(params: JobParameters): Boolean = false
}
