package com.flyinglimao.lowbeam.core

/** widget 依桌面給的高度（dp）決定放多少內容：越小越精簡，越大字越大。 */
enum class WidgetTier { ROW, TWO_LINE, FULL, LARGE }

/** 橫式（一般）或直式（窄而高，或接近正方形的小格子）。 */
enum class WidgetShape { WIDE, TALL }

object WidgetLayout {
    /**
     * 目前方向下的高度（dp）；0 = 不知道，當作一般大小。
     * 桌面一列約 75–115dp：一列放兩行字，兩列放完整內容，三列以上再放大字。
     */
    fun tier(heightDp: Int): WidgetTier = when {
        heightDp <= 0 -> WidgetTier.FULL
        heightDp < 56 -> WidgetTier.ROW
        heightDp < 130 -> WidgetTier.TWO_LINE
        heightDp < 260 -> WidgetTier.FULL
        else -> WidgetTier.LARGE
    }

    /** 寬度不明就當橫式。窄（約兩格）且夠高，或明顯比寬度高，才用直式。 */
    fun shape(widthDp: Int, heightDp: Int): WidgetShape = when {
        widthDp <= 0 || heightDp <= 0 -> WidgetShape.WIDE
        widthDp < 150 && heightDp >= 100 -> WidgetShape.TALL
        heightDp >= 150 && heightDp >= widthDp * 1.15 -> WidgetShape.TALL
        else -> WidgetShape.WIDE
    }

    /** 精簡版沒有底下那一列，重新整理鈕放在右邊；太窄就不放，免得名稱被擠沒。 */
    fun compactRefresh(widthDp: Int): Boolean = widthDp >= 220

    /** 直式：窄（約兩格）或矮的時候連期間也省掉（跟精簡橫式一樣）；很矮就省掉額度那一行；很高才放標籤。 */
    fun tallNarrow(widthDp: Int): Boolean = widthDp in 1..159
    fun tallShowsPeriod(widthDp: Int, heightDp: Int): Boolean = !tallNarrow(widthDp) && (heightDp <= 0 || heightDp >= 190)
    fun tallShowsQuota(heightDp: Int): Boolean = heightDp <= 0 || heightDp >= 190
    fun tallShowsChips(heightDp: Int): Boolean = heightDp >= 260
}
