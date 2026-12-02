package com.flyinglimao.lowbeam.platform

import android.content.Context
import com.flyinglimao.lowbeam.core.AlertAction
import com.flyinglimao.lowbeam.core.PeriodCalc
import com.flyinglimao.lowbeam.core.Quota
import com.flyinglimao.lowbeam.core.QuotaAlert
import com.flyinglimao.lowbeam.core.UsageOutcome
import com.flyinglimao.lowbeam.widget.WidgetStore
import java.time.Instant
import java.time.ZoneId
import java.util.concurrent.Executors

/**
 * 檢查每一組開了提醒的設定，用量達到門檻就發通知。
 * 由三個地方觸發：系統的定期排程、App 重新整理（或改了設定）、使用者滑掉常駐通知。
 */
object AlertChecker {
    private val lock = Any()
    private val executor = Executors.newSingleThreadExecutor()

    fun checkAsync(context: Context, done: (() -> Unit)? = null) {
        val app = context.applicationContext
        executor.execute {
            try {
                check(app)
            } catch (_: Throwable) {
                // 這輪失敗就等下一輪；不要讓排程的工作崩潰。
            } finally {
                done?.invoke()
            }
        }
    }

    fun check(context: Context) = synchronized(lock) {
        val app = AppLanguage.wrap(context.applicationContext)
        val unitBase = WidgetStore.unitBase(app)
        val active = WidgetStore.configs(app).filter {
            it.alertPercents.isNotEmpty() && Quota.bytes(it.quota, unitBase) != null
        }
        val state = AlertState(app)

        // 設定被刪掉、或關掉提醒：把留在通知列的那則收掉。
        (state.knownIds() - active.map { it.id }.toSet()).forEach {
            AlertNotifier.cancel(app, it)
            state.forget(it)
        }
        AlertScheduler.sync(app, active.isNotEmpty())
        if (active.isEmpty()) return@synchronized

        val canPost = AlertNotifier.canPost(app)
        val savedSims = WidgetStore.savedSims(app)
        val now = Instant.now()
        val deviceZone = ZoneId.systemDefault()
        for (config in active) {
            val quota = Quota.bytes(config.quota, unitBase) ?: continue
            // 查不到（沒權限、SIM 不在……）就維持原樣，不要因此誤判成「已經低於門檻」。
            val outcome = try {
                ConfigUsage.query(app, config, savedSims, now, deviceZone)
            } catch (_: Throwable) {
                continue
            }
            val used = (outcome as? UsageOutcome.Ok)?.let { it.rxBytes + it.txBytes } ?: continue
            val period = PeriodCalc.resolve(config.period, now, PeriodCalc.zoneFor(config.utcOffsetMinutes, deviceZone))
            val key = QuotaAlert.stateKey(config, period)
            val action = QuotaAlert.decide(
                highest = if (QuotaAlert.ended(config, period, now)) null else QuotaAlert.highestReached(used, quota, config.alertPercents),
                persistent = config.alertPersistent,
                key = key,
                memory = state.memory(config.id),
            )
            when (action) {
                AlertAction.None -> Unit
                is AlertAction.Rearm -> {
                    val memory = state.memory(config.id)
                    state.remember(config.id, key, action.threshold, memory.persistentShown)
                }
                AlertAction.Clear -> {
                    AlertNotifier.cancel(app, config.id)
                    state.forget(config.id)
                }
                is AlertAction.Show -> {
                    // 還沒有通知權限就先不記錄：之後允許了，下一輪才會補發。
                    if (!canPost) continue
                    AlertNotifier.show(app, config, used, quota, unitBase, action.sound, action.persistent)
                    state.remember(config.id, key, action.threshold, action.persistent)
                }
            }
        }
    }
}
