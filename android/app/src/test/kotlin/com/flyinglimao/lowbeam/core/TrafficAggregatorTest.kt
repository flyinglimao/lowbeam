package com.flyinglimao.lowbeam.core

import org.junit.Assert.assertEquals
import org.junit.Test

class TrafficAggregatorTest {

    private fun b(uid: Int, roaming: Int, rx: Long, tx: Long) = TrafficBucket(uid, roaming, rx, tx)

    // uid 10100 / 10200：一般應用；1000：系統；
    private val buckets = listOf(
        b(10100, ROAMING_NO, 100, 10),
        b(10100, ROAMING_YES, 200, 20),
        b(10200, ROAMING_NO, 300, 30),
        b(10200, ROAMING_YES, 400, 40),
        b(1000, ROAMING_NO, 500, 50),
        b(UID_TETHERING, ROAMING_NO, 600, 60),
        b(UID_TETHERING, ROAMING_YES, 700, 70),
        b(UID_REMOVED, ROAMING_NO, 800, 80),
    )

    private fun sum(roaming: RoamingFilter, source: SourceFilter) =
        TrafficAggregator.sum(buckets, roaming, source)

    @Test
    fun allSourcesAllRoaming_sumsEverything() {
        val u = sum(RoamingFilter.ALL, SourceFilter.All)
        assertEquals(100 + 200 + 300 + 400 + 500 + 600 + 700 + 800L, u.rxBytes)
        assertEquals(10 + 20 + 30 + 40 + 50 + 60 + 70 + 80L, u.txBytes)
        assertEquals(u.rxBytes + u.txBytes, u.totalBytes)
        assertEquals(8, u.bucketCount)
    }

    @Test
    fun excludeTethering_dropsOnlyTetheringBuckets() {
        val u = sum(RoamingFilter.ALL, SourceFilter.ExcludeTethering)
        assertEquals(100 + 200 + 300 + 400 + 500 + 800L, u.rxBytes)
        assertEquals(10 + 20 + 30 + 40 + 50 + 80L, u.txBytes)
        assertEquals(6, u.bucketCount)
    }

    @Test
    fun onlyTethering_keepsOnlyTetheringBuckets() {
        val u = sum(RoamingFilter.ALL, SourceFilter.OnlyTethering)
        assertEquals(1300L, u.rxBytes)
        assertEquals(130L, u.txBytes)
        assertEquals(1430L, u.totalBytes)
    }

    @Test
    fun roamingOnly_usesRoamingYesBucketsOnly() {
        val u = sum(RoamingFilter.ONLY_ROAMING, SourceFilter.All)
        assertEquals(200 + 400 + 700L, u.rxBytes)
        assertEquals(20 + 40 + 70L, u.txBytes)
    }

    @Test
    fun nonRoamingOnly_usesRoamingNoBucketsOnly() {
        val u = sum(RoamingFilter.ONLY_NON_ROAMING, SourceFilter.All)
        assertEquals(100 + 300 + 500 + 600 + 800L, u.rxBytes)
        assertEquals(10 + 30 + 50 + 60 + 80L, u.txBytes)
    }

    @Test
    fun roamingFilter_doesNotGuessForRoamingAllBuckets() {
        val unknown = listOf(b(10100, ROAMING_ALL, 999, 999), b(10100, ROAMING_YES, 1, 1))
        assertEquals(1L, TrafficAggregator.sum(unknown, RoamingFilter.ONLY_ROAMING, SourceFilter.All).rxBytes)
        assertEquals(0L, TrafficAggregator.sum(unknown, RoamingFilter.ONLY_NON_ROAMING, SourceFilter.All).rxBytes)
        assertEquals(1000L, TrafficAggregator.sum(unknown, RoamingFilter.ALL, SourceFilter.All).rxBytes)
    }

    @Test
    fun apps_selectsOnlyGivenUids() {
        val u = sum(RoamingFilter.ALL, SourceFilter.Apps(setOf(10100)))
        assertEquals(300L, u.rxBytes)
        assertEquals(30L, u.txBytes)
        assertEquals(2, u.bucketCount)
    }

    @Test
    fun apps_specialItemsAreOptIn() {
        val withTethering = sum(RoamingFilter.ALL, SourceFilter.Apps(setOf(10100), includeTethering = true))
        assertEquals(300 + 1300L, withTethering.rxBytes)

        val withRemoved = sum(RoamingFilter.ALL, SourceFilter.Apps(setOf(10100), includeRemoved = true))
        assertEquals(300 + 800L, withRemoved.rxBytes)

        val both = sum(
            RoamingFilter.ALL,
            SourceFilter.Apps(emptySet(), includeTethering = true, includeRemoved = true),
        )
        assertEquals(1300 + 800L, both.rxBytes)
    }

    @Test
    fun apps_emptySelectionYieldsZero() {
        val u = sum(RoamingFilter.ALL, SourceFilter.Apps(emptySet()))
        assertEquals(Usage(), u)
    }

    @Test
    fun apps_combinedWithRoaming() {
        val u = sum(RoamingFilter.ONLY_ROAMING, SourceFilter.Apps(setOf(10100, 10200)))
        assertEquals(200 + 400L, u.rxBytes)
        assertEquals(20 + 40L, u.txBytes)
    }

    @Test
    fun emptyInput_isZero() {
        assertEquals(Usage(), TrafficAggregator.sum(emptyList(), RoamingFilter.ALL, SourceFilter.All))
    }

    @Test
    fun largeValues_doNotOverflowInt() {
        val big = listOf(b(10100, ROAMING_NO, 3_000_000_000L, 3_000_000_000L), b(10100, ROAMING_NO, 3_000_000_000L, 0))
        val u = TrafficAggregator.sum(big, RoamingFilter.ALL, SourceFilter.All)
        assertEquals(6_000_000_000L, u.rxBytes)
        assertEquals(9_000_000_000L, u.totalBytes)
    }

    @Test
    fun classifyUid_onlyTetheringAndRemovedAreSpecial() {
        assertEquals(UidKind.TETHERING, classifyUid(UID_TETHERING))
        assertEquals(UidKind.REMOVED, classifyUid(UID_REMOVED))
        assertEquals(UidKind.OTHER, classifyUid(-1))
        // 其餘 uid（含系統 uid）都是一般應用。
        assertEquals(UidKind.APP, classifyUid(0))
        assertEquals(UidKind.APP, classifyUid(1000))
        assertEquals(UidKind.APP, classifyUid(10123))
        assertEquals(UidKind.APP, classifyUid(1_010_123))
    }

    @Test
    fun breakdown_treatsSystemUidsLikeAnyOtherApp() {
        val data = listOf(
            b(1000, ROAMING_NO, 1, 1),
            b(1001, ROAMING_NO, 2, 2),
            b(10100, ROAMING_NO, 10, 1),
            b(10100, ROAMING_YES, 20, 2),
            b(UID_TETHERING, ROAMING_NO, 100, 100),
            b(UID_REMOVED, ROAMING_NO, 7, 7),
        )
        val r = TrafficAggregator.breakdown(data, RoamingFilter.ALL)
        assertEquals(setOf(1000, 1001, 10100), r.byAppUid.keys)
        assertEquals(Usage(1, 1, 1), r.byAppUid[1000])
        assertEquals(Usage(30, 3, 2), r.byAppUid[10100])
        assertEquals(Usage(100, 100, 1), r.tethering)
        assertEquals(Usage(7, 7, 1), r.removed)
    }

    @Test
    fun breakdown_appliesRoamingFilterButNoSourceFilter() {
        val data = listOf(
            b(10100, ROAMING_NO, 10, 1),
            b(10100, ROAMING_YES, 20, 2),
            b(UID_TETHERING, ROAMING_YES, 5, 5),
            b(UID_TETHERING, ROAMING_NO, 50, 50),
        )
        val r = TrafficAggregator.breakdown(data, RoamingFilter.ONLY_ROAMING)
        assertEquals(20L, r.byAppUid[10100]?.rxBytes)
        assertEquals(5L, r.tethering.rxBytes)
    }

    @Test
    fun systemUidCanBeSelectedLikeAnApp() {
        val uids = setOf(1001)
        val u = sum(RoamingFilter.ALL, SourceFilter.Apps(uids))
        assertEquals(0L, u.rxBytes) // 這份資料裡沒有 uid 1001
        val withSystem = TrafficAggregator.sum(
            listOf(b(1000, ROAMING_NO, 500, 50), b(10100, ROAMING_NO, 1, 1)),
            RoamingFilter.ALL,
            SourceFilter.Apps(setOf(1000)),
        )
        assertEquals(500L, withSystem.rxBytes)
    }
}
