package com.flyinglimao.lowbeam.platform

import android.content.Context
import android.telephony.SubscriptionInfo
import android.telephony.SubscriptionManager
import com.flyinglimao.lowbeam.core.ShizukuState
import com.flyinglimao.lowbeam.core.SimCandidate

data class SimInfo(
    val subscriptionId: Int,
    val slotIndex: Int,
    val displayName: String,
    val carrierName: String,
    /** ICCID；一般 App 在 Android 10+ 讀不到，需要 Shizuku。 */
    val key: String?,
) {
    fun toCandidate() = SimCandidate(subscriptionId, key)

    fun toMap(): Map<String, Any?> = mapOf(
        "subscriptionId" to subscriptionId,
        "slotIndex" to slotIndex,
        "displayName" to displayName,
        "carrierName" to carrierName,
        "key" to key,
    )
}

class SimProvider(
    private val context: Context,
    private val shizuku: ShizukuBridge,
) {
    /** 需要 READ_PHONE_STATE；沒有權限時回傳空清單。會阻塞（讀 ICCID），請在背景執行緒呼叫。 */
    fun listActive(): List<SimInfo> {
        val manager = context.getSystemService(SubscriptionManager::class.java) ?: return emptyList()
        val infos: List<SubscriptionInfo> = try {
            manager.activeSubscriptionInfoList ?: emptyList()
        } catch (_: SecurityException) {
            emptyList()
        }
        val shizukuReady = shizuku.state() == ShizukuState.READY
        return infos.sortedBy { it.simSlotIndex }.map { info ->
            val direct = info.iccId?.takeIf { it.isNotBlank() }
            val key = direct ?: if (shizukuReady) shizuku.iccid(info.subscriptionId) else null
            val carrier = info.carrierName?.toString().orEmpty()
            val display = info.displayName?.toString().orEmpty()
            SimInfo(
                subscriptionId = info.subscriptionId,
                slotIndex = info.simSlotIndex,
                displayName = display.ifBlank { carrier.ifBlank { "SIM ${info.simSlotIndex + 1}" } },
                carrierName = carrier,
                key = key,
            )
        }
    }
}
