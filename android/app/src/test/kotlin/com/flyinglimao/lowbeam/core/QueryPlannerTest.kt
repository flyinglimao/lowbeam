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
        assertEquals(UsageError.PHONE_PERMISSION, check(phone = false))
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
}
