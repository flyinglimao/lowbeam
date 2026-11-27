package com.flyinglimao.lowbeam.core

/*
 * 純 Kotlin：不依賴任何 Android class，才能直接在 JVM 上做單元測試。
 * 下面幾個常數的值與 android.app.usage.NetworkStats.Bucket 相同，
 * 由 AndroidConstantsTest 對照確認，避免兩邊漂移。
 */

/** NetworkStats.Bucket.UID_REMOVED：已移除（解除安裝）應用的流量。 */
const val UID_REMOVED = -4

/** NetworkStats.Bucket.UID_TETHERING：熱點分享的流量。 */
const val UID_TETHERING = -5

/** NetworkStats.Bucket.ROAMING_ALL：不分漫遊（querySummary 理論上不會回傳這個值）。 */
const val ROAMING_ALL = -1

/** NetworkStats.Bucket.ROAMING_NO */
const val ROAMING_NO = 1

/** NetworkStats.Bucket.ROAMING_YES */
const val ROAMING_YES = 2

/** 小於此值（取 appId 後）的 UID 視為系統服務。 */
const val FIRST_APPLICATION_UID = 10000

/** android.os.UserHandle.PER_USER_RANGE：uid = userId * 100000 + appId。 */
const val PER_USER_RANGE = 100000

/** querySummary 逐一讀出的一個 bucket（只留篩選需要的欄位）。 */
data class TrafficBucket(
    val uid: Int,
    val roaming: Int,
    val rxBytes: Long,
    val txBytes: Long,
)

/** 加總結果。rx = 下載、tx = 上傳。 */
data class Usage(
    val rxBytes: Long = 0,
    val txBytes: Long = 0,
    val bucketCount: Int = 0,
) {
    val totalBytes: Long get() = rxBytes + txBytes

    operator fun plus(other: Usage) = Usage(
        rxBytes + other.rxBytes,
        txBytes + other.txBytes,
        bucketCount + other.bucketCount,
    )

    operator fun plus(bucket: TrafficBucket) = Usage(
        rxBytes + bucket.rxBytes,
        txBytes + bucket.txBytes,
        bucketCount + 1,
    )
}

enum class RoamingFilter {
    ALL,
    ONLY_ROAMING,
    ONLY_NON_ROAMING;

    fun accepts(bucketRoaming: Int): Boolean = when (this) {
        ALL -> true
        // querySummary 會明確回傳 ROAMING_YES / ROAMING_NO；ROAMING_ALL 或未知值
        // 無法判斷是否漫遊，在篩選漫遊時一律不計入（不猜測）。
        ONLY_ROAMING -> bucketRoaming == ROAMING_YES
        ONLY_NON_ROAMING -> bucketRoaming == ROAMING_NO
    }

    companion object {
        fun parse(value: String?): RoamingFilter = when (value) {
            "only" -> ONLY_ROAMING
            "none" -> ONLY_NON_ROAMING
            else -> ALL
        }
    }
}

sealed interface SourceFilter {
    fun accepts(uid: Int): Boolean

    /** 全部來源（含熱點分享、已移除的應用）。 */
    data object All : SourceFilter {
        override fun accepts(uid: Int) = true
    }

    data object ExcludeTethering : SourceFilter {
        override fun accepts(uid: Int) = uid != UID_TETHERING
    }

    data object OnlyTethering : SourceFilter {
        override fun accepts(uid: Int) = uid == UID_TETHERING
    }

    /** 指定應用（已由 package name 解析成 UID），加上兩個特殊項目的開關。 */
    data class Apps(
        val uids: Set<Int>,
        val includeTethering: Boolean = false,
        val includeRemoved: Boolean = false,
    ) : SourceFilter {
        override fun accepts(uid: Int) = when (uid) {
            UID_TETHERING -> includeTethering
            UID_REMOVED -> includeRemoved
            else -> uid in uids
        }
    }
}

enum class UidKind { APP, SYSTEM, TETHERING, REMOVED, OTHER }

/** 依 uid 分類。其他負值（例如 UID_ALL = -1）歸為 OTHER。 */
fun classifyUid(uid: Int): UidKind = when {
    uid == UID_TETHERING -> UidKind.TETHERING
    uid == UID_REMOVED -> UidKind.REMOVED
    uid < 0 -> UidKind.OTHER
    uid % PER_USER_RANGE < FIRST_APPLICATION_UID -> UidKind.SYSTEM
    else -> UidKind.APP
}

/** 把「各應用用量」拆成 App / 系統服務 / 熱點分享 / 已移除。 */
data class UsageBreakdown(
    val byAppUid: Map<Int, Usage>,
    val system: Usage,
    val tethering: Usage,
    val removed: Usage,
    val other: Usage,
)

object TrafficAggregator {

    /** 套用漫遊與來源篩選後加總。 */
    fun sum(
        buckets: Iterable<TrafficBucket>,
        roaming: RoamingFilter,
        source: SourceFilter,
    ): Usage {
        var rx = 0L
        var tx = 0L
        var count = 0
        for (b in buckets) {
            if (!roaming.accepts(b.roaming)) continue
            if (!source.accepts(b.uid)) continue
            rx += b.rxBytes
            tx += b.txBytes
            count++
        }
        return Usage(rx, tx, count)
    }

    /** 只套用漫遊篩選，依 uid 分類加總（選擇應用畫面用，不套用來源篩選）。 */
    fun breakdown(
        buckets: Iterable<TrafficBucket>,
        roaming: RoamingFilter,
    ): UsageBreakdown {
        val apps = HashMap<Int, Usage>()
        var system = Usage()
        var tethering = Usage()
        var removed = Usage()
        var other = Usage()
        for (b in buckets) {
            if (!roaming.accepts(b.roaming)) continue
            when (classifyUid(b.uid)) {
                UidKind.APP -> apps[b.uid] = (apps[b.uid] ?: Usage()) + b
                UidKind.SYSTEM -> system += b
                UidKind.TETHERING -> tethering += b
                UidKind.REMOVED -> removed += b
                UidKind.OTHER -> other += b
            }
        }
        return UsageBreakdown(apps, system, tethering, removed, other)
    }
}
