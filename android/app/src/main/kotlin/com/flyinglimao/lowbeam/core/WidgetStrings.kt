package com.flyinglimao.lowbeam.core

/** 依字串資源 id 取出目前語言的文字。App 裡接 Context.getString；單元測試直接讀 strings.xml。 */
fun interface WidgetStrings {
    fun get(id: Int, vararg args: Any): String
}
