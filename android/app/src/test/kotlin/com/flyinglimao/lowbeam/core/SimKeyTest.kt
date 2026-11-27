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

    @Test
    fun normalizeImsi_stripsSpacesAndDashes() {
        assertEquals("440101234567890", SimKey.normalizeImsi(" 440-10 1234567890\n"))
    }

    @Test
    fun isPlausibleImsi_requires14to15Digits() {
        assertTrue(SimKey.isPlausibleImsi("440101234567890"))
        assertTrue(SimKey.isPlausibleImsi("46692123456789"))
        assertFalse(SimKey.isPlausibleImsi("4401012345678")) // 13 碼
        assertFalse(SimKey.isPlausibleImsi("4401012345678901")) // 16 碼
        assertFalse(SimKey.isPlausibleImsi("44010123456789a"))
        assertFalse(SimKey.isPlausibleImsi(""))
    }
}
