package com.flyinglimao.lowbeam.core

import org.junit.Assert.assertEquals
import org.junit.Test
import java.time.Instant
import java.time.ZoneOffset

class WidgetStringsTest {
    private val folders = listOf("values", "values-zh", "values-zh-rTW", "values-ja")
    private val placeholder = Regex("""%\d\$[sd]""")

    @Test
    fun everyLanguageHasTheSameKeysAndPlaceholders() {
        fun shape(folder: String) = resourceStrings(folder)
            .mapValues { (_, text) -> placeholder.findAll(text).map { it.value }.sorted().toList() }
        folders.forEach { assertEquals(it, shape("values"), shape(it)) }
    }

    @Test
    fun bothChineseFoldersAreIdentical() {
        assertEquals(resourceStrings("values-zh-rTW"), resourceStrings("values-zh"))
    }

    @Test
    fun englishAndJapaneseWidgetText() {
        val config = WatchConfigModel(
            "c1", "", PeriodSpec.Recent(1), "only",
            SourceConfig("apps", listOf("a"), false, false),
            SimConfig(false, null, null, null, null), 540,
        )
        val now = Instant.parse("2026-11-26T12:00:00Z")
        fun build(folder: String) = WidgetModel.build(
            config, emptyList(), 1024, now, ZoneOffset.UTC,
            UsageOutcome.Fail("usage_access"), testStrings(folder),
        )
        val en = build("values")
        assertEquals("Untitled", en.name)
        assertEquals("Last 1 day · 11/25 – 11/26 (UTC+09:00)", en.periodText)
        assertEquals(listOf("All SIMs", "Roaming only", "1 app"), en.chips.map { it.label })
        assertEquals("Usage access isn’t allowed yet", en.message)
        val ja = build("values-ja")
        assertEquals("直近 1 日間 · 11/25 – 11/26（UTC+09:00）", ja.periodText)
        assertEquals(listOf("すべての SIM", "ローミングのみ", "1 個のアプリ"), ja.chips.map { it.label })
    }
}
