package com.flyinglimao.lowbeam.core

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class WidgetOptionsTest {
    @Test
    fun presetsResolveToItems() {
        assertEquals(WidgetItems(), WidgetOptions(WidgetPreset.AUTO).items)
        assertEquals(WidgetItems(), WidgetOptions(WidgetPreset.FULL).items)
        assertEquals(WidgetItems(period = false, chips = false), WidgetOptions(WidgetPreset.COMPACT).items)
        val mine = WidgetItems(period = false, quota = true, chips = true, updated = false)
        assertEquals(mine, WidgetOptions(WidgetPreset.CUSTOM, mine).items)
    }

    @Test
    fun onlyAutoFollowsTheSize() {
        assertFalse(WidgetOptions(WidgetPreset.AUTO).forced)
        assertTrue(WidgetOptions(WidgetPreset.FULL).forced)
        assertTrue(WidgetOptions(WidgetPreset.COMPACT).forced)
        assertTrue(WidgetOptions(WidgetPreset.CUSTOM).forced)
    }

    @Test
    fun encodeRoundTrips() {
        val o = WidgetOptions(WidgetPreset.CUSTOM, WidgetItems(period = false, quota = true, chips = false, updated = true))
        assertEquals("custom:0101", o.encode())
        assertEquals(o, WidgetOptions.decode(o.encode()))
    }

    @Test
    fun decodeFallsBackToDefaults() {
        assertEquals(WidgetOptions(), WidgetOptions.decode(null))
        assertEquals(WidgetOptions(), WidgetOptions.decode(""))
        assertEquals(WidgetOptions(), WidgetOptions.decode("bogus:1111"))
        assertEquals(WidgetOptions(WidgetPreset.FULL), WidgetOptions.decode("full:12"))
    }
}
