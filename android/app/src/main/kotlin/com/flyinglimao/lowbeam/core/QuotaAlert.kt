package com.flyinglimao.lowbeam.core

/** 這組設定上一次提醒的紀錄（存在原生端，App 沒開時也要能判斷）。 */
data class AlertMemory(
    /** 上次已提醒的條件（見 [QuotaAlert.stateKey]）；null = 還沒提醒過。 */
    val key: String?,
    /** 上次顯示的是不是「消不掉」的版本。 */
    val persistentShown: Boolean,
)

/** 這一輪檢查後要對通知做什麼。 */
sealed interface AlertAction {
    /** 什麼都不用做。 */
    object None : AlertAction

    /** 用量已經低於門檻（例如新的一期開始了）：移除通知，下次到了再提醒。 */
    object Clear : AlertAction

    /**
     * 顯示通知。[sound] 為 true 代表這是這一期第一次到門檻，要出聲、跳出來；
     * false 只是更新內容或補回被滑掉的常駐通知，不要再吵人。
     */
    data class Show(val sound: Boolean, val persistent: Boolean) : AlertAction
}

/** 流量額度提醒的判斷。純邏輯，不碰 Android，方便單元測試。 */
object QuotaAlert {

    /** 已用到額度的幾 %（無條件捨去）。 */
    fun usedPercent(used: Long, quota: Long): Long = if (quota <= 0) 0 else used * 100 / quota

    /** 已用量是否達到額度的 [percent] %。用乘法比較，避免小數誤差。 */
    fun reached(used: Long, quota: Long, percent: Int): Boolean = quota > 0 && used * 100 >= quota * percent

    /**
     * 「這一次提醒」的識別：同一期、同樣的門檻與額度只提醒一次。
     * 換期（帳單週期、每 N 天、固定區間的起點改變）、改了門檻或額度，都視為新的提醒。
     * 「最近 N 天」沒有固定的起點，只靠「掉回門檻以下就重新武裝」。
     */
    fun stateKey(config: WatchConfigModel, period: ResolvedPeriod, percent: Int): String {
        val start = if (config.period is PeriodSpec.Recent) "recent" else period.start.toEpochMilli().toString()
        return "$start|$percent|${config.quota}"
    }

    fun decide(reached: Boolean, persistent: Boolean, key: String, memory: AlertMemory): AlertAction {
        if (!reached) {
            return if (memory.key != null || memory.persistentShown) AlertAction.Clear else AlertAction.None
        }
        if (memory.key != key) return AlertAction.Show(sound = true, persistent = persistent)
        // 已經提醒過：常駐的要持續顯示（被滑掉就補回來）；剛從常駐改成一般的，要換成可以滑掉的版本。
        if (persistent || memory.persistentShown) return AlertAction.Show(sound = false, persistent = persistent)
        return AlertAction.None
    }
}
