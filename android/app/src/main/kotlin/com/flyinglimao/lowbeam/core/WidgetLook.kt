package com.flyinglimao.lowbeam.core

import kotlin.math.abs

/** 深淺色：AUTO 跟著系統，其他固定。 */
enum class WidgetTheme { AUTO, LIGHT, DARK }

/** 外觀：深淺色與主色（0xRRGGBB；null = 預設的藍色，沿用資源檔裡調好的顏色）。 */
data class WidgetLook(val theme: WidgetTheme = WidgetTheme.AUTO, val accent: Int? = null) {
    val isDefault: Boolean get() = theme == WidgetTheme.AUTO && accent == null

    /** 例如 `dark:1F5FBF`；沒有自訂主色寫 `-`。 */
    fun encode(): String = "${theme.name.lowercase()}:" + (accent?.let { "%06X".format(it and 0xFFFFFF) } ?: "-")

    companion object {
        /** 讀不懂（或沒存過）就回到預設。 */
        fun decode(text: String?): WidgetLook {
            val parts = text?.split(':') ?: return WidgetLook()
            val theme = WidgetTheme.entries.firstOrNull { it.name.equals(parts[0], ignoreCase = true) } ?: return WidgetLook()
            return WidgetLook(theme, parts.getOrNull(1)?.let(::parseHex))
        }

        /** `#RRGGBB` 或 `RRGGBB`；不是六位十六進位就回傳 null。 */
        fun parseHex(text: String): Int? {
            val hex = text.trim().removePrefix("#")
            return if (hex.length == 6 && hex.all { it in "0123456789abcdefABCDEF" }) hex.toInt(16) else null
        }
    }
}

/** 一個主色在不同地方用的明暗：圖形（環、條）、淺色背景上的文字、深色背景上的文字。 */
data class AccentShades(val graphic: Int, val onLight: Int, val onDark: Int)

object Accent {
    /** 色盤上的主色（第一個藍色就是預設，但預設實際上沿用資源檔的顏色）。 */
    val presets = listOf(0x3F82EE, 0x14A090, 0x3FA34D, 0xE0A020, 0xE0702A, 0xD6477F, 0x8A5CE0)

    /** 色相滑桿選出的顏色：色相 0–360，飽和度與明度固定在好看的範圍。 */
    fun fromHue(hue: Float): Int = fromHsl(hue.coerceIn(0f, 359f), 0.75f, 0.55f)

    fun hueOf(rgb: Int): Float = toHsl(rgb).first

    /** 同一個色相，只調整明度，讓它在淺色與深色背景上都看得清楚。 */
    fun shades(rgb: Int): AccentShades {
        val (h, s, l) = toHsl(rgb)
        return AccentShades(
            graphic = fromHsl(h, s, l.coerceIn(0.5f, 0.62f)),
            onLight = fromHsl(h, s, minOf(l, 0.40f)),
            onDark = fromHsl(h, s, maxOf(l, 0.75f)),
        )
    }

    private fun toHsl(rgb: Int): Triple<Float, Float, Float> {
        val r = (rgb shr 16 and 0xFF) / 255f
        val g = (rgb shr 8 and 0xFF) / 255f
        val b = (rgb and 0xFF) / 255f
        val max = maxOf(r, g, b)
        val min = minOf(r, g, b)
        val l = (max + min) / 2
        val d = max - min
        if (d == 0f) return Triple(0f, 0f, l)
        val s = d / (1 - abs(2 * l - 1))
        val h = when (max) {
            r -> ((g - b) / d).mod(6f)
            g -> (b - r) / d + 2
            else -> (r - g) / d + 4
        } * 60f
        return Triple(h, s, l)
    }

    private fun fromHsl(h: Float, s: Float, l: Float): Int {
        val c = (1 - abs(2 * l - 1)) * s
        val x = c * (1 - abs((h / 60f).mod(2f) - 1))
        val m = l - c / 2
        val (r, g, b) = when ((h / 60f).toInt().coerceIn(0, 5)) {
            0 -> Triple(c, x, 0f)
            1 -> Triple(x, c, 0f)
            2 -> Triple(0f, c, x)
            3 -> Triple(0f, x, c)
            4 -> Triple(x, 0f, c)
            else -> Triple(c, 0f, x)
        }
        fun ch(v: Float) = ((v + m) * 255f + 0.5f).toInt().coerceIn(0, 255)
        return ch(r) shl 16 or (ch(g) shl 8) or ch(b)
    }
}
