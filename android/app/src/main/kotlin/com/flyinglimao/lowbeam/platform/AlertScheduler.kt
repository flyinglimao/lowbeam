package com.flyinglimao.lowbeam.platform

import android.app.job.JobInfo
import android.app.job.JobScheduler
import android.content.ComponentName
import android.content.Context

/**
 * 定期檢查用量的排程。用系統的 JobScheduler：不需要前景服務、不需要精準鬧鐘，
 * 重開機後仍會繼續（persisted）。系統允許的最短間隔是 15 分鐘，且會依省電狀態延後。
 */
object AlertScheduler {
    private const val JOB_ID = 4201
    private const val INTERVAL_MS = 15L * 60 * 1000

    /** 有任何一組設定開了提醒就排程，否則取消。 */
    fun sync(ctx: Context, enabled: Boolean) {
        val scheduler = ctx.getSystemService(JobScheduler::class.java) ?: return
        val pending = scheduler.getPendingJob(JOB_ID)
        if (!enabled) {
            if (pending != null) scheduler.cancel(JOB_ID)
            return
        }
        if (pending != null && pending.isPeriodic && pending.intervalMillis == INTERVAL_MS) return
        val job = JobInfo.Builder(JOB_ID, ComponentName(ctx, AlertJobService::class.java))
            .setPeriodic(INTERVAL_MS)
            .setPersisted(true)
            .build()
        scheduler.schedule(job)
    }
}
