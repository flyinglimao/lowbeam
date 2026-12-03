package com.flyinglimao.lowbeam.core

/** widget 依桌面給的高度（dp）決定放多少內容：越小越精簡，越大字越大。 */
enum class WidgetTier { ROW, TWO_LINE, FULL, LARGE }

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

    /** 精簡版沒有底下那一列，重新整理鈕放到標題列；太窄就不放，免得名稱被擠沒。 */
    fun refreshOnTop(tier: WidgetTier, widthDp: Int): Boolean =
        tier < WidgetTier.FULL && widthDp >= 220
}
