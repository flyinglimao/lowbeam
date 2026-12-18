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
    fun compactShowsRefreshOnlyWhenWideEnough() {
        assertTrue(WidgetLayout.compactRefresh(250))
        assertFalse(WidgetLayout.compactRefresh(180))
    }

    @Test
    fun narrowOrTallWidgetsUseTheTallShape() {
        assertEquals(WidgetShape.WIDE, WidgetLayout.shape(0, 0))
        assertEquals(WidgetShape.WIDE, WidgetLayout.shape(250, 146))
        assertEquals(WidgetShape.WIDE, WidgetLayout.shape(250, 222))
        assertEquals(WidgetShape.WIDE, WidgetLayout.shape(250, 60))
        assertEquals(WidgetShape.WIDE, WidgetLayout.shape(110, 60))
        assertEquals(WidgetShape.TALL, WidgetLayout.shape(160, 222))
        assertEquals(WidgetShape.TALL, WidgetLayout.shape(110, 110))
        assertEquals(WidgetShape.TALL, WidgetLayout.shape(180, 296))
        // 兩格寬、兩列高 → 直式；三格寬、兩列高 → 橫式
        assertEquals(WidgetShape.TALL, WidgetLayout.shape(168, 191))
        assertEquals(WidgetShape.TALL, WidgetLayout.shape(186, 213))
        assertEquals(WidgetShape.WIDE, WidgetLayout.shape(258, 191))
        assertEquals(WidgetShape.WIDE, WidgetLayout.shape(205, 160))
    }

    @Test
    fun tallDropsDetailsWhenShort() {
        assertFalse(WidgetLayout.tallShowsQuota(150))
        assertTrue(WidgetLayout.tallShowsQuota(222))
        assertFalse(WidgetLayout.tallShowsChips(222))
        assertTrue(WidgetLayout.tallShowsChips(296))
    }

    @Test
    fun tallDropsThePeriodWhenSmall() {
        assertTrue(WidgetLayout.tallShowsPeriod(0, 0))
        assertFalse(WidgetLayout.tallShowsPeriod(200, 120))
        assertFalse(WidgetLayout.tallShowsPeriod(134, 223))
        assertFalse(WidgetLayout.tallShowsPeriod(186, 222))
        assertTrue(WidgetLayout.tallShowsPeriod(220, 222))
    }
}
