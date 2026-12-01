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
    fun parsesAlertThresholdsLikeTheDartSide() {
        fun parse(extra: String) = ConfigJson.parseConfigs(
            """{"configs":[{"id":"a","period":{"type":"recent","days":2},"quota":"5GB"$extra}]}""",
        ).single()
        fun percents(json: String) = parse(""","alertPercents":$json""").alertPercents

        val plain = parse("")
        assertEquals(emptyList<Int>(), plain.alertPercents)
        assertEquals(false, plain.alertPersistent)
        val on = parse(""","alertPercents":[80,50],"alertPersistent":true""")
        assertEquals(listOf(50, 80), on.alertPercents)
        assertEquals(true, on.alertPersistent)

        assertEquals(listOf(50, 80, 100), percents("[100,50,80,50]"))
        assertEquals(listOf(70), percents("""[0,-5,101,80.5,"80",null,true,70]"""))
        assertEquals(listOf(10, 20, 30, 40, 50), percents("[70,60,50,40,30,20,10]"))
        assertEquals(listOf(1, 100), percents("[1,100]"))
        assertEquals(emptyList<Int>(), percents("[]"))
        assertEquals(emptyList<Int>(), percents(""""80""""))
    }

    @Test
    fun acceptsTheEarlierSingleThreshold() {
        fun single(json: String) = ConfigJson.parseConfigs(
            """{"configs":[{"id":"a","period":{"type":"recent","days":2},"quota":"5GB","alertPercent":$json}]}""",
        ).single().alertPercents
        assertEquals(listOf(75), single("75"))
        assertEquals(emptyList<Int>(), single("0"))
        assertEquals(emptyList<Int>(), single(""""80""""))
        assertEquals(emptyList<Int>(), single("80.5"))
        assertEquals(emptyList<Int>(), single("null"))
        val both = ConfigJson.parseConfigs(
            """{"configs":[{"id":"a","period":{"type":"recent","days":2},"alertPercent":75,"alertPercents":[60]}]}""",
        ).single()
        assertEquals(listOf(60), both.alertPercents)
    }
}
