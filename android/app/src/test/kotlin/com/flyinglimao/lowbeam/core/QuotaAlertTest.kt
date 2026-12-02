package com.flyinglimao.lowbeam.core

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotEquals
import org.junit.Assert.assertTrue
import org.junit.Test
import java.time.Instant

class QuotaAlertTest {
    private val gb = 1024L * 1024 * 1024
    private val none = AlertMemory(null, null, false)

    private fun config(period: PeriodSpec, quota: String? = "5GB") = WatchConfigModel(
        "c", "n", period, "all",
        SourceConfig("all", emptyList(), false, false),
        SimConfig(false, null, null, null, null), null, quota = quota,
    )

    private fun period(startMs: Long) = ResolvedPeriod(Instant.ofEpochMilli(startMs), Instant.ofEpochMilli(startMs + 1000))

    @Test
    fun reachedUsesAnExactComparison() {
        assertFalse(QuotaAlert.reached(4 * gb - 1, 5 * gb, 80))
        assertTrue(QuotaAlert.reached(4 * gb, 5 * gb, 80))
        assertTrue(QuotaAlert.reached(5 * gb, 5 * gb, 100))
        assertFalse(QuotaAlert.reached(5 * gb - 1, 5 * gb, 100))
        assertTrue(QuotaAlert.reached(9 * gb, 5 * gb, 100))
        assertFalse(QuotaAlert.reached(0, 5 * gb, 1))
        assertFalse(QuotaAlert.reached(1, 0, 50))
    }

    @Test
    fun onlyFixedPeriodsEnd() {
        val past = Instant.ofEpochMilli(5000)
        val p = ResolvedPeriod(Instant.ofEpochMilli(0), Instant.ofEpochMilli(1000))
        assertTrue(QuotaAlert.ended(config(PeriodSpec.Fixed(0, 1000)), p, past))
        assertFalse(QuotaAlert.ended(config(PeriodSpec.Fixed(0, 9000)), ResolvedPeriod(p.start, Instant.ofEpochMilli(9000)), past))
        // 「最近 N 天」的結束時間就是現在
        assertFalse(QuotaAlert.ended(config(PeriodSpec.Recent(3)), ResolvedPeriod(p.start, past), past))
    }

    @Test
    fun usedPercentRoundsDown() {
        assertEquals(79, QuotaAlert.usedPercent(4 * gb - 1, 5 * gb))
        assertEquals(80, QuotaAlert.usedPercent(4 * gb, 5 * gb))
        assertEquals(180, QuotaAlert.usedPercent(9 * gb, 5 * gb))
        assertEquals(0, QuotaAlert.usedPercent(5, 0))
    }

    @Test
    fun largeValuesDoNotOverflow() {
        val quota = 999_999L * gb
        assertTrue(QuotaAlert.reached(quota, quota, 100))
        assertEquals(100, QuotaAlert.usedPercent(quota, quota))
    }

    @Test
    fun highestReachedPicksTheTopThresholdOnly() {
        val ps = listOf(50, 80, 100)
        assertEquals(null, QuotaAlert.highestReached(0, 5 * gb, ps))
        assertEquals(null, QuotaAlert.highestReached(5 * gb / 2 - 1, 5 * gb, ps))
        assertEquals(50, QuotaAlert.highestReached(5 * gb / 2, 5 * gb, ps))
        assertEquals(50, QuotaAlert.highestReached(3 * gb, 5 * gb, ps))
        assertEquals(80, QuotaAlert.highestReached(4 * gb, 5 * gb, ps))
        assertEquals(100, QuotaAlert.highestReached(9 * gb, 5 * gb, ps))
        assertEquals(null, QuotaAlert.highestReached(9 * gb, 5 * gb, emptyList()))
    }

    private fun show(sound: Boolean, persistent: Boolean, threshold: Int) =
        AlertAction.Show(sound, persistent, threshold)

    @Test
    fun firstCrossingAlertsWithSound() {
        assertEquals(show(true, false, 50), QuotaAlert.decide(50, false, "k", none))
        assertEquals(show(true, true, 80), QuotaAlert.decide(80, true, "k", none))
    }

    @Test
    fun eachHigherThresholdAlertsAgainWithSound() {
        val at50 = AlertMemory("k", 50, false)
        assertEquals(show(true, false, 80), QuotaAlert.decide(80, false, "k", at50))
        val at80 = AlertMemory("k", 80, false)
        assertEquals(show(true, false, 100), QuotaAlert.decide(100, false, "k", at80))
        // 跳過中間的門檻（一次用很多）：只通知最高的那一階。
        assertEquals(show(true, false, 100), QuotaAlert.decide(100, false, "k", at50))
    }

    @Test
    fun sameThresholdIsQuietForNormalAlerts() {
        assertEquals(AlertAction.None, QuotaAlert.decide(80, false, "k", AlertMemory("k", 80, false)))
    }

    @Test
    fun fallingToALowerThresholdOnlyRearms() {
        // 「最近 N 天」的用量會往下掉：之後再升回去才會再通知。
        assertEquals(AlertAction.Rearm(50), QuotaAlert.decide(50, false, "k", AlertMemory("k", 80, false)))
        assertEquals(show(true, false, 80), QuotaAlert.decide(80, false, "k", AlertMemory("k", 50, false)))
    }

    @Test
    fun persistentAlertIsRefreshedQuietlyEveryCheck() {
        val shown = AlertMemory("k", 80, true)
        assertEquals(show(false, true, 80), QuotaAlert.decide(80, true, "k", shown))
        // 降到較低的門檻時，內容跟著更新並記下新的門檻。
        assertEquals(show(false, true, 50), QuotaAlert.decide(50, true, "k", shown))
        // 升到更高的門檻時要出聲。
        assertEquals(show(true, true, 100), QuotaAlert.decide(100, true, "k", shown))
    }

    @Test
    fun turningPersistentOffReplacesTheStuckNotification() {
        val shown = AlertMemory("k", 80, true)
        assertEquals(show(false, false, 80), QuotaAlert.decide(80, false, "k", shown))
    }

    @Test
    fun turningPersistentOnAfterAnAlertUpgradesItQuietly() {
        val shown = AlertMemory("k", 80, false)
        assertEquals(show(false, true, 80), QuotaAlert.decide(80, true, "k", shown))
    }

    @Test
    fun droppingBelowEveryThresholdClearsAndRearms() {
        assertEquals(AlertAction.Clear, QuotaAlert.decide(null, true, "k", AlertMemory("k", 80, true)))
        assertEquals(AlertAction.Clear, QuotaAlert.decide(null, false, "k", AlertMemory("k", 50, false)))
        assertEquals(AlertAction.None, QuotaAlert.decide(null, false, "k", none))
    }

    @Test
    fun aNewPeriodAlertsAgainEvenAtTheSameThreshold() {
        val old = AlertMemory("1000|5GB", 80, false)
        assertEquals(show(true, false, 80), QuotaAlert.decide(80, false, "2000|5GB", old))
    }

    @Test
    fun oldRecordsWithoutAThresholdAlertOnce() {
        assertEquals(show(true, false, 80), QuotaAlert.decide(80, false, "k", AlertMemory("k", null, false)))
    }

    @Test
    fun keyChangesWithPeriodAndQuotaButNotThresholds() {
        val cfg = config(PeriodSpec.Billing(1, 0, 0))
        val key = QuotaAlert.stateKey(cfg, period(1000))
        assertEquals(
            key,
            QuotaAlert.stateKey(cfg.copy(name = "other", alertPersistent = true, alertPercents = listOf(10, 20)), period(1000)),
        )
        assertNotEquals(key, QuotaAlert.stateKey(cfg, period(2000)))
        assertNotEquals(key, QuotaAlert.stateKey(cfg.copy(quota = "6GB"), period(1000)))
    }

    @Test
    fun recentPeriodsIgnoreTheMovingStart() {
        val cfg = config(PeriodSpec.Recent(7))
        assertEquals(QuotaAlert.stateKey(cfg, period(1000)), QuotaAlert.stateKey(cfg, period(999_000)))
    }
}
