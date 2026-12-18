package com.flyinglimao.lowbeam.core

/** widget 上可以開關的項目。 */
data class WidgetItems(
    val period: Boolean = true,
    val quota: Boolean = true,
    val chips: Boolean = true,
    val updated: Boolean = true,
)

/** 額度那一行寫什麼。AUTO 跟著大字走：大字是已用就寫額度，大字是剩餘就寫已用／額度。 */
enum class QuotaLine { AUTO, ALLOWANCE, LEFT, USED_OF }

/**
 * AUTO：全部項目，依 widget 大小自動省略放不下的（預設）。
 * FULL：全部項目，不因為太小而省略。
 * COMPACT：只留用量、額度與更新時間。
 * CUSTOM：自己勾選（進階），同樣不因為太小而省略。
 */
enum class WidgetPreset { AUTO, FULL, COMPACT, CUSTOM }

data class WidgetOptions(val preset: WidgetPreset = WidgetPreset.AUTO, val custom: WidgetItems = WidgetItems()) {
    val items: WidgetItems
        get() = when (preset) {
            WidgetPreset.COMPACT -> WidgetItems(period = false, chips = false)
            WidgetPreset.CUSTOM -> custom
            else -> WidgetItems()
        }

    /** true = 使用者指定了要顯示什麼，大小不夠也照放；false = 依大小決定。 */
    val forced: Boolean get() = preset != WidgetPreset.AUTO

    /** 存成一個字串（例如 `custom:1011`）；後面四碼依序是期間、額度、標籤、更新時間。 */
    fun encode(): String =
        "${preset.name.lowercase()}:" + listOf(custom.period, custom.quota, custom.chips, custom.updated).joinToString("") { if (it) "1" else "0" }

    companion object {
        /** 讀不懂（或沒存過）就回到預設，不丟例外。 */
        fun decode(text: String?): WidgetOptions {
            val parts = text?.split(':') ?: return WidgetOptions()
            val preset = WidgetPreset.entries.firstOrNull { it.name.equals(parts[0], ignoreCase = true) } ?: return WidgetOptions()
            val bits = parts.getOrNull(1)?.takeIf { it.length == 4 && it.all { c -> c == '0' || c == '1' } }
                ?: return WidgetOptions(preset)
            return WidgetOptions(preset, WidgetItems(bits[0] == '1', bits[1] == '1', bits[2] == '1', bits[3] == '1'))
        }
    }
}
