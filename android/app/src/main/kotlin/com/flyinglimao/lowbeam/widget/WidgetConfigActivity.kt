package com.flyinglimao.lowbeam.widget

import android.app.Activity
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.Intent
import android.os.Bundle
import android.view.Gravity
import android.view.View
import android.widget.ArrayAdapter
import android.widget.Button
import android.widget.CheckBox
import android.widget.LinearLayout
import android.widget.ListView
import android.widget.RadioButton
import android.widget.RadioGroup
import android.widget.TextView
import com.flyinglimao.lowbeam.MainActivity
import com.flyinglimao.lowbeam.R
import com.flyinglimao.lowbeam.core.QuotaLine
import com.flyinglimao.lowbeam.core.WidgetDisplay
import com.flyinglimao.lowbeam.core.WidgetItems
import com.flyinglimao.lowbeam.core.WidgetOptions
import com.flyinglimao.lowbeam.core.WidgetPreset
import com.flyinglimao.lowbeam.platform.AppLanguage

/** 把 widget 放到桌面時，選擇它要顯示哪一組觀察設定。 */
class WidgetConfigActivity : Activity() {

    override fun attachBaseContext(newBase: Context) {
        super.attachBaseContext(AppLanguage.wrap(newBase))
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // 沒選就離開的話，系統會把這個 widget 移除。
        setResult(RESULT_CANCELED)

        val widgetId = intent?.extras?.getInt(
            AppWidgetManager.EXTRA_APPWIDGET_ID, AppWidgetManager.INVALID_APPWIDGET_ID,
        ) ?: AppWidgetManager.INVALID_APPWIDGET_ID
        if (widgetId == AppWidgetManager.INVALID_APPWIDGET_ID) {
            finish()
            return
        }

        val configs = WidgetStore.configs(this)
        val pad = (16 * resources.displayMetrics.density).toInt()
        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(pad, pad, pad, pad)
        }
        if (configs.isEmpty()) {
            root.addView(TextView(this).apply {
                setText(R.string.widget_pick_title)
                textSize = 18f
                setPadding(0, 0, 0, pad / 2)
            })
            root.addView(TextView(this).apply { setText(R.string.widget_no_config) })
            root.addView(Button(this).apply {
                setText(R.string.widget_open_app)
                (layoutParams as? LinearLayout.LayoutParams)?.gravity = Gravity.END
                setOnClickListener {
                    startActivity(Intent(this@WidgetConfigActivity, MainActivity::class.java))
                    finish()
                }
            })
        } else {
            // 設定都放在清單上方（當作 ListView 的 header 一起捲動），最後點一組觀察設定就完成。
            val header = LinearLayout(this).apply { orientation = LinearLayout.VERTICAL }
            fun label(text: Int) = TextView(this).apply {
                setText(text)
                textSize = 13f
                setPadding(0, pad / 2, 0, 0)
            }

            // 大字顯示已用量或剩餘量；重新設定時帶入目前的選擇。
            val used = RadioButton(this).apply { id = View.generateViewId(); setText(R.string.widget_display_used) }
            val remaining = RadioButton(this).apply { id = View.generateViewId(); setText(R.string.widget_display_remaining) }
            val display = RadioGroup(this).apply {
                addView(used)
                addView(remaining)
                check(if (WidgetStore.display(this@WidgetConfigActivity, widgetId) == WidgetDisplay.REMAINING) remaining.id else used.id)
            }
            header.addView(display)

            // 版面：三個預設，或在「進階」裡自己勾選項目（勾了就是自訂）。
            val current = WidgetStore.options(this, widgetId)
            var preset = current.preset
            var custom = current.custom
            val presets = listOf(
                WidgetPreset.AUTO to R.string.widget_preset_auto,
                WidgetPreset.FULL to R.string.widget_preset_full,
                WidgetPreset.COMPACT to R.string.widget_preset_compact,
            ).map { (p, text) -> Triple(p, text, RadioButton(this).apply { id = View.generateViewId(); setText(text) }) }
            val presetGroup = RadioGroup(this).apply { presets.forEach { addView(it.third) } }
            val boxes = listOf(
                R.string.widget_item_period to { i: WidgetItems -> i.period },
                R.string.widget_item_quota to { i: WidgetItems -> i.quota },
                R.string.widget_item_chips to { i: WidgetItems -> i.chips },
                R.string.widget_item_updated to { i: WidgetItems -> i.updated },
            ).map { (text, get) -> CheckBox(this).apply { setText(text) } to get }
            val lines = listOf(
                QuotaLine.AUTO to R.string.widget_quota_line_auto,
                QuotaLine.ALLOWANCE to R.string.widget_quota_line_allowance,
                QuotaLine.LEFT to R.string.widget_quota_line_left,
                QuotaLine.USED_OF to R.string.widget_quota_line_used_of,
            ).map { (l, text) -> l to RadioButton(this).apply { id = View.generateViewId(); setText(text) } }
            val lineGroup = RadioGroup(this).apply {
                lines.forEach { addView(it.second) }
                check(lines.first { it.first == WidgetStore.quotaLine(this@WidgetConfigActivity, widgetId) }.second.id)
            }
            val advanced = LinearLayout(this).apply {
                orientation = LinearLayout.VERTICAL
                boxes.forEach { addView(it.first) }
                addView(label(R.string.widget_quota_line_title))
                addView(lineGroup)
            }
            var syncing = false
            fun sync() {
                syncing = true
                presets.forEach { (p, _, button) -> button.isChecked = p == preset }
                val items = WidgetOptions(preset, custom).items
                boxes.forEach { (box, get) -> box.isChecked = get(items) }
                syncing = false
            }
            presets.forEach { (p, _, button) ->
                button.setOnCheckedChangeListener { _, checked -> if (checked && !syncing) { preset = p; sync() } }
            }
            boxes.forEach { (box, _) ->
                box.setOnCheckedChangeListener { _, _ ->
                    if (!syncing) {
                        val (a, b, c, d) = boxes.map { it.first.isChecked }
                        custom = WidgetItems(a, b, c, d)
                        preset = WidgetPreset.CUSTOM
                        sync()
                    }
                }
            }
            sync()
            advanced.visibility = if (preset == WidgetPreset.CUSTOM) View.VISIBLE else View.GONE
            val toggle = TextView(this).apply {
                setText(R.string.widget_advanced)
                setTextColor(getColor(android.R.color.holo_blue_dark))
                setPadding(0, pad / 2, 0, pad / 2)
                setOnClickListener { advanced.visibility = if (advanced.visibility == View.VISIBLE) View.GONE else View.VISIBLE }
            }
            header.addView(label(R.string.widget_layout_title))
            header.addView(presetGroup)
            header.addView(toggle)
            header.addView(advanced)
            header.addView(TextView(this).apply {
                setText(R.string.widget_pick_title)
                textSize = 18f
                setPadding(0, pad, 0, pad / 2)
            })

            val list = ListView(this)
            list.addHeaderView(header, null, false)
            list.adapter = ArrayAdapter(
                this, android.R.layout.simple_list_item_1,
                configs.map { it.name.ifEmpty { getString(R.string.widget_unnamed) } },
            )
            list.setOnItemClickListener { _, _, position, _ ->
                val config = configs.getOrNull(position - list.headerViewsCount) ?: return@setOnItemClickListener
                WidgetStore.bind(this, widgetId, config.id)
                WidgetStore.setDisplay(
                    this, widgetId,
                    if (display.checkedRadioButtonId == remaining.id) WidgetDisplay.REMAINING else WidgetDisplay.USED,
                )
                WidgetStore.setOptions(this, widgetId, WidgetOptions(preset, custom))
                WidgetStore.setQuotaLine(this, widgetId, lines.first { it.second.id == lineGroup.checkedRadioButtonId }.first)
                // 有設定畫面的 widget，系統不會自動呼叫 onUpdate，要自己更新一次。
                UsageWidgetProvider.refresh(this, intArrayOf(widgetId), null)
                setResult(RESULT_OK, Intent().putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, widgetId))
                finish()
            }
            root.addView(list)
        }
        setContentView(root)
    }
}
