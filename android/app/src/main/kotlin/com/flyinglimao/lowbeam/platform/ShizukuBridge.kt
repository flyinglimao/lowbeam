package com.flyinglimao.lowbeam.platform

import android.content.ComponentName
import android.content.Context
import android.content.ServiceConnection
import android.content.pm.PackageManager
import android.os.IBinder
import android.os.Parcel
import com.flyinglimao.lowbeam.core.ShizukuState
import rikka.shizuku.Shizuku
import java.util.concurrent.CountDownLatch
import java.util.concurrent.TimeUnit

/** Shizuku 的狀態檢查、授權要求，以及（經由 shell 身分）讀取 SIM 的 IMSI / ICCID。 */
class ShizukuBridge(private val context: Context) {

    @Volatile
    private var service: IBinder? = null

    // 短時間快取，避免每次重新整理都跑一趟 binder；過期後重讀，換卡也不會讀到舊值。
    private val imsiCache = HashMap<Int, Pair<String, Long>>()

    private val connection = object : ServiceConnection {
        override fun onServiceConnected(name: ComponentName, binder: IBinder?) {
            if (binder != null && binder.pingBinder()) {
                service = binder
                pendingLatch?.countDown()
            }
        }

        override fun onServiceDisconnected(name: ComponentName) {
            service = null
        }
    }

    @Volatile
    private var pendingLatch: CountDownLatch? = null

    @Volatile
    private var lastBindError: String? = null

    private val serviceArgs by lazy {
        Shizuku.UserServiceArgs(
            ComponentName(context.packageName, SubscriberIdService::class.java.name)
        )
            .daemon(false)
            .processNameSuffix("subscriber_id")
            .debuggable(false)
            .version(SERVICE_VERSION)
    }

    fun state(): ShizukuState {
        val running = try {
            Shizuku.pingBinder()
        } catch (_: Throwable) {
            false
        }
        if (running) {
            return if (permissionGranted()) ShizukuState.READY else ShizukuState.NO_PERMISSION
        }
        return if (isInstalled()) ShizukuState.NOT_RUNNING else ShizukuState.NOT_INSTALLED
    }

    private fun permissionGranted(): Boolean = try {
        Shizuku.checkSelfPermission() == PackageManager.PERMISSION_GRANTED
    } catch (_: Throwable) {
        false
    }

    fun isInstalled(): Boolean = try {
        context.packageManager.getPackageInfo(SHIZUKU_PACKAGE, 0)
        true
    } catch (_: PackageManager.NameNotFoundException) {
        false
    }

    /**
     * 要求 Shizuku 授權。回傳 false 代表使用者拒絕；
     * [onResult] 的 canAskAgain 為 false 時表示已選「不再詢問」，要到 Shizuku App 裡手動開。
     */
    fun requestPermission(onResult: (granted: Boolean, canAskAgain: Boolean) -> Unit) {
        val running = try {
            Shizuku.pingBinder()
        } catch (_: Throwable) {
            false
        }
        if (!running) {
            onResult(false, true)
            return
        }
        if (permissionGranted()) {
            onResult(true, true)
            return
        }
        val blocked = try {
            Shizuku.shouldShowRequestPermissionRationale()
        } catch (_: Throwable) {
            false
        }
        if (blocked) {
            onResult(false, false)
            return
        }
        val listener = object : Shizuku.OnRequestPermissionResultListener {
            override fun onRequestPermissionResult(requestCode: Int, grantResult: Int) {
                if (requestCode != REQUEST_CODE) return
                Shizuku.removeRequestPermissionResultListener(this)
                onResult(grantResult == PackageManager.PERMISSION_GRANTED, true)
            }
        }
        Shizuku.addRequestPermissionResultListener(listener)
        try {
            Shizuku.requestPermission(REQUEST_CODE)
        } catch (_: Throwable) {
            Shizuku.removeRequestPermissionResultListener(listener)
            onResult(false, true)
        }
    }

    /** 一次讀取的結果：成功有 [value]，失敗有 [error]（給使用者看的原因）。 */
    data class Lookup(val value: String?, val error: String?)

    /** 讀取訂閱者識別碼（IMSI）。會阻塞，請在背景執行緒呼叫。 */
    fun subscriberId(subscriptionId: Int): Lookup {
        val now = System.currentTimeMillis()
        synchronized(imsiCache) {
            imsiCache[subscriptionId]?.let { (value, at) ->
                if (now - at < CACHE_TTL_MS) return Lookup(value, null)
            }
        }
        val result = transact(subscriptionId)
        result.value?.let { value ->
            synchronized(imsiCache) { imsiCache[subscriptionId] = value to now }
        }
        return result
    }

    private fun transact(subscriptionId: Int): Lookup {
        val binder = ensureService()
            ?: return Lookup(null, lastBindError ?: "Could not connect to the Shizuku service")
        val data = Parcel.obtain()
        val reply = Parcel.obtain()
        return try {
            data.writeInterfaceToken(SubscriberIdService.DESCRIPTOR)
            data.writeInt(subscriptionId)
            binder.transact(SubscriberIdService.CODE_SUBSCRIBER_ID, data, reply, 0)
            reply.readException()
            val value = reply.readString()
            val error = reply.readString()
            Lookup(value, if (value == null) (error ?: "unknown reason") else null)
        } catch (t: Throwable) {
            Lookup(null, "${t.javaClass.simpleName}: ${t.message}")
        } finally {
            data.recycle()
            reply.recycle()
        }
    }

    @Synchronized
    private fun ensureService(): IBinder? {
        service?.takeIf { it.pingBinder() }?.let { return it }
        lastBindError = null
        if (state() != ShizukuState.READY) {
            lastBindError = "Shizuku is not ready"
            return null
        }
        val latch = CountDownLatch(1)
        pendingLatch = latch
        try {
            Shizuku.bindUserService(serviceArgs, connection)
            if (!latch.await(BIND_TIMEOUT_SECONDS, TimeUnit.SECONDS)) {
                lastBindError = "Shizuku service start timed out (${BIND_TIMEOUT_SECONDS} s)"
            }
        } catch (t: Throwable) {
            lastBindError = "Shizuku service failed to start: ${t.javaClass.simpleName}: ${t.message}"
            return null
        } finally {
            pendingLatch = null
        }
        return service?.takeIf { it.pingBinder() }
    }

    companion object {
        const val SHIZUKU_PACKAGE = "moe.shizuku.privileged.api"
        private const val REQUEST_CODE = 7021
        private const val SERVICE_VERSION = 1
        private const val BIND_TIMEOUT_SECONDS = 8L
        private const val CACHE_TTL_MS = 60_000L
    }
}
