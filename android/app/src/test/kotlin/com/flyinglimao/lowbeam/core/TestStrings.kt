package com.flyinglimao.lowbeam.core

import com.flyinglimao.lowbeam.R
import java.io.File
import javax.xml.parsers.DocumentBuilderFactory

/** 直接讀 res 裡的 strings.xml（單元測試的工作目錄是 android/app）。 */
fun resourceStrings(folder: String): Map<String, String> {
    val doc = DocumentBuilderFactory.newInstance().newDocumentBuilder()
        .parse(File("src/main/res/$folder/strings.xml"))
    val nodes = doc.getElementsByTagName("string")
    return (0 until nodes.length).associate { i ->
        val node = nodes.item(i)
        node.attributes.getNamedItem("name").nodeValue to node.textContent.removeSurrounding("\"")
    }
}

fun testStrings(folder: String): WidgetStrings {
    val byName = resourceStrings(folder)
    val names = R.string::class.java.fields.associate { it.getInt(null) to it.name }
    return WidgetStrings { id, args -> String.format(byName.getValue(names.getValue(id)), *args) }
}
