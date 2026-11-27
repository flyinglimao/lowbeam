package com.flyinglimao.lowbeam.platform

import android.content.Context
import android.telephony.SubscriptionInfo
import android.telephony.SubscriptionManager
import com.flyinglimao.lowbeam.core.ShizukuState
import com.flyinglimao.lowbeam.core.SimCandidate
import com.flyinglimao.lowbeam.core.SimKey

data class SimInfo(
    val subscriptionId: Int,
    val slotIndex: Int,
    val displayName: String,
    val carrierName: String,
    /** 穩定識別（由 IMSI 雜湊而來）；需要 Shizuku，讀不到時為 null。 */
    val key: String?,
    /** [key] 為 null 時的原因。 */
    val keyError: String?,
) {
    fun toCandidate() = SimCandidate(subscriptionId, key)

    fun toMap(): Map<String, Any?> = mapOf(
        "subscriptionId" to subscriptionId,
        "slotIndex" to slotIndex,
        "displayName" to displayName,
        "carrierName" to carrierName,
        "key" to key,
        "keyError" to keyError,
    )
}

class SimProvider(
    private val context: Context,
    private val shizuku: ShizukuBridge,
) {
    /** 需要 READ_PHONE_STATE；沒有權限時回傳空清單。會阻塞（讀 IMSI），請在背景執行緒呼叫。 */
    fun listActive(): List<SimInfo> {
        val manager = context.getSystemService(SubscriptionManager::class.java) ?: return emptyList()
        val infos: List<SubscriptionInfo> = try {
            manager.activeSubscriptionInfoList ?: emptyList()
        } catch (_: SecurityException) {
            emptyList()
        }
        val shizukuReady = shizuku.state() == ShizukuState.READY
        return infos.sortedBy { it.simSlotIndex }.map { info ->
            var key: String? = null
            var keyError: String? = null
            if (shizukuReady) {
                val lookup = shizuku.subscriberId(info.subscriptionId)
                key = lookup.value?.let { SimKey.fromSubscriberId(it) }
                keyError = lookup.error
            } else {
                keyError = "Shizuku required"
            }
            val carrier = info.carrierName?.toString().orEmpty()
            val display = info.displayName?.toString().orEmpty()
            SimInfo(
                subscriptionId = info.subscriptionId,
                slotIndex = info.simSlotIndex,
                displayName = display.ifBlank { carrier.ifBlank { "SIM ${info.simSlotIndex + 1}" } },
                carrierName = carrier,
                key = key,
                keyError = keyError,
            )
        }
    }

    /** 目前插著的 SIM 的 MCC+MNC（手動輸入 IMSI 時用來粗略判斷是不是還插著同一家的卡）。 */
    fun activePlmns(): List<String> {
        val manager = context.getSystemService(SubscriptionManager::class.java) ?: return emptyList()
        val infos = try {
            manager.activeSubscriptionInfoList ?: emptyList()
        } catch (_: SecurityException) {
            emptyList()
        }
        return infos.flatMap { info ->
            if (android.os.Build.VERSION.SDK_INT >= 29) {
                listOf(info.mccString.orEmpty() + info.mncString.orEmpty())
            } else {
                @Suppress("DEPRECATION")
                val mcc = "%03d".format(info.mcc)
                @Suppress("DEPRECATION")
                val mnc = info.mnc
                // 舊版 API 的 mnc 是整數，看不出是 2 碼還是 3 碼，兩種都算。
                listOf(mcc + "%02d".format(mnc), mcc + "%03d".format(mnc))
            }
        }
    }
}
