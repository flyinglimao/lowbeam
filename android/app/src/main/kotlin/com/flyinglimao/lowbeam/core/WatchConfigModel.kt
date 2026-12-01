package com.flyinglimao.lowbeam.core

import org.json.JSONArray
import org.json.JSONObject

/*
 * 桌面 widget 在 App 沒開的時候也要自己更新，所以得在 Kotlin 端讀取 Dart 存的設定。
 * 資料格式見 lib/models/watch_config.dart；這裡只讀、不寫，壞掉的資料一律退回預設值。
 */

sealed interface PeriodSpec {
    data class Fixed(val startMs: Long, val endMs: Long) : PeriodSpec
    data class Billing(val day: Int, val hour: Int, val minute: Int) : PeriodSpec
    data class Recent(val days: Int) : PeriodSpec
    data class Cycle(val days: Int, val startMs: Long) : PeriodSpec
}

data class SourceConfig(
    val mode: String,
    val packages: List<String>,
    val tethering: Boolean,
    val removed: Boolean,
)

data class SimConfig(
    val specific: Boolean,
    val key: String?,
    val label: String?,
    val imsi: String?,
    val savedId: String?,
)

data class SavedSimConfig(val id: String, val name: String, val imsi: String)

data class WatchConfigModel(
    val id: String,
    val name: String,
    val period: PeriodSpec,
    val roaming: String,
    val source: SourceConfig,
    val sim: SimConfig,
    /** 固定 UTC 偏移（分鐘）；null = 裝置時區。 */
    val utcOffsetMinutes: Int?,
    val network: String = "mobile",
    /** 流量額度，例如 `1GB`；null = 沒有設定。 */
    val quota: String? = null,
    /** 用量達額度的幾 %（1–100，由小到大、不重複、最多 5 個）時通知；空 = 不通知。需要有額度才有意義。 */
    val alertPercents: List<Int> = emptyList(),
    /** 通知是否做成消不掉（ongoing）的常駐通知。 */
    val alertPersistent: Boolean = false,
)

/** 與 lib/models/watch_config.dart 的 parseQuota / quotaBytes 一致。 */
object Quota {
    private val pattern = Regex("""(\d{1,6}(?:\.\d{1,2})?)(MB|GB)""")

    fun bytes(quota: String?, base: Int): Long? {
        val m = pattern.matchEntire(quota ?: return null) ?: return null
        val amount = m.groupValues[1].toDouble()
        if (amount <= 0) return null
        val unit = base.toLong() * base * if (m.groupValues[2] == "GB") base else 1
        return Math.round(amount * unit)
    }
}

object ConfigJson {

    fun parseConfigs(raw: String?): List<WatchConfigModel> {
        val list = rootList(raw, "configs") ?: return emptyList()
        return (0 until list.length()).mapNotNull { i ->
            list.optJSONObject(i)?.let(::parseConfig)
        }
    }

    fun parseSavedSims(raw: String?): List<SavedSimConfig> {
        val list = rootList(raw, "sims") ?: return emptyList()
        return (0 until list.length()).mapNotNull { i ->
            val o = list.optJSONObject(i) ?: return@mapNotNull null
            val id = o.optString("id")
            val imsi = o.optString("imsi")
            if (id.isEmpty() || imsi.isEmpty()) null
            else SavedSimConfig(id, o.optString("name").ifEmpty { imsi.takeLast(4) }, imsi)
        }
    }

    private fun rootList(raw: String?, key: String): JSONArray? {
        if (raw.isNullOrEmpty()) return null
        return try {
            JSONObject(raw).optJSONArray(key)
        } catch (_: Exception) {
            null
        }
    }

    private fun parseConfig(o: JSONObject): WatchConfigModel? {
        val id = o.optString("id")
        if (id.isEmpty()) return null
        val wifi = o.optString("network") == "wifi"
        return WatchConfigModel(
            id = id,
            name = o.optString("name"),
            period = parsePeriod(o.optJSONObject("period")),
            // 漫遊與 SIM 只對行動網路有意義（同 Dart 端的 WatchConfig）。
            roaming = if (wifi) "all" else o.optString("roaming", "all"),
            source = parseSource(o.optJSONObject("source")),
            sim = parseSim(if (wifi) null else o.optJSONObject("sim")),
            utcOffsetMinutes = if (o.has("utcOffsetMinutes") && !o.isNull("utcOffsetMinutes"))
                o.optInt("utcOffsetMinutes").coerceIn(-720, 840) else null,
            network = if (wifi) "wifi" else "mobile",
            quota = o.optString("quota").takeIf { Quota.bytes(it, 1024) != null },
            alertPercents = alertPercents(o),
            alertPersistent = o.optBoolean("alertPersistent", false),
        )
    }

    const val MAX_ALERT_PERCENTS = 5

    /**
     * 與 Dart 端的 normalizeAlertPercents 一致：只留 1–100 的整數（字串、小數都不算），
     * 去除重複、由小到大，最多 5 個。也接受早期版本的單一 `alertPercent`。
     */
    private fun alertPercents(o: JSONObject): List<Int> {
        val list = o.optJSONArray("alertPercents")
        val raw: List<Any?> = when {
            list != null -> (0 until list.length()).map { list.opt(it) }
            o.has("alertPercents") -> emptyList()
            else -> listOf(o.opt("alertPercent"))
        }
        return raw.mapNotNull { v ->
            val d = (v as? Number)?.toDouble() ?: return@mapNotNull null
            if (d == Math.floor(d) && d in 1.0..100.0) d.toInt() else null
        }.distinct().sorted().take(MAX_ALERT_PERCENTS)
    }

    private fun parsePeriod(o: JSONObject?): PeriodSpec {
        o ?: return PeriodSpec.Billing(1, 0, 0)
        return when (o.optString("type")) {
            "fixed" ->
                if (o.has("start") && o.has("end")) PeriodSpec.Fixed(o.getLong("start"), o.getLong("end"))
                else PeriodSpec.Billing(1, 0, 0)
            "cycle" ->
                if (o.has("start")) PeriodSpec.Cycle(o.optInt("days", 1).coerceIn(1, 3650), o.getLong("start"))
                else PeriodSpec.Billing(1, 0, 0)
            "recent" -> PeriodSpec.Recent(o.optInt("days", 30).coerceIn(1, 3650))
            else -> PeriodSpec.Billing(
                o.optInt("day", 1).coerceIn(1, 31),
                o.optInt("hour", 0).coerceIn(0, 23),
                o.optInt("minute", 0).coerceIn(0, 59),
            )
        }
    }

    private fun parseSource(o: JSONObject?): SourceConfig {
        o ?: return SourceConfig("all", emptyList(), false, false)
        val pkgs = o.optJSONArray("packages")
        return SourceConfig(
            mode = o.optString("mode", "all"),
            packages = if (pkgs == null) emptyList()
            else (0 until pkgs.length()).mapNotNull { pkgs.optString(it).takeIf { s -> s.isNotEmpty() } },
            tethering = o.optBoolean("tethering", false),
            removed = o.optBoolean("removed", false),
        )
    }

    private fun parseSim(o: JSONObject?): SimConfig {
        val none = SimConfig(false, null, null, null, null)
        o ?: return none
        val key = o.optString("key")
        if (o.optString("mode") != "specific" || key.isEmpty()) return none
        return SimConfig(
            specific = true,
            key = key,
            label = o.optString("label").takeIf { it.isNotEmpty() },
            imsi = o.optString("imsi").takeIf { it.isNotEmpty() },
            savedId = o.optString("savedId").takeIf { it.isNotEmpty() },
        )
    }
}
