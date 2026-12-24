package com.flyinglimao.lowbeam.core

import com.flyinglimao.lowbeam.R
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

/** 設了額度時，大字顯示已用量或剩餘量（兩者是同一件事的兩面，只放一個大字）。沒設額度一律顯示用量。 */
enum class WidgetDisplay { USED, REMAINING }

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
    /** 有設定額度時的「剩多少／超出多少」。 */
    val quotaText: String? = null,
    val overQuota: Boolean = false,
    /** 大字要用警示色（顯示剩餘量而已經超出額度）。 */
    val warnTotal: Boolean = false,
    /** 額度還剩下的比例（0 到 1，超出額度時是 0）；沒設額度或查不到時為 null。 */
    val progress: Float? = null,
    /** 這份資料是什麼時候查的，畫在「最後更新」。 */
    val updatedAt: Instant? = null,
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

    fun simLabel(config: WatchConfigModel, savedSims: List<SavedSimConfig>, strings: WidgetStrings): String {
        val sim = config.sim
        if (!sim.specific) return strings.get(R.string.widget_sim_all)
        return savedSimOf(config, savedSims)?.name ?: sim.label ?: "SIM"
    }

    fun chips(config: WatchConfigModel, savedSims: List<SavedSimConfig>, strings: WidgetStrings): List<WidgetChip> {
        val first = if (config.network == "wifi") "Wi-Fi" else simLabel(config, savedSims, strings)
        val out = mutableListOf(WidgetChip(ChipKind.SIM, first))
        when (config.roaming) {
            "only" -> out += WidgetChip(ChipKind.ROAMING, strings.get(R.string.widget_roaming_only))
            "none" -> out += WidgetChip(ChipKind.ROAMING, strings.get(R.string.widget_roaming_none))
        }
        val s = config.source
        when (s.mode) {
            "excludeTethering" -> out += WidgetChip(ChipKind.TETHER, strings.get(R.string.widget_exclude_tethering))
            "onlyTethering" -> out += WidgetChip(ChipKind.TETHER, strings.get(R.string.widget_only_tethering))
            "apps" -> {
                val parts = buildList {
                    if (s.packages.isNotEmpty()) {
                        val count = s.packages.size
                        val id = if (count == 1) R.string.widget_app_count_one else R.string.widget_app_count_other
                        add(WidgetChip(ChipKind.NEUTRAL, strings.get(id, count)))
                    }
                    if (s.tethering) add(WidgetChip(ChipKind.TETHER, strings.get(R.string.widget_tethering)))
                    if (s.removed) add(WidgetChip(ChipKind.NEUTRAL, strings.get(R.string.widget_removed_apps)))
                }
                out += parts.ifEmpty { listOf(WidgetChip(ChipKind.NEUTRAL, strings.get(R.string.widget_no_apps))) }
            }
        }
        return out
    }

    /** 查不到時顯示的一行說明（簡短版）。 */
    fun failureMessage(fail: UsageOutcome.Fail, strings: WidgetStrings): String = strings.get(
        when (fail.code) {
            "usage_access" -> R.string.widget_fail_usage_access
            "phone_permission" -> R.string.widget_fail_phone
            "shizuku_required" -> R.string.widget_fail_shizuku
            "sim_missing" -> if (fail.detail == KEY_DELETED_SIM) R.string.widget_fail_sim_deleted else R.string.widget_fail_sim_missing
            "sim_id_unavailable" -> R.string.widget_fail_sim_id
            else -> R.string.widget_fail_query
        },
    )

    fun build(
        config: WatchConfigModel,
        savedSims: List<SavedSimConfig>,
        unitBase: Int,
        now: Instant,
        deviceZone: ZoneId,
        outcome: UsageOutcome,
        strings: WidgetStrings,
        display: WidgetDisplay = WidgetDisplay.USED,
        quotaLine: QuotaLine = QuotaLine.AUTO,
    ): WidgetState {
        val zone = PeriodCalc.zoneFor(config.utcOffsetMinutes, deviceZone)
        val period = PeriodCalc.resolve(config.period, now, zone)
        val periodText = Formatting.describePeriod(config.period, period, now, zone, config.utcOffsetMinutes, strings)
        val name = config.name.ifEmpty { strings.get(R.string.widget_unnamed) }
        val chips = chips(config, savedSims, strings)
        return when (outcome) {
            is UsageOutcome.Fail -> WidgetState(name, periodText, null, chips, failureMessage(outcome, strings), true, updatedAt = now)
            is UsageOutcome.Ok -> {
                val note = when {
                    outcome.warning == "carrier_mismatch" -> strings.get(R.string.widget_note_carrier_mismatch)
                    PeriodCalc.isPossiblyIncomplete(period.start, now) -> strings.get(R.string.widget_note_incomplete)
                    else -> null
                }
                val used = outcome.rxBytes + outcome.txBytes
                val quota = Quota.bytes(config.quota, unitBase)
                val over = quota != null && used > quota
                val remaining = quota != null && display == WidgetDisplay.REMAINING
                fun fmt(bytes: Long) = Formatting.formatBytes(bytes, unitBase)
                val total = when {
                    !remaining -> fmt(used)
                    over -> "\u2212" + fmt(used - quota!!)
                    else -> fmt(quota!! - used)
                }
                // 額度那行：預設是大字的另一半（已用就補額度，剩餘就補已用／額度），也可以自己選。
                val line = if (quotaLine != QuotaLine.AUTO) quotaLine else if (remaining) QuotaLine.USED_OF else QuotaLine.ALLOWANCE
                val quotaText = quota?.let {
                    when {
                        remaining && over -> strings.get(R.string.widget_quota_exceeded, fmt(it))
                        over -> strings.get(R.string.widget_quota_over, fmt(used - it), fmt(it))
                        line == QuotaLine.LEFT -> strings.get(R.string.widget_quota_left, fmt(it - used))
                        line == QuotaLine.USED_OF -> strings.get(R.string.widget_quota_used, fmt(used), fmt(it))
                        else -> strings.get(R.string.widget_quota_of, fmt(it))
                    }
                }
                // 進度環與進度條表示「還剩多少」：一開始是滿的，越用越短；超出額度時是 0。
                val progress = quota?.let { ((it - used).toFloat() / it).coerceAtLeast(0f) }
                WidgetState(name, periodText, total, chips, note, false, quotaText, over, remaining && over, progress, now)
            }
        }
    }
}
