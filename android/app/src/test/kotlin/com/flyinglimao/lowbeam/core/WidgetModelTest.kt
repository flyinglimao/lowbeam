package com.flyinglimao.lowbeam.core

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test
import java.time.Instant
import java.time.ZoneOffset

class WidgetModelTest {
    private val zh = testStrings("values-zh-rTW")
    private val now = Instant.parse("2026-11-26T12:00:00Z")
    private val utc = ZoneOffset.UTC

    private fun config(
        name: String = "本月帳單",
        roaming: String = "all",
        source: SourceConfig = SourceConfig("all", emptyList(), false, false),
        sim: SimConfig = SimConfig(false, null, null, null, null),
        period: PeriodSpec = PeriodSpec.Billing(1, 0, 0),
        offset: Int? = null,
    ) = WatchConfigModel("c1", name, period, roaming, source, sim, offset)

    private val savedJapan = SavedSimConfig("s1", "日本主卡", "440101234567890")

    @Test
    fun ok_showsTotalOnly_withoutSplittingUpAndDown() {
        val s = WidgetModel.build(config(), emptyList(), 1024, now, utc, UsageOutcome.Ok(3_000_000_000L, 500_000_000L), zh)
        assertEquals("3.26 GB", s.total)
        assertEquals("本月帳單", s.name)
        assertEquals("每月 1 日 00:00 重置 · 11/01 – 11/26", s.periodText)
        assertNull(s.message)
        assertEquals(listOf(WidgetChip(ChipKind.SIM, "全部 SIM")), s.chips)
    }

    @Test
    fun unitBaseIsRespected() {
        val s = WidgetModel.build(config(), emptyList(), 1000, now, utc, UsageOutcome.Ok(3_000_000_000L, 500_000_000L), zh)
        assertEquals("3.50 GB", s.total)
    }

    @Test
    fun chips_followTheCardRules() {
        val c = config(
            roaming = "only",
            source = SourceConfig("apps", listOf("a", "b", "c"), true, true),
            sim = SimConfig(true, "k", "SIM 1", null, null),
        )
        assertEquals(
            listOf(
                WidgetChip(ChipKind.SIM, "SIM 1"),
                WidgetChip(ChipKind.ROAMING, "僅漫遊"),
                WidgetChip(ChipKind.NEUTRAL, "3 個應用"),
                WidgetChip(ChipKind.TETHER, "熱點分享"),
                WidgetChip(ChipKind.NEUTRAL, "已移除的應用"),
            ),
            WidgetModel.chips(c, emptyList(), zh),
        )
        assertEquals(
            WidgetChip(ChipKind.TETHER, "僅熱點分享"),
            WidgetModel.chips(config(source = SourceConfig("onlyTethering", emptyList(), false, false)), emptyList(), zh)[1],
        )
        assertEquals(
            WidgetChip(ChipKind.NEUTRAL, "未選擇應用"),
            WidgetModel.chips(config(source = SourceConfig("apps", emptyList(), false, false)), emptyList(), zh)[1],
        )
        assertEquals(WidgetChip(ChipKind.ROAMING, "僅非漫遊"), WidgetModel.chips(config(roaming = "none"), emptyList(), zh)[1])
    }

    @Test
    fun savedSim_isResolvedByIdAndNamedLive() {
        val c = config(sim = SimConfig(true, "saved:s1", "舊名稱", null, "s1"))
        val req = WidgetModel.simRequest(c, listOf(savedJapan))
        assertEquals(SimRequest.Specific("saved:s1", "440101234567890"), req)
        assertEquals("日本主卡", WidgetModel.simLabel(c, listOf(savedJapan), zh))
    }

    @Test
    fun deletedSavedSim_neverFallsBackToAllSim() {
        val c = config(sim = SimConfig(true, "saved:s1", "日本主卡", null, "s1"))
        assertNull(WidgetModel.simRequest(c, emptyList()))
        val s = WidgetModel.build(
            c, emptyList(), 1024, now, utc,
            UsageOutcome.Fail("sim_missing", WidgetModel.KEY_DELETED_SIM),
            zh,
        )
        assertEquals("這張 SIM 已被刪除", s.message)
        assertNull(s.total)
        assertTrue(s.isFailure)
    }

    @Test
    fun simRequest_variants() {
        assertEquals(SimRequest.All, WidgetModel.simRequest(config(), emptyList()))
        val shizukuSim = config(sim = SimConfig(true, "imsi-sha256:abc", "SIM 1", null, null))
        assertEquals(SimRequest.Specific("imsi-sha256:abc", null), WidgetModel.simRequest(shizukuSim, emptyList()))
    }

    @Test
    fun failureMessages_areShortAndPlain() {
        assertEquals("需要 Shizuku", WidgetModel.failureMessage(UsageOutcome.Fail("shizuku_required"), zh))
        assertEquals("找不到這張 SIM", WidgetModel.failureMessage(UsageOutcome.Fail("sim_missing"), zh))
        assertEquals("尚未允許存取使用情況", WidgetModel.failureMessage(UsageOutcome.Fail("usage_access"), zh))
        assertEquals("查詢失敗", WidgetModel.failureMessage(UsageOutcome.Fail("query_failed"), zh))
    }

    @Test
    fun notes_forCarrierMismatchAndIncompleteData() {
        val mismatch = WidgetModel.build(config(), emptyList(), 1024, now, utc, UsageOutcome.Ok(1, 1, "carrier_mismatch"), zh)
        assertEquals("可能已經換卡", mismatch.message)
        assertEquals(false, mismatch.isFailure)
        val old = WidgetModel.build(
            config(period = PeriodSpec.Recent(120)), emptyList(), 1024, now, utc, UsageOutcome.Ok(1, 1),
            zh,
        )
        assertEquals("資料可能不完整", old.message)
    }

    @Test
    fun timeZoneAffectsThePeriodText() {
        val s = WidgetModel.build(
            config(offset = 540), emptyList(), 1024,
            Instant.parse("2026-11-26T15:30:00Z"), ZoneOffset.UTC, UsageOutcome.Ok(0, 0),
            zh,
        )
        assertEquals("每月 1 日 00:00 重置 · 11/01 – 11/27（UTC+09:00）", s.periodText)
    }

    @Test
    fun emptyName_showsPlaceholder() {
        assertEquals("未命名", WidgetModel.build(config(name = ""), emptyList(), 1024, now, utc, UsageOutcome.Ok(0, 0), zh).name)
        assertNotNull(WidgetModel.build(config(), emptyList(), 1024, now, utc, UsageOutcome.Ok(0, 0), zh))
    }

    private fun withQuota(quota: String?, bytes: Long, display: WidgetDisplay) = WidgetModel.build(
        config().copy(quota = quota), emptyList(), 1024, now, utc, UsageOutcome.Ok(bytes, 0), zh, display,
    )

    @Test
    fun used_isTheBigNumberAndQuotaIsContext() {
        val ok = withQuota("1GB", 700_000_000L, WidgetDisplay.USED)
        assertEquals("668 MB", ok.total)
        assertEquals("額度 1.00 GB", ok.quotaText)
        assertEquals(0.35f, ok.progress!!, 0.01f)
        assertEquals(now, ok.updatedAt)
        assertEquals(false, ok.overQuota)
        val over = withQuota("1GB", 3_500_000_000L, WidgetDisplay.USED)
        assertEquals("超出 2.26 GB／1.00 GB", over.quotaText)
        assertEquals(true, over.overQuota)
        assertEquals(false, over.warnTotal)
        assertNull(withQuota(null, 1, WidgetDisplay.USED).quotaText)
        assertNull(withQuota(null, 1, WidgetDisplay.USED).progress)
        assertEquals(0f, over.progress!!, 0.01f)
        assertEquals(1f, withQuota("1GB", 0, WidgetDisplay.USED).progress!!, 0.01f)
    }

    @Test
    fun quotaLine_canBeChosen() {
        fun line(l: QuotaLine, d: WidgetDisplay = WidgetDisplay.USED) = WidgetModel.build(
            config().copy(quota = "1GB"), emptyList(), 1024, now, utc, UsageOutcome.Ok(700_000_000L, 0), zh, d, l,
        ).quotaText
        assertEquals("剩 356 MB", line(QuotaLine.LEFT))
        assertEquals("已用 668 MB／1.00 GB", line(QuotaLine.USED_OF))
        assertEquals("額度 1.00 GB", line(QuotaLine.ALLOWANCE, WidgetDisplay.REMAINING))
        // 超出額度時一律寫超出多少，不受選項影響
        val over = WidgetModel.build(
            config().copy(quota = "1GB"), emptyList(), 1024, now, utc, UsageOutcome.Ok(3_500_000_000L, 0), zh, WidgetDisplay.USED, QuotaLine.LEFT,
        )
        assertEquals("超出 2.26 GB／1.00 GB", over.quotaText)
    }

    @Test
    fun remaining_isTheBigNumberAndUsedIsContext() {
        val left = withQuota("1GB", 700_000_000L, WidgetDisplay.REMAINING)
        assertEquals("356 MB", left.total)
        assertEquals("已用 668 MB／1.00 GB", left.quotaText)
        assertEquals(false, left.warnTotal)
        val over = withQuota("1GB", 3_500_000_000L, WidgetDisplay.REMAINING)
        assertEquals("\u22122.26 GB", over.total)
        assertEquals("已超出 · 額度 1.00 GB", over.quotaText)
        assertEquals(true, over.warnTotal)
    }

    @Test
    fun remainingWithoutAQuota_fallsBackToUsed() {
        val s = withQuota(null, 700_000_000L, WidgetDisplay.REMAINING)
        assertEquals("668 MB", s.total)
        assertNull(s.quotaText)
    }

    @Test
    fun dailyCycle_description() {
        val period = PeriodSpec.Cycle(1, Instant.parse("2026-11-20T00:00:00Z").toEpochMilli())
        val s = WidgetModel.build(config(period = period), emptyList(), 1024, now, utc, UsageOutcome.Ok(0, 0), zh)
        assertEquals("每天 00:00 重置 · 11/26 – 11/26", s.periodText)
    }
}
