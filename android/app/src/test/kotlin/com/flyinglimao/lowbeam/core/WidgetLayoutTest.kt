package com.flyinglimao.lowbeam.core

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class WidgetLayoutTest {
    @Test
    fun tierFollowsTheHeight() {
        assertEquals(WidgetTier.FULL, WidgetLayout.tier(0))
        assertEquals(WidgetTier.ROW, WidgetLayout.tier(40))
        assertEquals(WidgetTier.TWO_LINE, WidgetLayout.tier(73))
        assertEquals(WidgetTier.TWO_LINE, WidgetLayout.tier(99))
        assertEquals(WidgetTier.FULL, WidgetLayout.tier(210))
        assertEquals(WidgetTier.LARGE, WidgetLayout.tier(320))
    }

    @Test
    fun refreshMovesToTheTopOnlyInSmallAndWideEnoughWidgets() {
        assertTrue(WidgetLayout.refreshOnTop(WidgetTier.ROW, 250))
        assertFalse(WidgetLayout.refreshOnTop(WidgetTier.ROW, 180))
        assertFalse(WidgetLayout.refreshOnTop(WidgetTier.FULL, 400))
    }
}
