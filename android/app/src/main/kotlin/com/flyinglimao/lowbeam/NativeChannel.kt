package com.flyinglimao.lowbeam

import android.Manifest
import android.app.Activity
import android.content.pm.PackageManager
import android.os.Build
import android.os.Handler
import android.os.Looper
import com.flyinglimao.lowbeam.core.RoamingFilter
import com.flyinglimao.lowbeam.core.SimRequest
import com.flyinglimao.lowbeam.platform.AppLanguage
import com.flyinglimao.lowbeam.platform.AlertChecker
import com.flyinglimao.lowbeam.platform.AlertNotifier
import com.flyinglimao.lowbeam.platform.AppUsageRequest
import com.flyinglimao.lowbeam.platform.InstalledApps
import com.flyinglimao.lowbeam.platform.Permissions
import com.flyinglimao.lowbeam.platform.ShizukuBridge
import com.flyinglimao.lowbeam.platform.SimProvider
import com.flyinglimao.lowbeam.platform.SourceSpec
import com.flyinglimao.lowbeam.platform.UsageRequest
import com.flyinglimao.lowbeam.platform.UsageService
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

/** Dart ↔ Kotlin 的 MethodChannel。重工作都丟到背景執行緒，結果再切回主執行緒回傳。 */
class NativeChannel(
    private val activity: Activity,
    messenger: BinaryMessenger,
) : MethodChannel.MethodCallHandler {

    private val permissions = Permissions(activity)
    private val shizuku = ShizukuBridge(activity.applicationContext)
    private val sims = SimProvider(activity, shizuku)
    private val apps = InstalledApps(activity)
    private val usage = UsageService(activity, permissions, shizuku, sims, apps)

    private val executor = Executors.newFixedThreadPool(3)
    private val main = Handler(Looper.getMainLooper())
    private var pendingPhoneResult: MethodChannel.Result? = null
    private var pendingNotificationResult: MethodChannel.Result? = null

    init {
        MethodChannel(messenger, CHANNEL).setMethodCallHandler(this)
    }

    fun dispose() {
        executor.shutdown()
    }

    /** 由 MainActivity.onRequestPermissionsResult 轉進來。 */
    fun onRequestPermissionsResult(requestCode: Int, grantResults: IntArray) {
        if (requestCode == REQUEST_NOTIFICATIONS) {
            val result = pendingNotificationResult ?: return
            pendingNotificationResult = null
            val granted = grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED
            val permanentlyDenied = !granted &&
                !activity.shouldShowRequestPermissionRationale(Manifest.permission.POST_NOTIFICATIONS)
            result.success(mapOf("granted" to granted, "permanentlyDenied" to permanentlyDenied))
            return
        }
        if (requestCode != REQUEST_PHONE) return
        val result = pendingPhoneResult ?: return
        pendingPhoneResult = null
        val granted = grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED
        // 被拒絕之後系統不再顯示對話框（rationale 為 false）＝ 已永久拒絕，只能到系統設定開。
        val permanentlyDenied = !granted &&
            !activity.shouldShowRequestPermissionRationale(Manifest.permission.READ_PHONE_STATE)
        result.success(mapOf("granted" to granted, "permanentlyDenied" to permanentlyDenied))
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "getPermissionStatus" -> async(result) {
                mapOf(
                    "usageAccess" to permissions.usageAccessGranted(),
                    "phoneState" to permissions.phoneStateGranted(),
                    "shizuku" to shizuku.state().wire,
                )
            }

            "openUsageAccessSettings" -> {
                permissions.openUsageAccessSettings(activity)
                result.success(null)
            }

            "openAppSettings" -> {
                permissions.openAppSettings(activity)
                result.success(null)
            }

            "requestPhonePermission" -> {
                if (permissions.phoneStateGranted()) {
                    result.success(mapOf("granted" to true, "permanentlyDenied" to false))
                } else if (pendingPhoneResult != null) {
                    result.error("busy", "A permission request is already in progress", null)
                } else {
                    pendingPhoneResult = result
                    activity.requestPermissions(arrayOf(Manifest.permission.READ_PHONE_STATE), REQUEST_PHONE)
                }
            }

            "notificationsAllowed" -> result.success(AlertNotifier.canPost(activity))

            "requestNotificationPermission" -> {
                when {
                    AlertNotifier.canPost(activity) ->
                        result.success(mapOf("granted" to true, "permanentlyDenied" to false))
                    // Android 12 以前沒有執行期權限：關掉了只能到系統設定開。
                    Build.VERSION.SDK_INT < 33 ->
                        result.success(mapOf("granted" to false, "permanentlyDenied" to true))
                    pendingNotificationResult != null ->
                        result.error("busy", "A permission request is already in progress", null)
                    else -> {
                        pendingNotificationResult = result
                        activity.requestPermissions(
                            arrayOf(Manifest.permission.POST_NOTIFICATIONS),
                            REQUEST_NOTIFICATIONS,
                        )
                    }
                }
            }

            "syncAlerts" -> {
                AlertChecker.checkAsync(activity.applicationContext)
                result.success(null)
            }

            "requestShizukuPermission" -> shizuku.requestPermission { granted, canAskAgain ->
                main.post {
                    result.success(mapOf("granted" to granted, "canAskAgain" to canAskAgain))
                }
            }

            "launchShizuku" -> result.success(permissions.launchApp(activity, ShizukuBridge.SHIZUKU_PACKAGE))

            "openUrl" -> result.success(permissions.openUrl(activity, call.argument<String>("url").orEmpty()))

            "updateWidgets" -> {
                com.flyinglimao.lowbeam.widget.UsageWidgetProvider.requestUpdateAll(activity.applicationContext)
                result.success(null)
            }

            "takeLink" -> result.success((activity as MainActivity).takeLink())

            "getAppLanguage" -> result.success(AppLanguage.get(activity))

            "setAppLanguage" -> {
                AppLanguage.set(activity, call.argument<String>("tag").orEmpty())
                result.success(null)
            }

            "getAppVersion" -> result.success(
                runCatching {
                    activity.packageManager.getPackageInfo(activity.packageName, 0).versionName
                }.getOrNull(),
            )

            "listSims" -> async(result) { sims.listActive().map { it.toMap() } }

            "queryUsage" -> async(result) { usage.query(parseUsageRequest(call)) }

            "queryUsageByApp" -> async(result) { usage.queryByApp(parseAppUsageRequest(call)) }

            "getAppIcon" -> async(result) {
                apps.iconPng(
                    call.argument<String>("packageName").orEmpty(),
                    call.argument<Int>("sizePx") ?: 96,
                )
            }

            else -> result.notImplemented()
        }
    }

    private fun parseUsageRequest(call: MethodCall): UsageRequest {
        val source = call.argument<Map<String, Any?>>("source").orEmpty()
        return UsageRequest(
            startMillis = call.longArg("start"),
            endMillis = call.longArg("end"),
            roaming = RoamingFilter.parse(call.argument("roaming")),
            source = SourceSpec(
                mode = source["mode"] as? String ?: "all",
                packages = (source["packages"] as? List<*>).orEmpty().filterIsInstance<String>(),
                includeTethering = source["tethering"] as? Boolean ?: false,
                includeRemoved = source["removed"] as? Boolean ?: false,
            ),
            sim = parseSim(call),
            wifi = call.argument<String>("network") == "wifi",
        )
    }

    private fun parseAppUsageRequest(call: MethodCall) = AppUsageRequest(
        startMillis = call.longArg("start"),
        endMillis = call.longArg("end"),
        roaming = RoamingFilter.parse(call.argument("roaming")),
        sim = parseSim(call),
        wifi = call.argument<String>("network") == "wifi",
    )

    private fun parseSim(call: MethodCall): SimRequest {
        val sim = call.argument<Map<String, Any?>>("sim").orEmpty()
        val key = sim["key"] as? String
        return if (sim["mode"] == "specific") {
            // key 遺失時也當成指定 SIM（找不到）處理，不退回「全部 SIM」。
            SimRequest.Specific(key.orEmpty(), (sim["imsi"] as? String)?.takeIf { it.isNotBlank() })
        } else {
            SimRequest.All
        }
    }

    private fun MethodCall.longArg(name: String): Long =
        (argument<Any>(name) as? Number)?.toLong() ?: 0L

    private fun async(result: MethodChannel.Result, block: () -> Any?) {
        executor.execute {
            try {
                val value = block()
                main.post { result.success(value) }
            } catch (t: Throwable) {
                main.post { result.error("native_error", t.message, null) }
            }
        }
    }

    companion object {
        const val CHANNEL = "com.flyinglimao.lowbeam/native"
        private const val REQUEST_PHONE = 4101
        private const val REQUEST_NOTIFICATIONS = 4102
    }
}
