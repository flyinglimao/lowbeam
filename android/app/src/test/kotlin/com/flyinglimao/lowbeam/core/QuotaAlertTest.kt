package com.flyinglimao.lowbeam.core

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotEquals
import org.junit.Assert.assertTrue
import org.junit.Test
import java.time.Instant

class QuotaAlertTest {
    private val gb = 1024L * 1024 * 1024
    private val none = AlertMemory(null, false)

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
    fun firstCrossingAlertsWithSound() {
        assertEquals(AlertAction.Show(sound = true, persistent = false), QuotaAlert.decide(true, false, "k", none))
        assertEquals(AlertAction.Show(sound = true, persistent = true), QuotaAlert.decide(true, true, "k", none))
    }

    @Test
    fun oneNormalAlertPerPeriodAndThenQuiet() {
        val shown = AlertMemory("k", false)
        assertEquals(AlertAction.None, QuotaAlert.decide(true, false, "k", shown))
    }

    @Test
    fun persistentAlertIsRefreshedQuietlyEveryCheck() {
        val shown = AlertMemory("k", true)
        assertEquals(AlertAction.Show(sound = false, persistent = true), QuotaAlert.decide(true, true, "k", shown))
    }

    @Test
    fun turningPersistentOffReplacesTheStuckNotification() {
        val shown = AlertMemory("k", true)
        assertEquals(AlertAction.Show(sound = false, persistent = false), QuotaAlert.decide(true, false, "k", shown))
    }

    @Test
    fun turningPersistentOnAfterAnAlertUpgradesItQuietly() {
        val shown = AlertMemory("k", false)
        assertEquals(AlertAction.Show(sound = false, persistent = true), QuotaAlert.decide(true, true, "k", shown))
    }

    @Test
    fun droppingBelowTheThresholdClearsAndRearms() {
        assertEquals(AlertAction.Clear, QuotaAlert.decide(false, true, "k", AlertMemory("k", true)))
        assertEquals(AlertAction.Clear, QuotaAlert.decide(false, false, "k", AlertMemory("k", false)))
        assertEquals(AlertAction.None, QuotaAlert.decide(false, false, "k", none))
    }

    @Test
    fun aNewPeriodAlertsAgain() {
        val old = AlertMemory("1000|80|5GB", false)
        assertEquals(AlertAction.Show(true, false), QuotaAlert.decide(true, false, "2000|80|5GB", old))
    }

    @Test
    fun keyChangesWithPeriodThresholdAndQuota() {
        val cfg = config(PeriodSpec.Billing(1, 0, 0))
        val key = QuotaAlert.stateKey(cfg, period(1000), 80)
        assertEquals(key, QuotaAlert.stateKey(cfg.copy(name = "other", alertPersistent = true), period(1000), 80))
        assertNotEquals(key, QuotaAlert.stateKey(cfg, period(2000), 80))
        assertNotEquals(key, QuotaAlert.stateKey(cfg, period(1000), 90))
        assertNotEquals(key, QuotaAlert.stateKey(cfg.copy(quota = "6GB"), period(1000), 80))
    }

    @Test
    fun recentPeriodsIgnoreTheMovingStart() {
        val cfg = config(PeriodSpec.Recent(7))
        assertEquals(QuotaAlert.stateKey(cfg, period(1000), 80), QuotaAlert.stateKey(cfg, period(999_000), 80))
    }
}
