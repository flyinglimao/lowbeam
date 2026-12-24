package com.flyinglimao.lowbeam.widget

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import com.flyinglimao.lowbeam.R
import com.flyinglimao.lowbeam.core.WidgetModel
import com.flyinglimao.lowbeam.core.WidgetStrings
import com.flyinglimao.lowbeam.platform.AlertChecker
import com.flyinglimao.lowbeam.platform.AppLanguage
import com.flyinglimao.lowbeam.platform.ConfigUsage
import java.time.Instant
import java.time.ZoneId
import java.util.concurrent.Executors

/**
 * 桌面 widget：一個 widget 顯示一組觀察設定的合計用量。
 * 更新時機：App 重新整理、定期工作（每 15 分鐘，見 AlertScheduler）、系統的 updatePeriodMillis（30 分鐘，備援）、點 widget 上的重新整理。
 */
open class UsageWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(context: Context, manager: AppWidgetManager, appWidgetIds: IntArray) {
        val pending = goAsync()
        refresh(context, appWidgetIds) { pending.finish() }
    }

    // 桌面上有了第一個／少了最後一個 widget：重新決定要不要排定期工作。
    override fun onEnabled(context: Context) = AlertChecker.checkAsync(context)
    override fun onDisabled(context: Context) = AlertChecker.checkAsync(context)

    /** 使用者調整大小：依新的大小重畫（精簡或完整的內容會跟著換）。 */
    override fun onAppWidgetOptionsChanged(context: Context, manager: AppWidgetManager, appWidgetId: Int, newOptions: android.os.Bundle) {
        refresh(context, intArrayOf(appWidgetId))
    }

    override fun onDeleted(context: Context, appWidgetIds: IntArray) {
        WidgetStore.unbind(context, appWidgetIds)
    }

    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == ACTION_REFRESH) {
            val id = intent.getIntExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, AppWidgetManager.INVALID_APPWIDGET_ID)
            if (id != AppWidgetManager.INVALID_APPWIDGET_ID) {
                val pending = goAsync()
                refresh(context, intArrayOf(id)) { pending.finish() }
            }
            return
        }
        super.onReceive(context, intent)
    }

    companion object {
        const val ACTION_REFRESH = "com.flyinglimao.lowbeam.widget.REFRESH"

        private val executor = Executors.newSingleThreadExecutor()

        /** App 重新整理後呼叫：更新桌面上所有的 widget。 */
        fun requestUpdateAll(context: Context, done: (() -> Unit)? = null) {
            val ids = widgetIds(context)
            if (ids.isNotEmpty()) refresh(context, ids, done) else done?.invoke()
        }

        fun widgetIds(context: Context): IntArray {
            val manager = AppWidgetManager.getInstance(context)
            return listOf(UsageWidgetProvider::class.java, UsageWidgetTallProvider::class.java)
                .flatMap { manager.getAppWidgetIds(ComponentName(context, it)).toList() }
                .toIntArray()
        }

        fun refresh(context: Context, ids: IntArray, done: (() -> Unit)? = null) {
            val app = AppLanguage.wrap(context.applicationContext)
            executor.execute {
                try {
                    val manager = AppWidgetManager.getInstance(app)
                    for (id in ids) {
                        val views = try {
                            build(app, id)
                        } catch (t: Throwable) {
                            WidgetRenderer.missing(app, id, app.getString(R.string.widget_update_failed))
                        }
                        manager.updateAppWidget(id, views)
                    }
                } finally {
                    done?.invoke()
                }
            }
        }

        private fun build(ctx: Context, widgetId: Int): android.widget.RemoteViews {
            val configId = WidgetStore.boundConfigId(ctx, widgetId)
                ?: return WidgetRenderer.missing(ctx, widgetId, ctx.getString(R.string.widget_not_bound))
            val config = WidgetStore.configs(ctx).firstOrNull { it.id == configId }
                ?: return WidgetRenderer.missing(ctx, widgetId, ctx.getString(R.string.widget_config_deleted))
            val savedSims = WidgetStore.savedSims(ctx)
            val now = Instant.now()
            val deviceZone = ZoneId.systemDefault()
            val outcome = ConfigUsage.query(ctx, config, savedSims, now, deviceZone)
            val strings = WidgetStrings { id, args -> ctx.getString(id, *args) }
            val state = WidgetModel.build(config, savedSims, WidgetStore.unitBase(ctx), now, deviceZone, outcome, strings, WidgetStore.display(ctx, widgetId), WidgetStore.quotaLine(ctx, widgetId))
            return WidgetRenderer.render(ctx, widgetId, state, WidgetStore.options(ctx, widgetId), WidgetStore.look(ctx, widgetId))
        }
    }
}
