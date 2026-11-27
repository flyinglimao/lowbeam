package com.flyinglimao.lowbeam.platform

import android.os.Binder
import android.os.Build
import android.os.IBinder
import android.os.Parcel
import rikka.shizuku.SystemServiceHelper
import java.lang.reflect.Field

/**
 * 跑在 Shizuku 啟動的 shell 身分程序（UserService）裡，而不是 App 自己的程序。
 * 用 raw binder transaction 呼叫 `iphonesubinfo` 的 `getSubscriberIdForSubscriber`。
 *
 * transaction code 隨 Android 版本不同，所以執行時才從 `IPhoneSubInfo$Stub`
 * 的 `TRANSACTION_<method>` 欄位讀出來。這段查找做法與 leekleak/traffic-light
 * （GPL-3.0）的 `getTransactionCode` 非常接近，視為改寫自該專案；因此本專案採 GPL-3.0-or-later。
 *
 * 回覆格式：writeNoException、值（失敗時為 null）、錯誤說明（成功時為 null）。
 * 失敗原因會一路帶回畫面，不再只說「讀不到」。
 *
 * 必須有無參數建構子，且不能引用 Context。
 */
class SubscriberIdService : Binder() {

    override fun onTransact(code: Int, data: Parcel, reply: Parcel?, flags: Int): Boolean {
        if (code != CODE_SUBSCRIBER_ID) return super.onTransact(code, data, reply, flags)
        data.enforceInterface(DESCRIPTOR)
        val subscriptionId = data.readInt()
        var value: String? = null
        var error: String? = null
        try {
            value = readSubscriberId(subscriptionId)
            if (value == null) error = "The system returned an empty value (subId=$subscriptionId)"
        } catch (t: Throwable) {
            error = "${t.javaClass.simpleName}: ${t.message}"
        }
        reply?.writeNoException()
        reply?.writeString(value)
        reply?.writeString(error)
        return true
    }

    private fun readSubscriberId(subscriptionId: Int): String? {
        val binder = SystemServiceHelper.getSystemService("iphonesubinfo")
            ?: throw IllegalStateException("iphonesubinfo service not found")
        val txCode = transactionCode(PHONE_SUB_INFO_STUB, METHOD)
            ?: throw IllegalStateException("TRANSACTION_$METHOD not found")
        val data = Parcel.obtain()
        val reply = Parcel.obtain()
        try {
            data.writeInterfaceToken(PHONE_SUB_INFO)
            data.writeInt(subscriptionId)
            data.writeString("com.android.shell") // callingPackage：以 shell 身分呼叫
            if (Build.VERSION.SDK_INT >= 30) data.writeString(null) // callingFeatureId
            binder.transact(txCode, data, reply, 0)
            reply.readException()
            return reply.readString()?.takeIf { it.isNotBlank() }
        } finally {
            data.recycle()
            reply.recycle()
        }
    }

    private fun transactionCode(className: String, methodName: String): Int? {
        val fieldName = "TRANSACTION_$methodName"
        val cls = Class.forName(className)
        var field: Field? = try {
            cls.getDeclaredField(fieldName)
        } catch (_: NoSuchFieldException) {
            null
        }
        if (field == null) {
            // 有些版本會在欄位名稱後面加上 _<數字>。
            field = cls.declaredFields.firstOrNull {
                it.type == Int::class.javaPrimitiveType &&
                    it.name.startsWith(fieldName + "_") &&
                    it.name.substring(fieldName.length + 1).all(Char::isDigit)
            }
        }
        field ?: return null
        field.isAccessible = true
        return field.getInt(null)
    }

    companion object {
        const val DESCRIPTOR = "com.flyinglimao.lowbeam.SubscriberIdService"
        const val CODE_SUBSCRIBER_ID = IBinder.FIRST_CALL_TRANSACTION

        private const val METHOD = "getSubscriberIdForSubscriber"
        private const val PHONE_SUB_INFO = "com.android.internal.telephony.IPhoneSubInfo"
        private const val PHONE_SUB_INFO_STUB = "com.android.internal.telephony.IPhoneSubInfo\$Stub"
    }
}
