package com.flyinglimao.lowbeam.core

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class SimKeyTest {
    private val imsi = "440101234567890"

    @Test
    fun sameCardAlwaysGivesSameKey() {
        assertEquals(SimKey.fromSubscriberId(imsi), SimKey.fromSubscriberId(" $imsi "))
    }

    @Test
    fun differentCardsGiveDifferentKeys() {
        assertNotEquals(SimKey.fromSubscriberId(imsi), SimKey.fromSubscriberId("440101234567891"))
    }

    @Test
    fun keyDoesNotContainTheRawImsi() {
        val key = SimKey.fromSubscriberId(imsi)
        assertFalse(key.contains(imsi))
        assertTrue(key.startsWith("imsi-sha256:"))
        assertEquals("imsi-sha256:".length + 32, key.length)
    }
}
