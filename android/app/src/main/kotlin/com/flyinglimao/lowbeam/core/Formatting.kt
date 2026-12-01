package com.flyinglimao.lowbeam.core

import com.flyinglimao.lowbeam.R
import java.time.Instant
import java.time.ZoneId
import java.util.Locale

/** 與 lib/logic/format.dart 一致的顯示格式。 */
object Formatting {

    /** 流量數字。[base] 為 1024 或 1000。 */
    fun formatBytes(bytes: Long, base: Int = 1024): String {
        val units = arrayOf("B", "KB", "MB", "GB", "TB")
        var value = Math.abs(bytes.toDouble())
        var unit = 0
        while (value >= base && unit < units.size - 1) {
            value /= base
            unit++
        }
        val text = when {
            unit == 0 -> String.format(Locale.ROOT, "%.0f", value)
            value < 10 -> String.format(Locale.ROOT, "%.2f", value)
            value < 100 -> String.format(Locale.ROOT, "%.1f", value)
            else -> String.format(Locale.ROOT, "%.0f", value)
        }
        return "${if (bytes < 0) "-" else ""}$text ${units[unit]}"
    }

    fun offsetLabel(minutes: Int): String {
        val sign = if (minutes < 0) "-" else "+"
        val abs = Math.abs(minutes)
        return "UTC$sign${(abs / 60).toString().padStart(2, '0')}:${(abs % 60).toString().padStart(2, '0')}"
    }

    private fun two(n: Int) = n.toString().padStart(2, '0')

    private fun monthDay(at: Instant, nowYear: Int, zone: ZoneId): String {
        val t = at.atZone(zone)
        return "${if (t.year == nowYear) "" else "${t.year}/"}${two(t.monthValue)}/${two(t.dayOfMonth)}"
    }

    private fun monthDayTime(at: Instant, nowYear: Int, zone: ZoneId): String {
        val t = at.atZone(zone)
        return "${monthDay(at, nowYear, zone)} ${two(t.hour)}:${two(t.minute)}"
    }

    /** 期間說明，例如「每月 1 日 00:00 重置 · 11/01 – 11/26」。指定了時區會在最後標示。 */
    fun describePeriod(
        spec: PeriodSpec,
        resolved: ResolvedPeriod,
        now: Instant,
        zone: ZoneId,
        explicitOffsetMinutes: Int?,
        strings: WidgetStrings,
    ): String {
        val nowYear = now.atZone(zone).year
        val end = resolved.effectiveEnd(now)
        val suffix = if (explicitOffsetMinutes == null) "" else {
            strings.get(R.string.widget_zone_suffix, offsetLabel(explicitOffsetMinutes))
        }
        return when (spec) {
            is PeriodSpec.Fixed -> strings.get(
                R.string.widget_period_fixed,
                monthDayTime(resolved.start, nowYear, zone),
                monthDayTime(resolved.end, nowYear, zone),
            )
            is PeriodSpec.Billing -> strings.get(
                R.string.widget_period_billing,
                spec.day,
                "${two(spec.hour)}:${two(spec.minute)}",
                monthDay(resolved.start, nowYear, zone),
                monthDay(end, nowYear, zone),
            )
            is PeriodSpec.Cycle -> {
                val anchor = Instant.ofEpochMilli(spec.startMs).atZone(zone)
                strings.get(
                    if (spec.days == 1) R.string.widget_period_cycle_one else R.string.widget_period_cycle_other,
                    spec.days,
                    "${two(anchor.hour)}:${two(anchor.minute)}",
                    monthDay(resolved.start, nowYear, zone),
                    monthDay(end, nowYear, zone),
                )
            }
            is PeriodSpec.Recent -> strings.get(
                if (spec.days == 1) R.string.widget_period_recent_one else R.string.widget_period_recent_other,
                spec.days,
                monthDay(resolved.start, nowYear, zone),
                monthDay(end, nowYear, zone),
            )
        } + suffix
    }
}
