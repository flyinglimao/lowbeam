package com.flyinglimao.lowbeam.core

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Test

class QueryPlannerTest {

    private fun check(
        usage: Boolean = true,
        phone: Boolean = true,
        sim: SimRequest = SimRequest.All,
        shizuku: ShizukuState = ShizukuState.NOT_INSTALLED,
    ) = QueryPlanner.checkPrerequisites(usage, phone, sim, shizuku)

    @Test
    fun allSim_needsNoShizuku() {
        for (state in ShizukuState.values()) {
            assertNull(check(sim = SimRequest.All, shizuku = state))
        }
    }

    @Test
    fun missingUsageAccess_isReportedFirst() {
        assertEquals(UsageError.USAGE_ACCESS, check(usage = false, phone = false))
        assertEquals(UsageError.USAGE_ACCESS, check(usage = false, sim = SimRequest.Specific("x")))
    }

    @Test
    fun missingPhonePermission_isReported() {
        assertEquals(UsageError.PHONE_PERMISSION, check(phone = false, sim = SimRequest.Specific("x")))
        // 全部 SIM、手動輸入的 IMSI 都不需要電話權限
        assertNull(check(phone = false))
    }

    @Test
    fun specificSim_withoutReadyShizuku_requiresShizukuInsteadOfFallingBackToAllSim() {
        val sim = SimRequest.Specific("8981100000000000000")
        for (state in listOf(ShizukuState.NOT_INSTALLED, ShizukuState.NOT_RUNNING, ShizukuState.NO_PERMISSION)) {
            assertEquals(UsageError.SHIZUKU_REQUIRED, check(sim = sim, shizuku = state))
        }
    }

    @Test
    fun specificSim_withReadyShizuku_passes() {
        assertNull(check(sim = SimRequest.Specific("8981100000000000000"), shizuku = ShizukuState.READY))
    }

    private val sims = listOf(
        SimCandidate(3, "8981100000000000001"),
        SimCandidate(5, "8988600000000000002"),
        SimCandidate(7, null),
    )

    @Test
    fun findSim_matchesByKey() {
        assertEquals(5, QueryPlanner.findSim("8988600000000000002", sims)?.subscriptionId)
        assertEquals(3, QueryPlanner.findSim(" 8981100000000000001 ", sims)?.subscriptionId)
    }

    @Test
    fun findSim_returnsNullWhenTheCardIsGone() {
        assertNull(QueryPlanner.findSim("8900000000000000000", sims))
        assertNull(QueryPlanner.findSim("8900000000000000000", emptyList()))
    }

    @Test
    fun findSim_neverMatchesBlankKeyOrUnknownKeys() {
        assertNull(QueryPlanner.findSim("", sims))
        assertNull(QueryPlanner.findSim("   ", sims))
    }

    @Test
    fun specificSim_withManualImsi_needsNoShizuku() {
        val sim = SimRequest.Specific("manual:440101234567890", imsi = "440101234567890")
        for (state in ShizukuState.values()) {
            assertNull(check(sim = sim, shizuku = state))
        }
    }

    @Test
    fun specificSim_withManualImsi_needsUsageAccessButNotThePhonePermission() {
        val sim = SimRequest.Specific("k", imsi = "440101234567890")
        assertEquals(UsageError.USAGE_ACCESS, check(usage = false, sim = sim))
        assertNull(check(phone = false, sim = sim, shizuku = ShizukuState.NOT_INSTALLED))
    }

    @Test
    fun carrierMismatch_comparesPlmnPrefix() {
        val imsi = "440101234567890" // 日本 MCC 440 / MNC 10
        assertEquals(false, QueryPlanner.carrierMismatch(imsi, listOf("44010")))
        assertEquals(false, QueryPlanner.carrierMismatch(imsi, listOf("46692", "44010")))
        assertEquals(true, QueryPlanner.carrierMismatch(imsi, listOf("46692")))
    }

    @Test
    fun carrierMismatch_makesNoJudgementWithoutSimInfo() {
        assertEquals(false, QueryPlanner.carrierMismatch("440101234567890", emptyList()))
        assertEquals(false, QueryPlanner.carrierMismatch("440101234567890", listOf("", " ")))
    }
}
