package com.flyinglimao.lowbeam.widget

import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.view.View
import android.widget.RemoteViews
import com.flyinglimao.lowbeam.MainActivity
import com.flyinglimao.lowbeam.R
import com.flyinglimao.lowbeam.core.ChipKind
import com.flyinglimao.lowbeam.core.WidgetState

/** 把 [WidgetState] 畫到 RemoteViews 上。 */
object WidgetRenderer {

    private val chipSlots = listOf(R.id.w_chip_sim, R.id.w_chip_roaming, R.id.w_chip_tether, R.id.w_chip_n1, R.id.w_chip_n2)

    fun render(ctx: Context, widgetId: Int, state: WidgetState): RemoteViews {
        val views = RemoteViews(ctx.packageName, R.layout.widget_usage)
        views.setTextViewText(R.id.w_name, state.name)
        // layout 裡的字串由桌面依系統語言解析，這裡用 App 的語言蓋掉。
        views.setContentDescription(R.id.w_refresh, ctx.getString(R.string.widget_refresh))
        views.setTextViewText(R.id.w_period, state.periodText)
        views.setTextViewText(R.id.w_total, state.total.orEmpty())
        views.setViewVisibility(R.id.w_total, if (state.total == null) View.GONE else View.VISIBLE)

        if (state.quotaText == null) {
            views.setViewVisibility(R.id.w_quota, View.GONE)
        } else {
            // 超出時換成警示色；每次都要設，RemoteViews 會重用既有的 view。
            val color = if (state.overQuota) R.color.widget_warning else R.color.widget_text
            views.setTextViewText(R.id.w_quota, state.quotaText)
            views.setTextColor(R.id.w_quota, ctx.getColor(color))
            views.setViewVisibility(R.id.w_quota, View.VISIBLE)
        }

        if (state.message == null) {
            views.setViewVisibility(R.id.w_message, View.GONE)
        } else {
            views.setTextViewText(R.id.w_message, state.message)
            views.setViewVisibility(R.id.w_message, View.VISIBLE)
        }

        // 每種標籤有固定樣式的欄位：SIM、漫遊、熱點分享各一個，其他（灰）最多兩個。
        chipSlots.forEach { views.setViewVisibility(it, View.GONE) }
        var neutralUsed = 0
        for (chip in state.chips) {
            val slot = when (chip.kind) {
                ChipKind.SIM -> R.id.w_chip_sim
                ChipKind.ROAMING -> R.id.w_chip_roaming
                ChipKind.TETHER -> R.id.w_chip_tether
                ChipKind.NEUTRAL -> when (neutralUsed++) {
                    0 -> R.id.w_chip_n1
                    1 -> R.id.w_chip_n2
                    else -> continue
                }
            }
            views.setTextViewText(slot, chip.label)
            views.setViewVisibility(slot, View.VISIBLE)
        }

        // 點 widget 開啟 App；點右下角的重新整理圖示只更新這一個 widget。
        val open = PendingIntent.getActivity(
            ctx, 0, Intent(ctx, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        views.setOnClickPendingIntent(R.id.w_root, open)
        val refresh = PendingIntent.getBroadcast(
            ctx, widgetId,
            Intent(ctx, UsageWidgetProvider::class.java)
                .setAction(UsageWidgetProvider.ACTION_REFRESH)
                .putExtra(android.appwidget.AppWidgetManager.EXTRA_APPWIDGET_ID, widgetId),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        views.setOnClickPendingIntent(R.id.w_refresh, refresh)
        return views
    }

    /** 沒有（或找不到）對應設定時顯示的內容。 */
    fun missing(ctx: Context, widgetId: Int, message: String): RemoteViews = render(
        ctx, widgetId,
        WidgetState(
            name = "Lowbeam",
            periodText = ctx.getString(R.string.widget_tap_to_open),
            total = null,
            chips = emptyList(),
            message = message,
            isFailure = true,
        ),
    )
}
