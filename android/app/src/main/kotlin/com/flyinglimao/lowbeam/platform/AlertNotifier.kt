package com.flyinglimao.lowbeam.platform

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import com.flyinglimao.lowbeam.MainActivity
import com.flyinglimao.lowbeam.R
import com.flyinglimao.lowbeam.core.Formatting
import com.flyinglimao.lowbeam.core.QuotaAlert
import com.flyinglimao.lowbeam.core.WatchConfigModel

/** 額度提醒的通知。每組設定一則（以設定 id 當 tag），內容更新時蓋掉舊的。 */
object AlertNotifier {
    const val CHANNEL_ID = "quota_alert"
    const val QUIET_CHANNEL_ID = "quota_alert_quiet"
    private const val NOTIFICATION_ID = 1
    private const val REQUEST_OPEN = 1
    private const val REQUEST_DELETE = 2

    private fun manager(ctx: Context) = ctx.getSystemService(NotificationManager::class.java)

    /** Android 13 起要有「通知」權限；使用者也可能在系統設定整個關掉。 */
    fun canPost(ctx: Context): Boolean = manager(ctx).areNotificationsEnabled()

    private fun ensureChannel(ctx: Context) {
        // 重複建立同一個 channel 只會更新名稱與說明（語言改變後跟著換），不會動到使用者的設定。
        val channel = NotificationChannel(
            CHANNEL_ID,
            ctx.getString(R.string.alert_channel_name),
            NotificationManager.IMPORTANCE_DEFAULT,
        ).apply { description = ctx.getString(R.string.alert_channel_description) }
        manager(ctx).createNotificationChannel(channel)
        // 通知已經被滑掉又要補回來時用：setOnlyAlertOnce 只對「還顯示著」的通知有效，補發會被當成新通知而出聲。
        manager(ctx).createNotificationChannel(
            NotificationChannel(
                QUIET_CHANNEL_ID,
                ctx.getString(R.string.alert_channel_quiet_name),
                NotificationManager.IMPORTANCE_LOW,
            ),
        )
    }

    /** 這則通知目前所在的頻道；沒有顯示著就是 null。 */
    private fun showingChannel(ctx: Context, configId: String): String? =
        manager(ctx).activeNotifications.firstOrNull { it.id == NOTIFICATION_ID && it.tag == configId }?.notification?.channelId

    /**
     * 顯示或更新通知。[sound] 為 false 時只是靜默更新（不再出聲、不再跳出來）。
     * [persistent] 時是 ongoing 通知：Android 13 以前滑不掉；14 起使用者可以滑掉，
     * 這時 [deleteIntent] 會立刻通知 App 補回來。
     */
    fun show(
        ctx: Context,
        config: WatchConfigModel,
        used: Long,
        quota: Long,
        unitBase: Int,
        sound: Boolean,
        persistent: Boolean,
    ) {
        ensureChannel(ctx)
        // 要出聲就用一般頻道；靜音更新沿用目前的頻道（不來回切換），已經不在了就用靜音頻道補發。
        val channelId = if (sound) CHANNEL_ID else showingChannel(ctx, config.id) ?: QUIET_CHANNEL_ID
        val name = config.name.ifEmpty { ctx.getString(R.string.widget_unnamed) }
        val title = ctx.getString(R.string.alert_title, name, QuotaAlert.usedPercent(used, quota))
        val text = ctx.getString(
            if (used > quota) R.string.alert_text_over else R.string.alert_text_left,
            Formatting.formatBytes(used, unitBase),
            Formatting.formatBytes(quota, unitBase),
            Formatting.formatBytes(Math.abs(quota - used), unitBase),
        )
        val open = PendingIntent.getActivity(
            ctx,
            REQUEST_OPEN,
            Intent(ctx, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        val builder = Notification.Builder(ctx, channelId)
            .setSmallIcon(R.drawable.ic_stat_quota)
            .setContentTitle(title)
            .setContentText(text)
            .setStyle(Notification.BigTextStyle().bigText(text))
            .setCategory(Notification.CATEGORY_STATUS)
            .setContentIntent(open)
            .setOnlyAlertOnce(!sound)
            .setShowWhen(false)
            .setOngoing(persistent)
            .setAutoCancel(!persistent)
        if (persistent) {
            builder.setDeleteIntent(
                PendingIntent.getBroadcast(
                    ctx,
                    REQUEST_DELETE,
                    Intent(ctx, AlertDeleteReceiver::class.java),
                    PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
                ),
            )
        }
        manager(ctx).notify(config.id, NOTIFICATION_ID, builder.build())
    }

    fun cancel(ctx: Context, configId: String) {
        manager(ctx).cancel(configId, NOTIFICATION_ID)
    }
}
