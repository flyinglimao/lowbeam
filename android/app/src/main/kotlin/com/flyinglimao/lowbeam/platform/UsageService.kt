package com.flyinglimao.lowbeam.platform

import android.app.usage.NetworkStats
import android.app.usage.NetworkStatsManager
import android.content.Context
import android.net.ConnectivityManager
import com.flyinglimao.lowbeam.core.AppGrouping
import com.flyinglimao.lowbeam.core.QueryPlanner
import com.flyinglimao.lowbeam.core.RoamingFilter
import com.flyinglimao.lowbeam.core.ShizukuState
import com.flyinglimao.lowbeam.core.SimKey
import com.flyinglimao.lowbeam.core.SimRequest
import com.flyinglimao.lowbeam.core.SourceFilter
import com.flyinglimao.lowbeam.core.TrafficAggregator
import com.flyinglimao.lowbeam.core.TrafficBucket
import com.flyinglimao.lowbeam.core.Usage
import com.flyinglimao.lowbeam.core.UsageError

/** 來自 Dart 的「來源」設定，package name 尚未解析成 UID。 */
data class SourceSpec(
    val mode: String,
    val packages: List<String>,
    val includeTethering: Boolean,
    val includeRemoved: Boolean,
)

data class UsageRequest(
    val startMillis: Long,
    val endMillis: Long,
    val roaming: RoamingFilter,
    val source: SourceSpec,
    val sim: SimRequest,
    val wifi: Boolean = false,
)

data class AppUsageRequest(
    val startMillis: Long,
    val endMillis: Long,
    val roaming: RoamingFilter,
    val sim: SimRequest,
    val wifi: Boolean = false,
)

private sealed interface Prepared {
    data class Ready(val subscriberId: String?, val warning: String? = null) : Prepared
    data class Failed(val error: UsageError, val shizuku: ShizukuState? = null, val detail: String? = null) : Prepared
}

class UsageService(
    private val context: Context,
    private val permissions: Permissions,
    private val shizuku: ShizukuBridge,
    private val sims: SimProvider,
    private val apps: InstalledApps,
) {

    /** 一組觀察設定的用量：依 uid、漫遊在本地篩選後加總。 */
    fun query(request: UsageRequest): Map<String, Any?> {
        val prepared = prepare(request.sim)
        if (prepared is Prepared.Failed) return errorMap(prepared)
        val subscriberId = (prepared as Prepared.Ready).subscriberId
        val warning = prepared.warning

        val buckets = try {
            readBuckets(request.wifi, subscriberId, request.startMillis, request.endMillis)
        } catch (e: SecurityException) {
            return errorMap(Prepared.Failed(UsageError.USAGE_ACCESS))
        } catch (e: Throwable) {
            return errorMap(Prepared.Failed(UsageError.QUERY_FAILED, detail = e.message))
        }

        val usage = TrafficAggregator.sum(buckets, request.roaming, sourceFilter(request.source))
        return okMap(usage) + mapOf("bucketCount" to usage.bucketCount, "warning" to warning)
    }

    /** 選擇應用畫面：所有已安裝應用，加上這段期間各 UID 的用量（不套用來源篩選）。 */
    fun queryByApp(request: AppUsageRequest): Map<String, Any?> {
        val groups = AppGrouping.groupByUid(apps.listWithLabels())

        var error: Prepared.Failed? = null
        var breakdown: com.flyinglimao.lowbeam.core.UsageBreakdown? = null
        val prepared = prepare(request.sim)
        if (prepared is Prepared.Failed) {
            error = prepared
        } else {
            try {
                val buckets = readBuckets(
                    request.wifi,
                    (prepared as Prepared.Ready).subscriberId,
                    request.startMillis,
                    request.endMillis,
                )
                breakdown = TrafficAggregator.breakdown(buckets, request.roaming)
            } catch (e: SecurityException) {
                error = Prepared.Failed(UsageError.USAGE_ACCESS)
            } catch (e: Throwable) {
                error = Prepared.Failed(UsageError.QUERY_FAILED, detail = e.message)
            }
        }

        val appRows = groups.map { group ->
            val usage = breakdown?.byAppUid?.get(group.uid) ?: Usage()
            mapOf(
                "uid" to group.uid,
                "packages" to group.packages.map {
                    mapOf("packageName" to it.packageName, "label" to it.label)
                },
                "rx" to usage.rxBytes,
                "tx" to usage.txBytes,
            )
        }
        val result = mutableMapOf<String, Any?>(
            "status" to if (error == null) "ok" else "error",
            "apps" to appRows,
            "tethering" to (breakdown?.tethering ?: Usage()).toMap(),
            "removed" to (breakdown?.removed ?: Usage()).toMap(),
        )
        if (error != null) result += errorMap(error)
        return result
    }

    // --- 內部 -------------------------------------------------------------

    private fun prepare(sim: SimRequest): Prepared {
        val shizukuState = shizuku.state()
        QueryPlanner.checkPrerequisites(
            usageAccess = permissions.usageAccessGranted(),
            phoneState = permissions.phoneStateGranted(),
            sim = sim,
            shizuku = shizukuState,
        )?.let { return Prepared.Failed(it, shizukuState) }

        return when (sim) {
            SimRequest.All -> Prepared.Ready(null) // 全部 SIM：subscriberId = null
            is SimRequest.Specific -> if (sim.imsi != null) {
                // 使用者手動輸入的 IMSI：直接拿來查，不需要 Shizuku。
                val imsi = SimKey.normalizeImsi(sim.imsi)
                if (!SimKey.isPlausibleImsi(imsi)) {
                    return Prepared.Failed(
                        UsageError.SIM_ID_UNAVAILABLE,
                        detail = "Invalid IMSI format (expected 14–15 digits)",
                    )
                }
                val mismatch = QueryPlanner.carrierMismatch(imsi, sims.activePlmns())
                Prepared.Ready(imsi, if (mismatch) WARNING_CARRIER_MISMATCH else null)
            } else {
                // 指定 SIM 絕不會在這裡退回 null（= 全部 SIM）。
                val match = QueryPlanner.findSim(sim.key, sims.listActive().map { it.toCandidate() })
                    ?: return Prepared.Failed(UsageError.SIM_MISSING)
                val lookup = shizuku.subscriberId(match.subscriptionId)
                val imsi = lookup.value
                    ?: return Prepared.Failed(UsageError.SIM_ID_UNAVAILABLE, detail = lookup.error)
                Prepared.Ready(imsi)
            }
        }
    }

    private fun sourceFilter(spec: SourceSpec): SourceFilter = when (spec.mode) {
        "excludeTethering" -> SourceFilter.ExcludeTethering
        "onlyTethering" -> SourceFilter.OnlyTethering
        "apps" -> SourceFilter.Apps(
            uids = AppGrouping.resolveUids(spec.packages, apps.listFast()),
            includeTethering = spec.includeTethering,
            includeRemoved = spec.includeRemoved,
        )
        else -> SourceFilter.All
    }

    /**
     * 刻意只用 querySummary：queryDetails* 與 querySummaryForDevice 回傳的
     * roaming 欄位一律是 ROAMING_ALL，無法篩選漫遊。
     */
    private fun readBuckets(wifi: Boolean, subscriberId: String?, start: Long, end: Long): List<TrafficBucket> {
        val manager = context.getSystemService(NetworkStatsManager::class.java)
            ?: throw IllegalStateException("NetworkStatsManager is unavailable")
        if (end <= start) return emptyList()
        // Wi-Fi 的 subscriberId 為 null = 所有 Wi-Fi 合計。
        val type = if (wifi) ConnectivityManager.TYPE_WIFI else ConnectivityManager.TYPE_MOBILE
        val stats = manager.querySummary(type, subscriberId, start, end)
        val out = ArrayList<TrafficBucket>()
        val bucket = NetworkStats.Bucket()
        try {
            while (stats.hasNextBucket()) {
                stats.getNextBucket(bucket)
                out += TrafficBucket(bucket.uid, bucket.roaming, bucket.rxBytes, bucket.txBytes)
            }
        } finally {
            stats.close()
        }
        return out
    }

    private fun okMap(usage: Usage): Map<String, Any?> = mapOf(
        "status" to "ok",
        "rx" to usage.rxBytes,
        "tx" to usage.txBytes,
        "total" to usage.totalBytes,
    )

    private fun errorMap(failed: Prepared.Failed): Map<String, Any?> = mapOf(
        "status" to "error",
        "code" to failed.error.wire,
        "shizuku" to failed.shizuku?.wire,
        "detail" to failed.detail,
    )

    private fun Usage.toMap(): Map<String, Any?> = mapOf("rx" to rxBytes, "tx" to txBytes)

    private companion object {
        const val WARNING_CARRIER_MISMATCH = "carrier_mismatch"
    }
}
