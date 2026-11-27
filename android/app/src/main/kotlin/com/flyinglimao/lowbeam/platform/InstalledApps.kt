package com.flyinglimao.lowbeam.platform

import android.content.Context
import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.Canvas
import android.os.Build
import com.flyinglimao.lowbeam.core.InstalledPackage
import java.io.ByteArrayOutputStream

/** 已安裝應用的查詢（需要 QUERY_ALL_PACKAGES）。 */
class InstalledApps(private val context: Context) {

    private val pm: PackageManager get() = context.packageManager

    @Volatile
    private var cache: Pair<Long, List<InstalledPackage>>? = null

    private fun applications(): List<ApplicationInfo> =
        if (Build.VERSION.SDK_INT >= 33) {
            pm.getInstalledApplications(PackageManager.ApplicationInfoFlags.of(0))
        } else {
            @Suppress("DEPRECATION")
            pm.getInstalledApplications(0)
        }

    /** 不含名稱（label = packageName），很快；用來把 package name 解析成 UID。短時間內重複呼叫會用快取。 */
    fun listFast(): List<InstalledPackage> {
        val now = System.currentTimeMillis()
        cache?.let { (at, list) -> if (now - at < CACHE_MS) return list }
        val list = applications().map { InstalledPackage(it.packageName, it.packageName, it.uid) }
        cache = now to list
        return list
    }

    /** 含應用名稱（較慢，選擇應用畫面用）。 */
    fun listWithLabels(): List<InstalledPackage> =
        applications().map {
            val label = try {
                it.loadLabel(pm).toString().ifBlank { it.packageName }
            } catch (_: Throwable) {
                it.packageName
            }
            InstalledPackage(it.packageName, label, it.uid)
        }

    /** 圖示轉成 PNG。找不到應用或讀取失敗時回傳 null。 */
    fun iconPng(packageName: String, sizePx: Int): ByteArray? = try {
        val drawable = pm.getApplicationIcon(packageName)
        val size = sizePx.coerceIn(16, 256)
        val bitmap = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        drawable.setBounds(0, 0, size, size)
        drawable.draw(canvas)
        ByteArrayOutputStream().use { out ->
            bitmap.compress(Bitmap.CompressFormat.PNG, 100, out)
            out.toByteArray()
        }.also { bitmap.recycle() }
    } catch (_: Throwable) {
        null
    }

    private companion object {
        const val CACHE_MS = 5_000L
    }
}
