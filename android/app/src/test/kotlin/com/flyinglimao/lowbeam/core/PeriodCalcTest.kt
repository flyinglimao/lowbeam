package com.flyinglimao.lowbeam.core

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test
import java.time.Instant
import java.time.ZoneId
import java.time.ZoneOffset

/** 與 test/period_calculator_test.dart、test/time_zone_test.dart 對應：兩邊的規則必須一致。 */
class PeriodCalcTest {
    private val jst = ZoneOffset.ofHours(9)
    private val billing = PeriodSpec.Billing(1, 0, 0)

    private fun utc(y: Int, m: Int, d: Int, h: Int = 0, min: Int = 0): Instant =
        Instant.parse("%04d-%02d-%02dT%02d:%02d:00Z".format(y, m, d, h, min))

    @Test
    fun billing_japanTime_startsAtJstMidnight() {
        val r = PeriodCalc.resolve(billing, utc(2026, 11, 26, 15, 30), jst) // 日本 11/27 00:30
        assertEquals(utc(2026, 10, 31, 15), r.start)
        assertEquals(utc(2026, 11, 30, 15), r.end)
    }

    @Test
    fun billing_exactlyAtResetInstant_startsNewCycle() {
        val at = PeriodCalc.resolve(billing, utc(2026, 11, 30, 15), jst)
        assertEquals(utc(2026, 11, 30, 15), at.start)
        assertEquals(utc(2026, 12, 31, 15), at.end)
        val before = PeriodCalc.resolve(billing, utc(2026, 11, 30, 14, 59), jst)
        assertEquals(utc(2026, 10, 31, 15), before.start)
    }

    @Test
    fun billing_sameInstantDifferentZones_differsByOneHour() {
        val now = utc(2026, 11, 30, 15, 30)
        assertEquals(utc(2026, 11, 30, 15), PeriodCalc.resolve(billing, now, jst).start)
        assertEquals(utc(2026, 10, 31, 16), PeriodCalc.resolve(billing, now, ZoneOffset.ofHours(8)).start)
    }

    @Test
    fun billing_dayLargerThanMonth_usesLastDay() {
        val spec = PeriodSpec.Billing(31, 0, 0)
        val r = PeriodCalc.resolve(spec, utc(2026, 2, 27, 15, 30), jst) // 日本 2/28 00:30
        assertEquals(utc(2026, 2, 27, 15), r.start) // 日本 2/28 00:00
        assertEquals(utc(2026, 3, 30, 15), r.end) // 日本 3/31 00:00
        // 閏年二月是 29 日
        val leap = PeriodCalc.resolve(spec, utc(2028, 2, 28, 15, 30), jst)
        assertEquals(utc(2028, 2, 28, 15), leap.start)
    }

    @Test
    fun billing_beforeResetDay_belongsToPreviousMonth() {
        val r = PeriodCalc.resolve(PeriodSpec.Billing(15, 0, 0), utc(2026, 11, 3, 0), ZoneOffset.UTC)
        assertEquals(utc(2026, 10, 15), r.start)
        assertEquals(utc(2026, 11, 15), r.end)
    }

    @Test
    fun billing_acrossNewYear() {
        val r = PeriodCalc.resolve(PeriodSpec.Billing(15, 8, 30), utc(2026, 1, 5), jst)
        assertEquals(utc(2025, 12, 14, 23, 30), r.start)
        assertEquals(utc(2026, 1, 14, 23, 30), r.end)
        val dec = PeriodCalc.resolve(PeriodSpec.Billing(15, 0, 0), utc(2026, 12, 20), ZoneOffset.UTC)
        assertEquals(utc(2027, 1, 15), dec.end)
    }

    @Test
    fun billing_nowIsAlwaysInsideThePeriod() {
        val zone = ZoneId.of("America/New_York") // 有夏令時間
        for (day in listOf(1, 15, 28, 29, 30, 31)) {
            for (m in 1..12) {
                val now = utc(2027, m, 10, 12, 34)
                val r = PeriodCalc.resolve(PeriodSpec.Billing(day, 6, 7), now, zone)
                assertFalse("$day/$m", r.start.isAfter(now))
                assertTrue("$day/$m", r.end.isAfter(now))
            }
        }
    }

    @Test
    fun recent_isNowMinusDays() {
        val now = utc(2026, 11, 27, 10, 20)
        val r = PeriodCalc.resolve(PeriodSpec.Recent(7), now, jst)
        assertEquals(utc(2026, 11, 20, 10, 20), r.start)
        assertEquals(now, r.end)
    }

    @Test
    fun fixed_isReturnedAsIs_andEffectiveEndStopsAtNow() {
        val spec = PeriodSpec.Fixed(utc(2026, 11, 1).toEpochMilli(), utc(2026, 11, 10).toEpochMilli())
        val r = PeriodCalc.resolve(spec, utc(2026, 11, 27), jst)
        assertEquals(utc(2026, 11, 10), r.effectiveEnd(utc(2026, 11, 27)))
        assertEquals(utc(2026, 11, 5), r.effectiveEnd(utc(2026, 11, 5)))
        assertTrue(r.isEmptyAt(utc(2026, 10, 1)))
    }

    @Test
    fun zoneFor_prefersExplicitOffset() {
        assertEquals(jst, PeriodCalc.zoneFor(540, ZoneOffset.UTC))
        assertEquals(ZoneOffset.UTC, PeriodCalc.zoneFor(null, ZoneOffset.UTC))
    }

    @Test
    fun incomplete_whenStartIsOlderThan90Days() {
        val now = utc(2026, 11, 27, 12)
        assertTrue(PeriodCalc.isPossiblyIncomplete(now.minusSeconds(91L * 86400), now))
        assertFalse(PeriodCalc.isPossiblyIncomplete(now.minusSeconds(90L * 86400), now))
    }

    // 和 test/plan_test.dart 的「每 N 天」是同一組案例。
    private fun cycle(now: Instant, days: Int) =
        PeriodCalc.resolve(PeriodSpec.Cycle(days, utc(2026, 11, 30, 15).toEpochMilli()), now, jst)

    @Test
    fun cycle_daily_splitsAtResetTime() {
        val before = cycle(utc(2026, 12, 3, 14, 59), 1)
        assertEquals(utc(2026, 12, 2, 15), before.start)
        assertEquals(utc(2026, 12, 3, 15), before.end)
        assertEquals(utc(2026, 12, 3, 15), cycle(utc(2026, 12, 3, 15), 1).start)
    }

    @Test
    fun cycle_weekly_acrossYears() {
        val r = cycle(utc(2027, 1, 1, 3), 7)
        assertEquals(utc(2026, 12, 28, 15), r.start)
        assertEquals(utc(2027, 1, 4, 15), r.end)
    }

    @Test
    fun cycle_anchorNotAtMidnight() {
        val spec = PeriodSpec.Cycle(1, utc(2026, 12, 1, 5, 30).toEpochMilli())
        val r = PeriodCalc.resolve(spec, utc(2026, 12, 3, 5, 29), ZoneOffset.UTC)
        assertEquals(utc(2026, 12, 2, 5, 30), r.start)
    }

    @Test
    fun cycle_beforeAnchor_isEmpty() {
        val now = utc(2026, 11, 20)
        val r = cycle(now, 3)
        assertEquals(utc(2026, 11, 30, 15), r.start)
        assertTrue(r.isEmptyAt(now))
    }
}
