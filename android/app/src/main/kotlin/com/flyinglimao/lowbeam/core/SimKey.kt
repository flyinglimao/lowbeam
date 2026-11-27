package com.flyinglimao.lowbeam.core

import java.security.MessageDigest

/**
 * 「指定 SIM」儲存用的穩定識別。
 *
 * 由 IMSI（subscriberId）計算出雜湊：同一張卡永遠得到同一個值，換卡會不同，
 * 而且設定檔裡不會留下 IMSI 原值。IMSI 本來就是查詢時一定要取得的資料，
 * 用它當識別就不需要再多讀一次別的欄位（例如 ICCID）。
 */
object SimKey {
    private const val PREFIX = "imsi-sha256:"

    fun fromSubscriberId(subscriberId: String): String {
        val digest = MessageDigest.getInstance("SHA-256")
            .digest(subscriberId.trim().toByteArray(Charsets.UTF_8))
        val hex = digest.joinToString("") { "%02x".format(it) }
        return PREFIX + hex.take(32)
    }
}
