package com.flyinglimao.lowbeam.core

import org.junit.Assert.assertEquals
import org.junit.Test
import java.time.Instant
import java.time.ZoneOffset

/** 與 test/format_test.dart 對應。 */
class FormattingTest {
    private val zh = testStrings("values-zh-rTW")
    @Test
    fun formatBytes_base1024() {
        assertEquals("0 B", Formatting.formatBytes(0))
        assertEquals("1023 B", Formatting.formatBytes(1023))
        assertEquals("1.00 KB", Formatting.formatBytes(1024))
        assertEquals("1.00 GB", Formatting.formatBytes(1024L * 1024 * 1024))
        assertEquals("3.26 GB", Formatting.formatBytes(3_500_000_000L))
        assertEquals("477 MB", Formatting.formatBytes(500_000_000L))
    }

    @Test
    fun formatBytes_base1000() {
        assertEquals("1.00 KB", Formatting.formatBytes(1000, 1000))
        assertEquals("12.3 KB", Formatting.formatBytes(12345, 1000))
        assertEquals("123 MB", Formatting.formatBytes(123_456_789, 1000))
        assertEquals("3.50 GB", Formatting.formatBytes(3_500_000_000L, 1000))
    }

    @Test
    fun offsetLabel() {
        assertEquals("UTC+09:00", Formatting.offsetLabel(540))
        assertEquals("UTC+05:30", Formatting.offsetLabel(330))
        assertEquals("UTC-03:30", Formatting.offsetLabel(-210))
    }

    @Test
    fun describePeriod_matchesTheCard() {
        val now = Instant.parse("2026-11-26T15:30:00Z") // 日本 11/27 00:30
        val zone = ZoneOffset.ofHours(9)
        val billing = PeriodSpec.Billing(1, 0, 0)
        val r = PeriodCalc.resolve(billing, now, zone)
        assertEquals(
            "每月 1 日 00:00 重置 · 11/01 – 11/27（UTC+09:00）",
            Formatting.describePeriod(billing, r, now, zone, 540, zh),
        )
        // 沒指定時區就不標示
        assertEquals(
            "每月 1 日 00:00 重置 · 11/01 – 11/27",
            Formatting.describePeriod(billing, r, now, zone, null, zh),
        )
    }

    @Test
    fun describePeriod_fixedAndRecent() {
        val now = Instant.parse("2026-11-26T12:00:00Z")
        val zone = ZoneOffset.ofHours(9)
        val fixed = PeriodSpec.Fixed(
            Instant.parse("2026-11-10T00:00:00Z").toEpochMilli(),
            Instant.parse("2026-11-15T13:00:00Z").toEpochMilli(),
        )
        assertEquals(
            "固定區間 · 11/10 09:00 – 11/15 22:00（UTC+09:00）",
            Formatting.describePeriod(fixed, PeriodCalc.resolve(fixed, now, zone), now, zone, 540, zh),
        )
        val recent = PeriodSpec.Recent(30)
        assertEquals(
            "最近 30 天 · 10/27 – 11/26",
            Formatting.describePeriod(recent, PeriodCalc.resolve(recent, now, zone), now, zone, null, zh),
        )
    }
}
