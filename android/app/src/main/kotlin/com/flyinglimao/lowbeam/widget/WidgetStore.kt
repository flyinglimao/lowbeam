package com.flyinglimao.lowbeam.widget

import android.content.Context
import com.flyinglimao.lowbeam.core.ConfigJson
import com.flyinglimao.lowbeam.core.SavedSimConfig
import com.flyinglimao.lowbeam.core.WatchConfigModel
import com.flyinglimao.lowbeam.core.QuotaLine
import com.flyinglimao.lowbeam.core.WidgetDisplay
import com.flyinglimao.lowbeam.core.WidgetLook
import com.flyinglimao.lowbeam.core.WidgetOptions

/**
 * widget 的資料來源。設定與 SIM 清單是 Dart 端用 shared_preferences 存的
 * （檔名 FlutterSharedPreferences、key 前綴 `flutter.`），這裡唯讀；
 * 「哪個 widget 顯示哪一組設定」是 widget 自己的資料，存在另一個檔案。
 */
object WidgetStore {
    private const val FLUTTER_PREFS = "FlutterSharedPreferences"
    private const val BINDINGS = "lowbeam_widget_bindings"

    private fun flutter(ctx: Context) = ctx.getSharedPreferences(FLUTTER_PREFS, Context.MODE_PRIVATE)

    fun configs(ctx: Context): List<WatchConfigModel> =
        ConfigJson.parseConfigs(flutter(ctx).getString("flutter.watch_configs", null))

    fun savedSims(ctx: Context): List<SavedSimConfig> =
        ConfigJson.parseSavedSims(flutter(ctx).getString("flutter.saved_sims", null))

    /** 流量進位（1024 或 1000），預設 1024。 */
    fun unitBase(ctx: Context): Int = try {
        if (flutter(ctx).getLong("flutter.unit_base", 1024) == 1000L) 1000 else 1024
    } catch (_: ClassCastException) {
        1024
    }

    fun boundConfigId(ctx: Context, widgetId: Int): String? =
        ctx.getSharedPreferences(BINDINGS, Context.MODE_PRIVATE).getString("w$widgetId", null)

    fun bind(ctx: Context, widgetId: Int, configId: String) {
        ctx.getSharedPreferences(BINDINGS, Context.MODE_PRIVATE).edit().putString("w$widgetId", configId).apply()
    }

    fun display(ctx: Context, widgetId: Int): WidgetDisplay =
        if (ctx.getSharedPreferences(BINDINGS, Context.MODE_PRIVATE).getString("d$widgetId", null) == "remaining") {
            WidgetDisplay.REMAINING
        } else {
            WidgetDisplay.USED
        }

    fun setDisplay(ctx: Context, widgetId: Int, display: WidgetDisplay) {
        ctx.getSharedPreferences(BINDINGS, Context.MODE_PRIVATE).edit()
            .putString("d$widgetId", display.name.lowercase()).apply()
    }

    fun quotaLine(ctx: Context, widgetId: Int): QuotaLine =
        QuotaLine.entries.firstOrNull { it.name.equals(ctx.getSharedPreferences(BINDINGS, Context.MODE_PRIVATE).getString("q$widgetId", null), true) }
            ?: QuotaLine.AUTO

    fun setQuotaLine(ctx: Context, widgetId: Int, line: QuotaLine) {
        ctx.getSharedPreferences(BINDINGS, Context.MODE_PRIVATE).edit().putString("q$widgetId", line.name.lowercase()).apply()
    }

    fun options(ctx: Context, widgetId: Int): WidgetOptions =
        WidgetOptions.decode(ctx.getSharedPreferences(BINDINGS, Context.MODE_PRIVATE).getString("o$widgetId", null))

    fun setOptions(ctx: Context, widgetId: Int, options: WidgetOptions) {
        ctx.getSharedPreferences(BINDINGS, Context.MODE_PRIVATE).edit().putString("o$widgetId", options.encode()).apply()
    }

    fun look(ctx: Context, widgetId: Int): WidgetLook =
        WidgetLook.decode(ctx.getSharedPreferences(BINDINGS, Context.MODE_PRIVATE).getString("l$widgetId", null))

    fun setLook(ctx: Context, widgetId: Int, look: WidgetLook) {
        ctx.getSharedPreferences(BINDINGS, Context.MODE_PRIVATE).edit().putString("l$widgetId", look.encode()).apply()
    }

    fun unbind(ctx: Context, widgetIds: IntArray) {
        val edit = ctx.getSharedPreferences(BINDINGS, Context.MODE_PRIVATE).edit()
        widgetIds.forEach { edit.remove("w$it").remove("d$it").remove("o$it").remove("q$it").remove("l$it") }
        edit.apply()
    }
}
