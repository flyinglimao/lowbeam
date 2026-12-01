package com.flyinglimao.lowbeam.platform

import android.content.Context
import com.flyinglimao.lowbeam.core.AlertMemory

/**
 * 額度提醒的紀錄：每組設定上次提醒了什麼。存在原生端自己的檔案，
 * 因為檢查是在 App 沒開的時候由系統排程執行的。
 */
class AlertState(ctx: Context) {
    private val prefs = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    fun memory(configId: String) = AlertMemory(
        key = prefs.getString(KEY_PREFIX + configId, null),
        threshold = if (prefs.contains(THRESHOLD_PREFIX + configId)) prefs.getInt(THRESHOLD_PREFIX + configId, 0) else null,
        persistentShown = prefs.getBoolean(PERSISTENT_PREFIX + configId, false),
    )

    fun remember(configId: String, key: String, threshold: Int, persistent: Boolean) {
        prefs.edit()
            .putString(KEY_PREFIX + configId, key)
            .putInt(THRESHOLD_PREFIX + configId, threshold)
            .putBoolean(PERSISTENT_PREFIX + configId, persistent)
            .apply()
    }

    fun forget(configId: String) {
        prefs.edit()
            .remove(KEY_PREFIX + configId)
            .remove(THRESHOLD_PREFIX + configId)
            .remove(PERSISTENT_PREFIX + configId)
            .apply()
    }

    /** 有紀錄的設定 id（含已經被刪掉或關閉提醒的，清理通知用）。 */
    fun knownIds(): Set<String> = prefs.all.keys
        .filter { it.startsWith(KEY_PREFIX) || it.startsWith(THRESHOLD_PREFIX) || it.startsWith(PERSISTENT_PREFIX) }
        .map { it.substring(KEY_PREFIX.length) }
        .toSet()

    private companion object {
        const val PREFS = "lowbeam_alert_state"
        const val KEY_PREFIX = "k:"
        const val THRESHOLD_PREFIX = "t:"
        const val PERSISTENT_PREFIX = "p:"
    }
}
