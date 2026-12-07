package com.flyinglimao.lowbeam.platform

import android.app.job.JobParameters
import android.app.job.JobService
import com.flyinglimao.lowbeam.widget.UsageWidgetProvider

/** 系統定期叫起來的工作：檢查額度提醒，並更新桌面 widget。 */
class AlertJobService : JobService() {

    override fun onStartJob(params: JobParameters): Boolean {
        val app = applicationContext
        // 順便更新桌面 widget；兩件事都做完才通知系統這輪結束。
        AlertChecker.checkAsync(app) { UsageWidgetProvider.requestUpdateAll(app) { jobFinished(params, false) } }
        return true
    }

    // 被系統中止時不用重排：週期性的工作下個週期還是會再跑。
    override fun onStopJob(params: JobParameters): Boolean = false
}
