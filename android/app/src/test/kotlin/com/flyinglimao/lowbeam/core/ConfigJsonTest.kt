package com.flyinglimao.lowbeam.core

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

/** 讀的是 Dart 端存的 JSON（lib/models/watch_config.dart），格式要對得上。 */
class ConfigJsonTest {
    private val full = """
    {"version":1,"configs":[
      {"id":"a","name":"日本門號漫遊",
       "period":{"type":"fixed","start":1762732800000,"end":1763168400000},
       "roaming":"only",
       "source":{"mode":"apps","packages":["com.a","com.b"],"tethering":true,"removed":false},
       "sim":{"mode":"specific","key":"saved:s1","label":"日本主卡","savedId":"s1"},
       "utcOffsetMinutes":540},
      {"id":"b","name":"本月","period":{"type":"billing","day":31,"hour":23,"minute":59},
       "roaming":"all","source":{"mode":"all","packages":[],"tethering":false,"removed":false},
       "sim":{"mode":"all"}},
      {"id":"c","name":"近 7 天","period":{"type":"recent","days":7}}
    ]}
    """.trimIndent()

    @Test
    fun parsesAllFields() {
        val list = ConfigJson.parseConfigs(full)
        assertEquals(3, list.size)
        val a = list[0]
        assertEquals(PeriodSpec.Fixed(1762732800000, 1763168400000), a.period)
        assertEquals("only", a.roaming)
        assertEquals(SourceConfig("apps", listOf("com.a", "com.b"), true, false), a.source)
        assertEquals(SimConfig(true, "saved:s1", "日本主卡", null, "s1"), a.sim)
        assertEquals(540, a.utcOffsetMinutes)
        assertEquals(PeriodSpec.Billing(31, 23, 59), list[1].period)
        assertNull(list[1].utcOffsetMinutes)
        assertEquals(PeriodSpec.Recent(7), list[2].period)
    }

    @Test
    fun brokenOrMissingDataGivesDefaultsNotCrashes() {
        assertTrue(ConfigJson.parseConfigs(null).isEmpty())
        assertTrue(ConfigJson.parseConfigs("").isEmpty())
        assertTrue(ConfigJson.parseConfigs("{not json").isEmpty())
        assertTrue(ConfigJson.parseConfigs("""{"configs":5}""").isEmpty())
        val c = ConfigJson.parseConfigs("""{"configs":[{"id":"x","period":{"type":"wat"}},{"name":"沒有 id"},3]}""").single()
        assertEquals(PeriodSpec.Billing(1, 0, 0), c.period)
        assertEquals("all", c.roaming)
        assertEquals(SimConfig(false, null, null, null, null), c.sim)
    }

    @Test
    fun numbersAreClamped() {
        val c = ConfigJson.parseConfigs(
            """{"configs":[{"id":"x","period":{"type":"billing","day":99,"hour":-3,"minute":70},"utcOffsetMinutes":99999}]}""",
        ).single()
        assertEquals(PeriodSpec.Billing(31, 0, 59), c.period)
        assertEquals(840, c.utcOffsetMinutes)
    }

    @Test
    fun parsesSavedSims() {
        val sims = ConfigJson.parseSavedSims(
            """{"sims":[{"id":"s1","name":"日本主卡","imsi":"440101234567890"},{"id":"","imsi":"x"},{"id":"s2","imsi":"466920123456789"}]}""",
        )
        assertEquals(listOf(SavedSimConfig("s1", "日本主卡", "440101234567890"), SavedSimConfig("s2", "6789", "466920123456789")), sims)
        assertTrue(ConfigJson.parseSavedSims("{bad").isEmpty())
    }

    @Test
    fun wifiConfig_dropsRoamingAndSim_andOldDataIsMobile() {
        val raw = """{"configs":[
            {"id":"w","network":"wifi","roaming":"only","sim":{"mode":"specific","key":"k","label":"x","savedId":"s"}},
            {"id":"o","roaming":"only"}
        ]}"""
        val (wifi, old) = ConfigJson.parseConfigs(raw)
        assertEquals("wifi", wifi.network)
        assertEquals("all", wifi.roaming)
        assertEquals(SimRequest.All, WidgetModel.simRequest(wifi, emptyList()))
        assertEquals("Wi-Fi", WidgetModel.chips(wifi, emptyList(), testStrings("values")).single().label)
        assertEquals("mobile", old.network)
        assertEquals("only", old.roaming)
    }

    @Test
    fun parsesCycleAndQuota_andIgnoresBadQuota() {
        fun parse(quota: String) = ConfigJson.parseConfigs(
            """{"configs":[{"id":"a","period":{"type":"cycle","days":2,"start":1000},"quota":"$quota"}]}""",
        ).single()
        assertEquals(PeriodSpec.Cycle(2, 1000L), parse("500MB").period)
        assertEquals("500MB", parse("500MB").quota)
        assertEquals(null, parse("lots").quota)
        assertEquals(null, parse("0GB").quota)
        assertEquals(1_000_000_000L, Quota.bytes("1GB", 1000))
        assertEquals(1_073_741_824L, Quota.bytes("1GB", 1024))
    }

    @Test
    fun parsesAlertSettingsAndRejectsBadThresholds() {
        fun parse(extra: String) = ConfigJson.parseConfigs(
            """{"configs":[{"id":"a","period":{"type":"recent","days":2},"quota":"5GB"$extra}]}""",
        ).single()

        val plain = parse("")
        assertNull(plain.alertPercent)
        assertEquals(false, plain.alertPersistent)
        val on = parse(""","alertPercent":80,"alertPersistent":true""")
        assertEquals(80, on.alertPercent)
        assertEquals(true, on.alertPersistent)
        assertEquals(1, parse(""","alertPercent":1""").alertPercent)
        assertEquals(100, parse(""","alertPercent":100""").alertPercent)
        for (bad in listOf("0", "101", "-3", "\"80\"", "null", "80.5")) {
            assertNull(bad, parse(""","alertPercent":$bad""").alertPercent)
        }
    }
}
