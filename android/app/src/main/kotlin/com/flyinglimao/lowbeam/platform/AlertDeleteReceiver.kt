package com.flyinglimao.lowbeam.platform

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/**
 * 使用者把「消不掉」的通知滑掉了（Android 14 起可以）：立刻重新檢查，
 * 用量還在門檻以上就把它補回來。App 自己取消通知不會走到這裡。
 */
class AlertDeleteReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val pending = goAsync()
        AlertChecker.checkAsync(context.applicationContext) { pending.finish() }
    }
}
