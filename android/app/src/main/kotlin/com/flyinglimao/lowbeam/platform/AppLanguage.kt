package com.flyinglimao.lowbeam.platform

import android.app.LocaleManager
import android.content.Context
import android.content.res.Configuration
import android.os.Build
import android.os.LocaleList
import java.util.Locale

/**
 * 使用者在 App 內選的語言（BCP 47 tag，空字串 = 跟隨系統）。
 * Android 13 起交給系統的「App 語言」，和系統設定頁是同一個值；
 * 之前的版本自己存，並要用 [wrap] 套到 widget 用的 Context 上。
 */
object AppLanguage {
    private const val PREFS = "lowbeam_language"
    private const val KEY = "tag"

    private fun prefs(ctx: Context) = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    fun get(ctx: Context): String = if (Build.VERSION.SDK_INT >= 33) {
        val locales = ctx.getSystemService(LocaleManager::class.java).applicationLocales
        if (locales.isEmpty) "" else locales[0].toLanguageTag()
    } else {
        prefs(ctx).getString(KEY, "").orEmpty()
    }

    fun set(ctx: Context, tag: String) {
        if (Build.VERSION.SDK_INT >= 33) {
            ctx.getSystemService(LocaleManager::class.java).applicationLocales =
                LocaleList.forLanguageTags(tag)
        } else {
            prefs(ctx).edit().putString(KEY, tag).apply()
        }
    }

    /** Android 13 起系統已經套好語言，原樣回傳。 */
    fun wrap(ctx: Context): Context {
        if (Build.VERSION.SDK_INT >= 33) return ctx
        val tag = get(ctx)
        if (tag.isEmpty()) return ctx
        val configuration = Configuration(ctx.resources.configuration)
        configuration.setLocale(Locale.forLanguageTag(tag))
        return ctx.createConfigurationContext(configuration)
    }
}
