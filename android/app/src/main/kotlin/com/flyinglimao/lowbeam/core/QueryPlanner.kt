package com.flyinglimao.lowbeam.core

enum class ShizukuState(val wire: String) {
    NOT_INSTALLED("notInstalled"),
    NOT_RUNNING("notRunning"),
    NO_PERMISSION("noPermission"),
    READY("ready"),
}

/** 查詢失敗的原因；wire 值會原樣傳給 Dart。 */
enum class UsageError(val wire: String) {
    USAGE_ACCESS("usage_access"),
    PHONE_PERMISSION("phone_permission"),
    SHIZUKU_REQUIRED("shizuku_required"),
    SIM_MISSING("sim_missing"),
    SIM_ID_UNAVAILABLE("sim_id_unavailable"),
    QUERY_FAILED("query_failed"),
}

sealed interface SimRequest {
    /** 全部 SIM：subscriberId 傳 null。 */
    data object All : SimRequest

    /**
     * 指定 SIM，key 見 [SimKey]。
     * [imsi] 不為 null 代表使用者手動輸入了 IMSI，查詢直接用它，不需要 Shizuku。
     */
    data class Specific(val key: String, val imsi: String? = null) : SimRequest
}

/** 一張目前插著的 SIM；key 見 [SimKey]（讀不到時為 null）。 */
data class SimCandidate(val subscriptionId: Int, val key: String?)

object QueryPlanner {

    /**
     * 查詢前的條件檢查，回傳第一個沒滿足的條件，全部通過時回傳 null。
     *
     * 重點：指定 SIM 但 Shizuku 沒準備好時一定要回報 [UsageError.SHIZUKU_REQUIRED]，
     * 不可以退回「全部 SIM」把別張卡（或總和）的數字當成這張卡的。
     */
    fun checkPrerequisites(
        usageAccess: Boolean,
        phoneState: Boolean,
        sim: SimRequest,
        shizuku: ShizukuState,
    ): UsageError? = when {
        !usageAccess -> UsageError.USAGE_ACCESS
        // 電話權限只有「從插著的 SIM 挑一張」才需要；全部 SIM、Wi-Fi、手動輸入 IMSI 都用不到。
        !phoneState && sim is SimRequest.Specific && sim.imsi == null -> UsageError.PHONE_PERMISSION
        sim is SimRequest.Specific && sim.imsi == null && shizuku != ShizukuState.READY ->
            UsageError.SHIZUKU_REQUIRED
        else -> null
    }

    /** 在目前插著的 SIM 中找出儲存的那一張；找不到回傳 null（呼叫端要回報 SIM_MISSING）。 */
    fun findSim(storedKey: String, candidates: List<SimCandidate>): SimCandidate? {
        val wanted = storedKey.trim()
        if (wanted.isEmpty()) return null
        return candidates.firstOrNull { it.key?.trim() == wanted }
    }

    /**
     * 手動輸入 IMSI 時的簡易「換卡偵測」：沒辦法知道 IMSI 屬於哪個插槽，
     * 只能比對 IMSI 開頭的 MCC+MNC 與目前插著的 SIM。完全對不上時回傳 true。
     * 目前沒有任何 SIM 資訊時（沒權限或沒插卡）不下判斷。
     */
    fun carrierMismatch(imsi: String, activePlmns: List<String>): Boolean {
        val plmns = activePlmns.filter { it.isNotBlank() }
        return plmns.isNotEmpty() && plmns.none { imsi.startsWith(it) }
    }
}
