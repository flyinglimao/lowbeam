package com.flyinglimao.lowbeam.widget

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.content.res.Configuration
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Paint
import android.graphics.RectF
import android.text.format.DateFormat
import android.util.TypedValue
import android.view.View
import android.widget.RemoteViews
import com.flyinglimao.lowbeam.MainActivity
import com.flyinglimao.lowbeam.R
import com.flyinglimao.lowbeam.core.ChipKind
import com.flyinglimao.lowbeam.core.WidgetLayout
import com.flyinglimao.lowbeam.core.WidgetOptions
import com.flyinglimao.lowbeam.core.WidgetShape
import com.flyinglimao.lowbeam.core.WidgetState
import com.flyinglimao.lowbeam.core.WidgetTier
import java.util.Date
import kotlin.math.roundToInt

/**
 * 把 [WidgetState] 畫到 RemoteViews 上。三種版面：
 * 橫式（兩列以上）、精簡（一到兩列高）、直式（窄而高）。進度環與進度條用 Bitmap 畫，
 * 因為 RemoteViews 不能在執行時改 view 的大小或畫圓弧。
 */
object WidgetRenderer {

    private val chipSlots = listOf(R.id.w_chip_sim, R.id.w_chip_roaming, R.id.w_chip_tether, R.id.w_chip_n1, R.id.w_chip_n2)

    /** 桌面回報的大小（dp）；不知道就是 0。 */
    private class Size(val width: Int, val height: Int)

    private fun size(ctx: Context, widgetId: Int): Size {
        val options = AppWidgetManager.getInstance(ctx).getAppWidgetOptions(widgetId)
        // 桌面回報的是直向與橫向兩種大小：直向用「最小寬、最大高」，橫向相反。
        val landscape = ctx.resources.configuration.orientation == Configuration.ORIENTATION_LANDSCAPE
        val width = options.getInt(if (landscape) AppWidgetManager.OPTION_APPWIDGET_MAX_WIDTH else AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, 0)
        val height = options.getInt(if (landscape) AppWidgetManager.OPTION_APPWIDGET_MIN_HEIGHT else AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT, 0)
        return Size(width, height)
    }

    fun render(ctx: Context, widgetId: Int, state: WidgetState, options: WidgetOptions = WidgetOptions()): RemoteViews {
        val size = size(ctx, widgetId)
        val tier = WidgetLayout.tier(size.height)
        val views = when {
            WidgetLayout.shape(size.width, size.height) == WidgetShape.TALL -> tall(ctx, state, size, options)
            tier < WidgetTier.FULL -> compact(ctx, state, size, tier, options)
            else -> wide(ctx, state, size, options)
        }
        views.setOnClickPendingIntent(R.id.w_root, openApp(ctx))
        views.setOnClickPendingIntent(R.id.w_refresh, refreshIntent(ctx, widgetId))
        return views
    }

    // ---- 三種版面 ----

    private fun wide(ctx: Context, state: WidgetState, size: Size, options: WidgetOptions): RemoteViews {
        val items = options.items
        val views = RemoteViews(ctx.packageName, R.layout.widget_usage)
        val large = WidgetLayout.tier(size.height) == WidgetTier.LARGE
        val pad = if (large) 16 else 14
        views.setViewPadding(R.id.w_root, dp(ctx, pad), dp(ctx, pad), dp(ctx, pad), dp(ctx, pad - 4))
        views.setTextViewText(R.id.w_name, state.name)
        bindText(views, R.id.w_period, if (items.period) state.periodText else null)
        // 高度夠就讓期間與額度各佔兩行，免得被截掉。
        val roomy = size.height >= 170
        views.setInt(R.id.w_period, "setMaxLines", if (roomy) 2 else 1)
        views.setInt(R.id.w_quota, "setMaxLines", if (roomy) 2 else 1)
        bindTotal(views, R.id.w_total, R.id.w_total_warn, state)
        bindPair(views, R.id.w_quota, R.id.w_quota_warn, state.quotaText.takeIf { items.quota }, state.overQuota)
        // 失敗原因或附註放在大數字上面，一次只會有一個。
        bindText(views, R.id.w_message, state.message)

        val progress = state.progress
        if (progress == null) {
            views.setViewVisibility(R.id.w_ring_box, View.GONE)
        } else {
            // 環的大小隨高度：兩列約 70dp，很高時最大到 112dp。
            val diameter = (size.height - 76).coerceIn(56, 112).let { if (size.height <= 0) 70 else it }
            views.setViewVisibility(R.id.w_ring_box, View.VISIBLE)
            views.setImageViewBitmap(R.id.w_ring, ring(ctx, diameter, progress, state.overQuota))
            views.setTextViewText(R.id.w_ring_text, percent(progress))
            views.setTextViewTextSize(R.id.w_ring_text, TypedValue.COMPLEX_UNIT_SP, if (diameter >= 90) 18f else 15f)
        }
        bindChips(views, state)
        // INVISIBLE 而不是 GONE：標籤這一塊在底列負責把更新時間與重新整理鈕推到右邊（weight）。
        views.setViewVisibility(R.id.w_chips, if (items.chips) View.VISIBLE else View.INVISIBLE)
        bindUpdated(ctx, views, state, show = items.updated)
        return views
    }

    private fun compact(ctx: Context, state: WidgetState, size: Size, tier: WidgetTier, options: WidgetOptions): RemoteViews {
        val items = options.items
        val views = RemoteViews(ctx.packageName, R.layout.widget_usage_compact)
        val row = tier == WidgetTier.ROW
        views.setViewPadding(R.id.w_root, dp(ctx, 16), dp(ctx, if (row) 6 else 10), dp(ctx, 10), dp(ctx, if (row) 6 else 10))
        views.setTextViewText(R.id.w_name, state.name)
        bindTotal(views, R.id.w_total, R.id.w_total_warn, state)
        listOf(R.id.w_total, R.id.w_total_warn).forEach { views.setTextViewTextSize(it, TypedValue.COMPLEX_UNIT_SP, if (row) 18f else 20f) }

        // 名稱底下那一行只留最重要的一件事：失敗原因，其次是額度，再其次是期間；最矮的一列都省略。
        val (line, warn) = when {
            row -> null to false
            state.isFailure -> state.message to true
            items.quota && state.quotaText != null -> state.quotaText to state.overQuota
            items.period -> state.periodText to false
            else -> null to false
        }
        bindPair(views, R.id.w_period, R.id.w_period_warn, line, warn)
        if (row) views.setViewVisibility(R.id.w_updated, View.GONE) else bindUpdated(ctx, views, state, show = items.updated)

        val progress = state.progress
        val barWidthDp = (if (size.width > 0) size.width else 250) - 26
        if (progress == null || row) {
            views.setViewVisibility(R.id.w_bar, View.GONE)
        } else {
            views.setViewVisibility(R.id.w_bar, View.VISIBLE)
            views.setImageViewBitmap(R.id.w_bar, bar(ctx, barWidthDp, 5, progress, state.overQuota))
        }
        val refresh = WidgetLayout.compactRefresh(if (size.width <= 0) Int.MAX_VALUE else size.width)
        views.setViewVisibility(R.id.w_refresh, if (refresh) View.VISIBLE else View.GONE)
        return views
    }

    private fun tall(ctx: Context, state: WidgetState, size: Size, options: WidgetOptions): RemoteViews {
        val items = options.items
        val forced = options.forced
        val views = RemoteViews(ctx.packageName, R.layout.widget_usage_tall)
        val showQuota = items.quota && (forced || WidgetLayout.tallShowsQuota(size.height))
        val showChips = items.chips && (forced || WidgetLayout.tallShowsChips(size.height))
        views.setViewPadding(R.id.w_root, dp(ctx, 14), dp(ctx, 12), dp(ctx, 12), dp(ctx, 8))
        views.setTextViewText(R.id.w_name, state.name)
        bindText(views, R.id.w_period, if (items.period && (forced || WidgetLayout.tallShowsPeriod(size.width, size.height))) state.periodText else null)
        views.setInt(R.id.w_period, "setMaxLines", if (showChips) 2 else 1)

        val progress = state.progress
        val failed = state.total == null
        if (progress != null && !failed) {
            // 環的直徑：受寬度和剩下的高度限制。
            val widthDp = if (size.width > 0) size.width else 150
            val heightDp = if (size.height > 0) size.height else 222
            val reserved = 22 + 33 + 32 + 8 + (if (showQuota) 24 else 0) + (if (showChips) 28 else 0)
            val diameter = minOf(widthDp - 26, heightDp - reserved).coerceIn(56, 130)
            views.setViewVisibility(R.id.w_ring_box, View.VISIBLE)
            views.setImageViewBitmap(R.id.w_ring, ring(ctx, diameter, progress, state.overQuota))
            bindPair(views, R.id.w_ring_total, R.id.w_ring_total_warn, state.total, state.overQuota)
            // 環裡能放的寬度約直徑的 0.6；字依字數縮小，最大 22sp。
            val chars = (state.total?.length ?: 1).coerceAtLeast(3)
            val totalSize = minOf(22f, diameter * 0.6f / (chars * 0.62f)).coerceAtLeast(9f)
            listOf(R.id.w_ring_total, R.id.w_ring_total_warn).forEach { views.setTextViewTextSize(it, TypedValue.COMPLEX_UNIT_SP, totalSize) }
            views.setTextViewText(R.id.w_ring_text, percent(progress))
            bindPair(views, R.id.w_total, R.id.w_total_warn, null, false)
        } else {
            views.setViewVisibility(R.id.w_ring_box, View.GONE)
            bindTotal(views, R.id.w_total, R.id.w_total_warn, state)
        }
        bindText(views, R.id.w_message, state.message)
        // 沒設額度時，這一行也當作「大數字是什麼」的提示，所以不依高度省略。
        val quota = (if (showQuota || (progress == null && items.quota)) state.quotaText else null)?.let(::keepUnits)
        bindPair(views, R.id.w_quota, R.id.w_quota_warn, quota, state.overQuota)
        bindChips(views, state)
        views.setViewVisibility(R.id.w_chips, if (showChips) View.VISIBLE else View.GONE)
        bindUpdated(ctx, views, state, timeOnly = WidgetLayout.tallNarrow(size.width), show = items.updated)
        return views
    }

    // ---- 共用的小零件 ----

    private fun dp(ctx: Context, v: Int) = (v * ctx.resources.displayMetrics.density).toInt()

    /** 數字和單位之間不換行，窄的時候才會斷在「剩 194 MB ／ 500 MB」而不是把單位單獨丟到下一行。 */
    private fun keepUnits(text: String) = text.replace(Regex("(\\d) (?=[KMGT]?i?B\\b)"), "$1\u00A0")

    private fun percent(progress: Float) = "${(progress * 100).roundToInt()}%"

    private fun bindText(views: RemoteViews, id: Int, text: String?) {
        views.setViewVisibility(id, if (text == null) View.GONE else View.VISIBLE)
        if (text != null) views.setTextViewText(id, text)
    }

    /**
     * 一般與警示色各用一個 TextView，依狀況顯示其中一個。顏色寫在 layout 裡，由桌面依深淺色解析；
     * 用 setTextColor 的話顏色會在更新那一刻定下來，系統切換深淺色時不會跟著換。
     */
    private fun bindPair(views: RemoteViews, normal: Int, warn: Int, text: String?, isWarn: Boolean) {
        views.setViewVisibility(normal, if (text != null && !isWarn) View.VISIBLE else View.GONE)
        views.setViewVisibility(warn, if (text != null && isWarn) View.VISIBLE else View.GONE)
        if (text != null) {
            views.setTextViewText(normal, text)
            views.setTextViewText(warn, text)
        }
    }

    /** 大數字：超出額度用警示色；查不到時整個藏起來。 */
    private fun bindTotal(views: RemoteViews, normal: Int, warn: Int, state: WidgetState) =
        bindPair(views, normal, warn, state.total, state.overQuota || state.warnTotal)

    /** timeOnly：太窄放不下「更新」字樣時只顯示時間，旁邊的重新整理鈕已經說明它是更新時間。 */
    private fun bindUpdated(ctx: Context, views: RemoteViews, state: WidgetState, timeOnly: Boolean = false, show: Boolean = true) {
        val at = state.updatedAt.takeIf { show }
        views.setViewVisibility(R.id.w_updated, if (at == null) View.GONE else View.VISIBLE)
        if (at != null) {
            val time = DateFormat.getTimeFormat(ctx).format(Date.from(at))
            views.setTextViewText(R.id.w_updated, if (timeOnly) time else ctx.getString(R.string.widget_updated_at, time))
        }
    }

    /** 每種標籤有固定樣式的欄位：SIM、漫遊、熱點分享各一個，其他（灰）最多兩個。 */
    private fun bindChips(views: RemoteViews, state: WidgetState) {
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
    }

    private fun accent(ctx: Context, over: Boolean) = ctx.getColor(if (over) R.color.widget_ring_warn else R.color.widget_ring_accent)

    /** 進度環：底圈加一段圓弧；超出額度整圈變警示色。 */
    private fun ring(ctx: Context, diameterDp: Int, progress: Float, over: Boolean): Bitmap {
        val density = ctx.resources.displayMetrics.density
        val px = (diameterDp * density).roundToInt()
        val stroke = diameterDp * 0.13f * density
        val bitmap = Bitmap.createBitmap(px, px, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        val paint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            style = Paint.Style.STROKE
            strokeWidth = stroke
            strokeCap = Paint.Cap.ROUND
        }
        val inset = stroke / 2
        val box = RectF(inset, inset, px - inset, px - inset)
        paint.color = if (over) accent(ctx, true) else ctx.getColor(R.color.widget_ring_track)
        canvas.drawOval(box, paint)
        if (!over && progress > 0f) {
            paint.color = accent(ctx, false)
            canvas.drawArc(box, -90f, 360f * progress.coerceAtMost(1f), false, paint)
        }
        return bitmap
    }

    /** 進度條：底色加一段填色；寬度用 widget 目前的寬度，才不會被拉伸變形。 */
    private fun bar(ctx: Context, widthDp: Int, heightDp: Int, progress: Float, over: Boolean): Bitmap {
        val density = ctx.resources.displayMetrics.density
        val w = (widthDp * density).roundToInt().coerceAtLeast(1)
        val h = (heightDp * density).roundToInt().coerceAtLeast(1)
        val bitmap = Bitmap.createBitmap(w, h, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        val paint = Paint(Paint.ANTI_ALIAS_FLAG)
        val r = h / 2f
        paint.color = ctx.getColor(R.color.widget_ring_track)
        canvas.drawRoundRect(RectF(0f, 0f, w.toFloat(), h.toFloat()), r, r, paint)
        if (progress > 0f) {
            paint.color = accent(ctx, over)
            val fill = (w * progress.coerceAtMost(1f)).coerceAtLeast(h.toFloat())
            canvas.drawRoundRect(RectF(0f, 0f, fill, h.toFloat()), r, r, paint)
        }
        return bitmap
    }

    // 點 widget 開啟 App；點重新整理圖示只更新這一個 widget。
    private fun openApp(ctx: Context) = PendingIntent.getActivity(
        ctx, 0, Intent(ctx, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
        PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
    )

    private fun refreshIntent(ctx: Context, widgetId: Int) = PendingIntent.getBroadcast(
        ctx, widgetId,
        Intent(ctx, UsageWidgetProvider::class.java)
            .setAction(UsageWidgetProvider.ACTION_REFRESH)
            .putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, widgetId),
        PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
    )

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
