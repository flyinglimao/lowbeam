package com.flyinglimao.lowbeam.core

/** 已安裝的一個 package。 */
data class InstalledPackage(
    val packageName: String,
    val label: String,
    val uid: Int,
)

/** 共用同一個 UID 的 package 合併成一組（NetworkStats 只認 UID）。 */
data class AppGroup(
    val uid: Int,
    val packages: List<InstalledPackage>,
) {
    val label: String get() = packages.map { it.label }.distinct().joinToString(" / ")
}

object AppGrouping {

    /**
     * 依 UID 合併。UID 屬於「系統服務」（appId < 10000）的 package 不單獨列出，
     * 它們的流量在 [TrafficAggregator.breakdown] 裡合併成「系統服務」一項。
     */
    fun groupByUid(installed: List<InstalledPackage>): List<AppGroup> =
        installed
            .filter { classifyUid(it.uid) == UidKind.APP }
            .groupBy { it.uid }
            .map { (uid, pkgs) -> AppGroup(uid, pkgs.sortedBy { it.packageName }) }
            .sortedBy { it.uid }

    /**
     * 把使用者勾選的 package name 解析成 UID 集合。
     * 已經不在手機上的 package 查不到 UID，會被略過
     * （它們的流量會落在「已移除的應用」那一項）。
     * 與其他 package 共用 UID 時，整個 UID 的流量都會被計入。
     */
    fun resolveUids(
        selectedPackages: Collection<String>,
        installed: List<InstalledPackage>,
    ): Set<Int> {
        if (selectedPackages.isEmpty()) return emptySet()
        val wanted = selectedPackages.toHashSet()
        return installed.asSequence()
            .filter { it.packageName in wanted }
            .map { it.uid }
            .toSet()
    }
}
