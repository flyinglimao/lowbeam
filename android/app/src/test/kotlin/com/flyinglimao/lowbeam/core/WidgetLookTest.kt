package com.flyinglimao.lowbeam.core

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class WidgetLookTest {
    @Test
    fun encodeAndDecode_roundTrip() {
        for (look in listOf(WidgetLook(), WidgetLook(WidgetTheme.DARK, 0x1F5FBF), WidgetLook(WidgetTheme.LIGHT), WidgetLook(WidgetTheme.AUTO, 0x00AA10))) {
            assertEquals(look, WidgetLook.decode(look.encode()))
        }
        assertEquals("dark:1F5FBF", WidgetLook(WidgetTheme.DARK, 0x1F5FBF).encode())
        assertEquals(WidgetLook(), WidgetLook.decode(null))
        assertEquals(WidgetLook(), WidgetLook.decode("garbage"))
        assertEquals(WidgetLook(WidgetTheme.DARK), WidgetLook.decode("dark:zzz"))
        assertTrue(WidgetLook().isDefault)
        assertTrue(!WidgetLook(accent = 0x112233).isDefault)
    }

    @Test
    fun parseHex_acceptsOnlySixDigits() {
        assertEquals(0xFF8800, WidgetLook.parseHex("#ff8800"))
        assertEquals(0x00FF00, WidgetLook.parseHex(" 00ff00 "))
        assertNull(WidgetLook.parseHex("#fff"))
        assertNull(WidgetLook.parseHex("#gg0000"))
        assertNull(WidgetLook.parseHex(""))
    }

    @Test
    fun shades_keepHueAndSeparateLightAndDark() {
        fun lum(c: Int) = (0.299 * (c shr 16 and 255) + 0.587 * (c shr 8 and 255) + 0.114 * (c and 255))
        for (p in Accent.presets + listOf(0x000000, 0xFFFFFF, 0x808080)) {
            val s = Accent.shades(p)
            assertTrue("on light darker than on dark: ${"%06X".format(p)}", lum(s.onLight) <= lum(s.onDark))
            assertTrue(lum(s.onLight) < 150)
            assertTrue(lum(s.onDark) > 100)
        }
        // 紅、綠、藍的主色調整明度後仍是原本的色相
        val red = Accent.shades(0xFF0000)
        assertTrue((red.onLight shr 16 and 255) > (red.onLight and 255) * 2)
    }

    @Test
    fun fromHue_roundTripsTheHue() {
        for (h in listOf(0f, 60f, 120f, 200f, 280f, 330f)) {
            assertEquals(h, Accent.hueOf(Accent.fromHue(h)), 2f)
        }
    }
}
