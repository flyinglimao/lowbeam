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
import android.widget.LinearLayout
import android.widget.ListView
import android.widget.RadioButton
import android.widget.RadioGroup
import android.widget.TextView
import com.flyinglimao.lowbeam.MainActivity
import com.flyinglimao.lowbeam.R
import com.flyinglimao.lowbeam.core.WidgetDisplay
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
        root.addView(TextView(this).apply {
            setText(R.string.widget_pick_title)
            textSize = 18f
            setPadding(0, 0, 0, pad / 2)
        })

        if (configs.isEmpty()) {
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
            // 大字顯示已用量或剩餘量；重新設定時帶入目前的選擇。
            val remaining = RadioButton(this).apply {
                id = View.generateViewId()
                setText(R.string.widget_display_remaining)
            }
            val used = RadioButton(this).apply {
                id = View.generateViewId()
                setText(R.string.widget_display_used)
            }
            val display = RadioGroup(this).apply {
                orientation = RadioGroup.HORIZONTAL
                addView(used)
                addView(remaining)
                check(if (WidgetStore.display(this@WidgetConfigActivity, widgetId) == WidgetDisplay.REMAINING) remaining.id else used.id)
            }
            root.addView(display)
            val list = ListView(this)
            list.adapter = ArrayAdapter(
                this, android.R.layout.simple_list_item_1,
                configs.map { it.name.ifEmpty { getString(R.string.widget_unnamed) } },
            )
            list.setOnItemClickListener { _, _, position, _ ->
                WidgetStore.bind(this, widgetId, configs[position].id)
                WidgetStore.setDisplay(
                    this, widgetId,
                    if (display.checkedRadioButtonId == remaining.id) WidgetDisplay.REMAINING else WidgetDisplay.USED,
                )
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
