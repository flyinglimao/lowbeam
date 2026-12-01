package com.flyinglimao.lowbeam.platform

import android.content.Context
import com.flyinglimao.lowbeam.core.PeriodCalc
import com.flyinglimao.lowbeam.core.RoamingFilter
import com.flyinglimao.lowbeam.core.SavedSimConfig
import com.flyinglimao.lowbeam.core.UsageOutcome
import com.flyinglimao.lowbeam.core.WatchConfigModel
import com.flyinglimao.lowbeam.core.WidgetModel
import java.time.Instant
import java.time.ZoneId

/**
 * 在 App 沒開的時候（桌面 widget、額度通知）用一組觀察設定查流量。
 * App 開著時 Dart 端自己組好查詢送給 [UsageService]，這裡是同一套規則的 Kotlin 版。
 */
object ConfigUsage {

    @Volatile
    private var service: UsageService? = null

    private fun usageService(context: Context): UsageService = service ?: synchronized(this) {
        service ?: run {
            val app = context.applicationContext
            val shizuku = ShizukuBridge(app)
            UsageService(app, Permissions(app), shizuku, SimProvider(app, shizuku), InstalledApps(app))
        }.also { service = it }
    }

    fun query(
        ctx: Context,
        config: WatchConfigModel,
        savedSims: List<SavedSimConfig>,
        now: Instant,
        deviceZone: ZoneId,
    ): UsageOutcome {
        // 參照的已儲存 SIM 被刪掉：不可以退回全部 SIM。
        val sim = WidgetModel.simRequest(config, savedSims)
            ?: return UsageOutcome.Fail("sim_missing", WidgetModel.KEY_DELETED_SIM)
        val zone = PeriodCalc.zoneFor(config.utcOffsetMinutes, deviceZone)
        val period = PeriodCalc.resolve(config.period, now, zone)
        if (period.isEmptyAt(now)) return UsageOutcome.Ok(0, 0)

        val request = UsageRequest(
            startMillis = period.start.toEpochMilli(),
            endMillis = period.effectiveEnd(now).toEpochMilli(),
            roaming = RoamingFilter.parse(config.roaming),
            source = SourceSpec(
                mode = config.source.mode,
                packages = config.source.packages,
                includeTethering = config.source.tethering,
                includeRemoved = config.source.removed,
            ),
            sim = sim,
            wifi = config.network == "wifi",
        )
        val result = usageService(ctx).query(request)
        return if (result["status"] == "ok") {
            UsageOutcome.Ok(
                (result["rx"] as? Number)?.toLong() ?: 0L,
                (result["tx"] as? Number)?.toLong() ?: 0L,
                result["warning"] as? String,
            )
        } else {
            UsageOutcome.Fail(result["code"] as? String ?: "query_failed", result["detail"] as? String)
        }
    }
}
