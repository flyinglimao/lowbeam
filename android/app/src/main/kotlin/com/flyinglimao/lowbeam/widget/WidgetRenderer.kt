package com.flyinglimao.lowbeam.widget

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.res.Configuration
import android.content.Intent
import android.util.TypedValue
import android.view.View
import android.widget.RemoteViews
import com.flyinglimao.lowbeam.MainActivity
import com.flyinglimao.lowbeam.R
import com.flyinglimao.lowbeam.core.ChipKind
import com.flyinglimao.lowbeam.core.WidgetLayout
import com.flyinglimao.lowbeam.core.WidgetState
import com.flyinglimao.lowbeam.core.WidgetTier

/** 把 [WidgetState] 畫到 RemoteViews 上。 */
object WidgetRenderer {

    private val chipSlots = listOf(R.id.w_chip_sim, R.id.w_chip_roaming, R.id.w_chip_tether, R.id.w_chip_n1, R.id.w_chip_n2)

    /** 各種大小的字級（sp）與內距（dp）。 */
    private class Look(val padH: Int, val padV: Int, val name: Int, val total: Int, val secondary: Int, val quota: Int)

    private fun look(tier: WidgetTier) = when (tier) {
        WidgetTier.ROW -> Look(12, 6, 14, 18, 11, 13)
        WidgetTier.TWO_LINE -> Look(12, 8, 14, 20, 11, 13)
        WidgetTier.FULL -> Look(14, 14, 14, 24, 11, 13)
        WidgetTier.LARGE -> Look(16, 16, 17, 32, 12, 15)
    }

    fun render(ctx: Context, widgetId: Int, state: WidgetState): RemoteViews {
        val views = RemoteViews(ctx.packageName, R.layout.widget_usage)
        val options = AppWidgetManager.getInstance(ctx).getAppWidgetOptions(widgetId)
        // 桌面回報的是直向與橫向兩種大小：直向用「最小寬、最大高」，橫向相反。
        val landscape = ctx.resources.configuration.orientation == Configuration.ORIENTATION_LANDSCAPE
        val width = options.getInt(if (landscape) AppWidgetManager.OPTION_APPWIDGET_MAX_WIDTH else AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, 0)
        val height = options.getInt(if (landscape) AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT else AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT, 0)
        val tier = WidgetLayout.tier(height)
        val full = tier >= WidgetTier.FULL
        val look = look(tier)
        val density = ctx.resources.displayMetrics.density
        fun dp(v: Int) = (v * density).toInt()
        fun sp(id: Int, size: Int) = views.setTextViewTextSize(id, TypedValue.COMPLEX_UNIT_SP, size.toFloat())

        views.setViewPadding(R.id.w_root, dp(look.padH), dp(look.padV), dp(look.padH), dp(look.padV))
        views.setTextViewText(R.id.w_name, state.name)
        sp(R.id.w_name, look.name)
        // layout 裡的字串由桌面依系統語言解析，這裡用 App 的語言蓋掉。
        views.setContentDescription(R.id.w_refresh, ctx.getString(R.string.widget_refresh))
        views.setContentDescription(R.id.w_refresh_top, ctx.getString(R.string.widget_refresh))
        views.setTextViewText(R.id.w_total, state.total.orEmpty())
        sp(R.id.w_total, look.total)
        views.setTextColor(R.id.w_total, ctx.getColor(if (state.warnTotal) R.color.widget_warning else R.color.widget_primary))
        views.setViewVisibility(R.id.w_total, if (state.total == null) View.GONE else View.VISIBLE)

        // 名稱底下那一行：完整版是期間；精簡版只留最重要的一件事（失敗原因，其次是額度），期間（含重置時間）省略。
        val line: String?
        val lineColor: Int
        when {
            full -> {
                line = state.periodText
                lineColor = R.color.widget_text_secondary
            }
            state.isFailure -> {
                line = state.message
                lineColor = R.color.widget_warning
            }
            tier == WidgetTier.TWO_LINE && state.quotaText != null -> {
                line = state.quotaText
                lineColor = if (state.overQuota) R.color.widget_warning else R.color.widget_text_secondary
            }
            tier == WidgetTier.TWO_LINE -> {
                line = state.periodText
                lineColor = R.color.widget_text_secondary
            }
            else -> {
                line = null
                lineColor = R.color.widget_text_secondary
            }
        }
        views.setTextViewText(R.id.w_period, line.orEmpty())
        views.setTextColor(R.id.w_period, ctx.getColor(lineColor))
        sp(R.id.w_period, look.secondary)
        views.setViewVisibility(R.id.w_period, if (line == null) View.GONE else View.VISIBLE)
        views.setInt(R.id.w_period, "setMaxLines", if (tier == WidgetTier.LARGE) 2 else 1)

        if (!full || state.quotaText == null) {
            views.setViewVisibility(R.id.w_quota, View.GONE)
        } else {
            // 超出時換成警示色；每次都要設，RemoteViews 會重用既有的 view。
            val color = if (state.overQuota) R.color.widget_warning else R.color.widget_text
            views.setTextViewText(R.id.w_quota, state.quotaText)
            views.setTextColor(R.id.w_quota, ctx.getColor(color))
            sp(R.id.w_quota, look.quota)
            views.setViewVisibility(R.id.w_quota, View.VISIBLE)
        }

        if (!full || state.message == null) {
            views.setViewVisibility(R.id.w_message, View.GONE)
        } else {
            views.setTextViewText(R.id.w_message, state.message)
            views.setViewVisibility(R.id.w_message, View.VISIBLE)
        }

        // 標籤與底下那一列只在完整版以上出現。
        val footer = if (full) View.VISIBLE else View.GONE
        views.setViewVisibility(R.id.w_footer, footer)
        // 大尺寸不把標籤推到最底，整組內容垂直置中，免得中間一大塊空白。
        views.setViewVisibility(R.id.w_spacer, if (tier == WidgetTier.FULL) View.VISIBLE else View.GONE)
        val refreshOnTop = WidgetLayout.refreshOnTop(tier, if (width <= 0) Int.MAX_VALUE else width)
        views.setViewVisibility(R.id.w_refresh_top, if (refreshOnTop) View.VISIBLE else View.GONE)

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
                .putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, widgetId),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        views.setOnClickPendingIntent(R.id.w_refresh, refresh)
        views.setOnClickPendingIntent(R.id.w_refresh_top, refresh)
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
