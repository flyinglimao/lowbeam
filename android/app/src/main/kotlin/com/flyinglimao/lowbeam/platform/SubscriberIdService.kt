package com.flyinglimao.lowbeam.platform

import android.os.Binder
import android.os.IBinder
import android.os.Build
import android.os.Parcel
import rikka.shizuku.SystemServiceHelper
import java.lang.reflect.Field

/**
 * 跑在 Shizuku 啟動的 shell 身分程序（UserService）裡，而不是 App 自己的程序。
 * 用 raw binder transaction 呼叫 `iphonesubinfo` 的
 * `getSubscriberIdForSubscriber` / `getIccSerialNumberForSubscriber`。
 *
 * transaction code 隨 Android 版本不同，所以執行時才從 `IPhoneSubInfo$Stub`
 * 的 `TRANSACTION_<method>` 欄位讀出來（做法參考 leekleak/traffic-light，MIT）。
 *
 * 必須有無參數建構子，且不能引用 Context。
 */
class SubscriberIdService : Binder() {

    override fun onTransact(code: Int, data: Parcel, reply: Parcel?, flags: Int): Boolean {
        val method = when (code) {
            CODE_SUBSCRIBER_ID -> "getSubscriberIdForSubscriber"
            CODE_ICCID -> "getIccSerialNumberForSubscriber"
            else -> return super.onTransact(code, data, reply, flags)
        }
        data.enforceInterface(DESCRIPTOR)
        val subscriptionId = data.readInt()
        val value = try {
            readPhoneSubInfo(method, subscriptionId)
        } catch (_: Throwable) {
            null
        }
        reply?.writeNoException()
        reply?.writeString(value)
        return true
    }

    private fun readPhoneSubInfo(method: String, subscriptionId: Int): String? {
        val binder = SystemServiceHelper.getSystemService("iphonesubinfo") ?: return null
        val txCode = transactionCode(PHONE_SUB_INFO_STUB, method) ?: return null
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
        const val CODE_ICCID = IBinder.FIRST_CALL_TRANSACTION + 1

        private const val PHONE_SUB_INFO = "com.android.internal.telephony.IPhoneSubInfo"
        private const val PHONE_SUB_INFO_STUB = "com.android.internal.telephony.IPhoneSubInfo\$Stub"
    }
}
