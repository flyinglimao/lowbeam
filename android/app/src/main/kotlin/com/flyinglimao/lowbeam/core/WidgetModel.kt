package com.flyinglimao.lowbeam.core

import java.time.Instant
import java.time.ZoneId

/** widget 上的標籤種類（對應設計稿：SIM 藍、漫遊橘、熱點分享青綠、其他灰）。 */
enum class ChipKind { SIM, ROAMING, TETHER, NEUTRAL }

data class WidgetChip(val kind: ChipKind, val label: String)

/** 一次流量查詢的結果（由平台端的 UsageService 產生）。 */
sealed interface UsageOutcome {
    data class Ok(val rxBytes: Long, val txBytes: Long, val warning: String? = null) : UsageOutcome
    data class Fail(val code: String, val detail: String? = null) : UsageOutcome
}

/** widget 要畫的內容。比主畫面的卡片簡化：不分開寫上傳、下載。 */
data class WidgetState(
    val name: String,
    val periodText: String,
    /** 合計用量；查不到時為 null。 */
    val total: String?,
    val chips: List<WidgetChip>,
    /** 查不到的原因，或需要提醒的事（一行）。 */
    val message: String?,
    /** message 是失敗原因（true）還是附註提醒（false）。 */
    val isFailure: Boolean,
)

object WidgetModel {
    const val KEY_DELETED_SIM = "saved_sim_deleted"

    fun savedSimOf(config: WatchConfigModel, savedSims: List<SavedSimConfig>): SavedSimConfig? =
        config.sim.savedId?.let { id -> savedSims.firstOrNull { it.id == id } }

    /**
     * 這組設定的 SIM 要求。「已儲存的 SIM」被刪掉時回傳 null：
     * 呼叫端要顯示「已被刪除」，**不可以**退回全部 SIM。
     */
    fun simRequest(config: WatchConfigModel, savedSims: List<SavedSimConfig>): SimRequest? {
        val sim = config.sim
        if (!sim.specific) return SimRequest.All
        if (sim.savedId != null) {
            val saved = savedSimOf(config, savedSims) ?: return null
            return SimRequest.Specific("saved:${saved.id}", saved.imsi)
        }
        return SimRequest.Specific(sim.key.orEmpty(), sim.imsi)
    }

    fun simLabel(config: WatchConfigModel, savedSims: List<SavedSimConfig>): String {
        val sim = config.sim
        if (!sim.specific) return "全部 SIM"
        return savedSimOf(config, savedSims)?.name ?: sim.label ?: "SIM"
    }

    fun chips(config: WatchConfigModel, savedSims: List<SavedSimConfig>): List<WidgetChip> {
        val out = mutableListOf(WidgetChip(ChipKind.SIM, simLabel(config, savedSims)))
        when (config.roaming) {
            "only" -> out += WidgetChip(ChipKind.ROAMING, "僅漫遊")
            "none" -> out += WidgetChip(ChipKind.ROAMING, "僅非漫遊")
        }
        val s = config.source
        when (s.mode) {
            "excludeTethering" -> out += WidgetChip(ChipKind.TETHER, "排除熱點分享")
            "onlyTethering" -> out += WidgetChip(ChipKind.TETHER, "僅熱點分享")
            "apps" -> {
                val parts = buildList {
                    if (s.packages.isNotEmpty()) add(WidgetChip(ChipKind.NEUTRAL, "${s.packages.size} 個應用"))
                    if (s.tethering) add(WidgetChip(ChipKind.TETHER, "熱點分享"))
                    if (s.removed) add(WidgetChip(ChipKind.NEUTRAL, "已移除的應用"))
                }
                out += parts.ifEmpty { listOf(WidgetChip(ChipKind.NEUTRAL, "未選擇應用")) }
            }
        }
        return out
    }

    /** 查不到時顯示的一行說明（簡短版）。 */
    fun failureMessage(fail: UsageOutcome.Fail): String = when (fail.code) {
        "usage_access" -> "尚未允許存取使用情況"
        "phone_permission" -> "尚未允許電話權限"
        "shizuku_required" -> "需要 Shizuku"
        "sim_missing" -> if (fail.detail == KEY_DELETED_SIM) "這張 SIM 已被刪除" else "找不到這張 SIM"
        "sim_id_unavailable" -> "讀不到這張 SIM 的資料"
        else -> "查詢失敗"
    }

    fun build(
        config: WatchConfigModel,
        savedSims: List<SavedSimConfig>,
        unitBase: Int,
        now: Instant,
        deviceZone: ZoneId,
        outcome: UsageOutcome,
    ): WidgetState {
        val zone = PeriodCalc.zoneFor(config.utcOffsetMinutes, deviceZone)
        val period = PeriodCalc.resolve(config.period, now, zone)
        val periodText = Formatting.describePeriod(config.period, period, now, zone, config.utcOffsetMinutes)
        val name = config.name.ifEmpty { "未命名" }
        val chips = chips(config, savedSims)
        return when (outcome) {
            is UsageOutcome.Fail -> WidgetState(name, periodText, null, chips, failureMessage(outcome), true)
            is UsageOutcome.Ok -> {
                val note = when {
                    outcome.warning == "carrier_mismatch" -> "可能已經換卡"
                    PeriodCalc.isPossiblyIncomplete(period.start, now) -> "資料可能不完整"
                    else -> null
                }
                WidgetState(
                    name, periodText,
                    Formatting.formatBytes(outcome.rxBytes + outcome.txBytes, unitBase),
                    chips, note, false,
                )
            }
        }
    }
}
