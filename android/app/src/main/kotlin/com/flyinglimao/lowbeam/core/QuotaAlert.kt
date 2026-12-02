package com.flyinglimao.lowbeam.core

import java.time.Instant

/** 這組設定上一次提醒的紀錄（存在原生端，App 沒開時也要能判斷）。 */
data class AlertMemory(
    /** 上次已提醒的期間與額度（見 [QuotaAlert.stateKey]）；null = 還沒提醒過。 */
    val key: String?,
    /** 這一期已經通知到的最高門檻（%）；null = 還沒通知過。 */
    val threshold: Int?,
    /** 上次顯示的是不是「消不掉」的版本。 */
    val persistentShown: Boolean,
)

/** 這一輪檢查後要對通知做什麼。 */
sealed interface AlertAction {
    /** 什麼都不用做。 */
    object None : AlertAction

    /** 用量已經低於所有門檻（例如新的一期開始了）：移除通知，下次到了再提醒。 */
    object Clear : AlertAction

    /** 只更新紀錄：用量掉回較低的門檻（常見於「最近 N 天」），通知不動，之後再升上去才會再提醒。 */
    data class Rearm(val threshold: Int) : AlertAction

    /**
     * 顯示通知，[threshold] 是目前達到的最高門檻。[sound] 為 true 代表跨過了新的門檻，
     * 要出聲、跳出來；false 只是更新內容或補回被滑掉的常駐通知，不要再吵人。
     */
    data class Show(val sound: Boolean, val persistent: Boolean, val threshold: Int) : AlertAction
}

/** 流量額度提醒的判斷。純邏輯，不碰 Android，方便單元測試。 */
object QuotaAlert {

    /** 已用到額度的幾 %（無條件捨去）。 */
    fun usedPercent(used: Long, quota: Long): Long = if (quota <= 0) 0 else used * 100 / quota

    /** 已用量是否達到額度的 [percent] %。用乘法比較，避免小數誤差。 */
    fun reached(used: Long, quota: Long, percent: Int): Boolean = quota > 0 && used * 100 >= quota * percent

    /** 已達到的門檻中最高的一個；一個都沒到時是 null。 */
    fun highestReached(used: Long, quota: Long, percents: List<Int>): Int? =
        percents.filter { reached(used, quota, it) }.maxOrNull()

    /**
     * 固定區間已經結束：用量不會再變，提醒（尤其是常駐通知）不該一直留著。
     * 「最近 N 天」的結束時間就是現在，不算結束。
     */
    fun ended(config: WatchConfigModel, period: ResolvedPeriod, now: Instant): Boolean =
        config.period is PeriodSpec.Fixed && !period.end.isAfter(now)

    /**
     * 「這一期」的識別：換期（帳單週期、每 N 天、固定區間的起點改變）或改了額度，都視為全新的一輪。
     * 「最近 N 天」沒有固定的起點，只靠「掉回門檻以下就重新武裝」。
     * 門檻本身不放進來：改門檻時，已經通知過的那一階不會再通知一次。
     */
    fun stateKey(config: WatchConfigModel, period: ResolvedPeriod): String {
        val start = if (config.period is PeriodSpec.Recent) "recent" else period.start.toEpochMilli().toString()
        return "$start|${config.quota}"
    }

    fun decide(highest: Int?, persistent: Boolean, key: String, memory: AlertMemory): AlertAction {
        if (highest == null) {
            return if (memory.key != null || memory.persistentShown) AlertAction.Clear else AlertAction.None
        }
        val last = memory.threshold
        // 這一期第一次到門檻，或跨過了更高的一階：要通知（出聲）。
        if (memory.key != key || last == null || highest > last) {
            return AlertAction.Show(sound = true, persistent = persistent, threshold = highest)
        }
        // 已經通知過：常駐的要持續顯示（被滑掉就補回來）；剛從常駐改成一般的，要換成可以滑掉的版本。
        if (persistent || memory.persistentShown) {
            return AlertAction.Show(sound = false, persistent = persistent, threshold = highest)
        }
        return if (highest < last) AlertAction.Rearm(highest) else AlertAction.None
    }
}
