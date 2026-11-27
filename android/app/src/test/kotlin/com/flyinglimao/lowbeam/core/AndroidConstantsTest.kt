package com.flyinglimao.lowbeam.core

import android.app.usage.NetworkStats
import org.junit.Assert.assertEquals
import org.junit.Test

/** 純 Kotlin 常數必須和系統的值一致（這些都是編譯期常數，不需要真的 Android 環境）。 */
class AndroidConstantsTest {
    @Test
    fun constantsMatchFramework() {
        assertEquals(NetworkStats.Bucket.UID_REMOVED, UID_REMOVED)
        assertEquals(NetworkStats.Bucket.UID_TETHERING, UID_TETHERING)
        assertEquals(NetworkStats.Bucket.ROAMING_ALL, ROAMING_ALL)
        assertEquals(NetworkStats.Bucket.ROAMING_NO, ROAMING_NO)
        assertEquals(NetworkStats.Bucket.ROAMING_YES, ROAMING_YES)
    }
}
