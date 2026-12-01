package com.flyinglimao.lowbeam.core

import java.time.Duration
import java.time.Instant
import java.time.LocalTime
import java.time.YearMonth
import java.time.ZoneId
import java.time.ZoneOffset
import java.time.ZonedDateTime
import java.time.temporal.ChronoUnit

/** 換算後的實際時間區間 [start, end)。與 lib/logic/period_calculator.dart 的規則一致。 */
data class ResolvedPeriod(val start: Instant, val end: Instant) {
    /** 查詢用的結束時間：尚未結束的區間只算到現在。 */
    fun effectiveEnd(now: Instant): Instant = if (end.isAfter(now)) now else end

    fun isEmptyAt(now: Instant): Boolean = !effectiveEnd(now).isAfter(start)
}

object PeriodCalc {
    const val RETENTION_DAYS = 90L

    /** 指定了固定偏移就用它，否則用裝置時區。 */
    fun zoneFor(utcOffsetMinutes: Int?, device: ZoneId): ZoneId =
        if (utcOffsetMinutes == null) device else ZoneOffset.ofTotalSeconds(utcOffsetMinutes * 60)

    fun resolve(spec: PeriodSpec, now: Instant, zone: ZoneId): ResolvedPeriod = when (spec) {
        is PeriodSpec.Fixed -> ResolvedPeriod(Instant.ofEpochMilli(spec.startMs), Instant.ofEpochMilli(spec.endMs))
        is PeriodSpec.Recent -> ResolvedPeriod(now.minus(Duration.ofDays(spec.days.toLong())), now)
        is PeriodSpec.Billing -> resolveBilling(spec, now, zone)
        is PeriodSpec.Cycle -> resolveCycle(spec, now, zone)
    }

    /** 每 N 天重置：以起算時間的牆上時刻為準，一期是 N 個日曆日。還沒起算時回傳第一期。 */
    private fun resolveCycle(spec: PeriodSpec.Cycle, now: Instant, zone: ZoneId): ResolvedPeriod {
        val anchor = Instant.ofEpochMilli(spec.startMs).atZone(zone).toLocalDateTime()
        fun resetAt(index: Long): Instant = anchor.plusDays(index * spec.days).atZone(zone).toInstant()

        val elapsedDays = ChronoUnit.DAYS.between(anchor.toLocalDate(), now.atZone(zone).toLocalDate())
        var index = if (elapsedDays <= 0) 0 else elapsedDays / spec.days
        if (index > 0 && resetAt(index).isAfter(now)) index--
        return ResolvedPeriod(resetAt(index), resetAt(index + 1))
    }

    private fun resolveBilling(spec: PeriodSpec.Billing, now: Instant, zone: ZoneId): ResolvedPeriod {
        // 每月第 N 日 HH:mm 重置；N 大於當月天數時用月底。
        fun resetAt(ym: YearMonth): ZonedDateTime {
            val day = minOf(spec.day, ym.lengthOfMonth())
            return ZonedDateTime.of(ym.atDay(day), LocalTime.of(spec.hour, spec.minute), zone)
        }

        val ym = YearMonth.from(now.atZone(zone))
        val thisMonth = resetAt(ym)
        // 本月的重置時間點還沒到的話，這一期從上個月的重置時間點開始。
        val start = if (thisMonth.toInstant().isAfter(now)) resetAt(ym.minusMonths(1)) else thisMonth
        val end = resetAt(YearMonth.from(start).plusMonths(1))
        return ResolvedPeriod(start.toInstant(), end.toInstant())
    }

    /** 區間開始時間早於系統保留期限，統計可能不完整。 */
    fun isPossiblyIncomplete(start: Instant, now: Instant): Boolean =
        start.isBefore(now.minus(Duration.ofDays(RETENTION_DAYS)))
}
