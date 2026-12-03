package com.flyinglimao.lowbeam.widget

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import com.flyinglimao.lowbeam.R
import com.flyinglimao.lowbeam.core.WidgetModel
import com.flyinglimao.lowbeam.core.WidgetStrings
import com.flyinglimao.lowbeam.platform.AppLanguage
import com.flyinglimao.lowbeam.platform.ConfigUsage
import java.time.Instant
import java.time.ZoneId
import java.util.concurrent.Executors

/**
 * 桌面 widget：一個 widget 顯示一組觀察設定的合計用量。
 * 系統每 30 分鐘（updatePeriodMillis 的下限）會叫它更新一次，App 重新整理時也會順便更新。
 */
class UsageWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(context: Context, manager: AppWidgetManager, appWidgetIds: IntArray) {
        refresh(context, appWidgetIds, goAsync())
    }

    /** 使用者調整大小：依新的大小重畫（精簡或完整的內容會跟著換）。 */
    override fun onAppWidgetOptionsChanged(context: Context, manager: AppWidgetManager, appWidgetId: Int, newOptions: android.os.Bundle) {
        refresh(context, intArrayOf(appWidgetId), null)
    }

    override fun onDeleted(context: Context, appWidgetIds: IntArray) {
        WidgetStore.unbind(context, appWidgetIds)
    }

    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == ACTION_REFRESH) {
            val id = intent.getIntExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, AppWidgetManager.INVALID_APPWIDGET_ID)
            if (id != AppWidgetManager.INVALID_APPWIDGET_ID) refresh(context, intArrayOf(id), goAsync())
            return
        }
        super.onReceive(context, intent)
    }

    companion object {
        const val ACTION_REFRESH = "com.flyinglimao.lowbeam.widget.REFRESH"

        private val executor = Executors.newSingleThreadExecutor()

        /** App 重新整理後呼叫：更新桌面上所有的 widget。 */
        fun requestUpdateAll(context: Context) {
            val manager = AppWidgetManager.getInstance(context)
            val ids = manager.getAppWidgetIds(ComponentName(context, UsageWidgetProvider::class.java))
            if (ids.isNotEmpty()) refresh(context, ids, null)
        }

        fun refresh(context: Context, ids: IntArray, pending: android.content.BroadcastReceiver.PendingResult?) {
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
                    pending?.finish()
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
            val state = WidgetModel.build(config, savedSims, WidgetStore.unitBase(ctx), now, deviceZone, outcome, strings, WidgetStore.display(ctx, widgetId))
            return WidgetRenderer.render(ctx, widgetId, state)
        }
    }
}
