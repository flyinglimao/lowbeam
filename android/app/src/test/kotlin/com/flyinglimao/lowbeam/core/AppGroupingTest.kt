package com.flyinglimao.lowbeam.core

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class AppGroupingTest {

    private val installed = listOf(
        InstalledPackage("com.example.b", "B", 10102),
        InstalledPackage("com.example.a", "A", 10101),
        // 兩個 package 共用同一個 UID
        InstalledPackage("com.shared.two", "Shared Two", 10200),
        InstalledPackage("com.shared.one", "Shared One", 10200),
        // 系統 UID 底下的 package 也是一般應用
        InstalledPackage("android", "Android 系統", 1000),
        InstalledPackage("com.android.phone", "電話", 1001),
    )

    @Test
    fun groupByUid_mergesPackagesSharingAUid() {
        val groups = AppGrouping.groupByUid(installed)
        assertEquals(listOf(1000, 1001, 10101, 10102, 10200), groups.map { it.uid })
        val shared = groups.last()
        assertEquals(listOf("com.shared.one", "com.shared.two"), shared.packages.map { it.packageName })
        assertEquals("Shared One / Shared Two", shared.label)
    }

    @Test
    fun groupByUid_listsSystemUidPackagesLikeAnyOtherApp() {
        val groups = AppGrouping.groupByUid(installed)
        assertEquals(listOf("com.android.phone"), groups.first { it.uid == 1001 }.packages.map { it.packageName })
    }

    @Test
    fun resolveUids_worksForSystemPackagesToo() {
        assertEquals(setOf(1001), AppGrouping.resolveUids(listOf("com.android.phone"), installed))
    }

    @Test
    fun resolveUids_mapsPackagesToUids() {
        assertEquals(setOf(10101, 10200), AppGrouping.resolveUids(listOf("com.example.a", "com.shared.two"), installed))
    }

    @Test
    fun resolveUids_ignoresPackagesThatAreNoLongerInstalled() {
        assertEquals(setOf(10101), AppGrouping.resolveUids(listOf("com.example.a", "com.gone.app"), installed))
    }

    @Test
    fun resolveUids_emptySelection() {
        assertTrue(AppGrouping.resolveUids(emptyList(), installed).isEmpty())
    }

    @Test
    fun selectingOnePackageOfASharedUidCountsTheWholeUid() {
        val uids = AppGrouping.resolveUids(listOf("com.shared.one"), installed)
        val buckets = listOf(TrafficBucket(10200, ROAMING_NO, 5, 5), TrafficBucket(10101, ROAMING_NO, 9, 9))
        val usage = TrafficAggregator.sum(buckets, RoamingFilter.ALL, SourceFilter.Apps(uids))
        assertEquals(5L, usage.rxBytes)
    }
}
