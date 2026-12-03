package org.babybuddy.preview.babybuddy_mobile

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build

object WidgetInterval {
    fun state(last: Long?, minutes: Double?, now: Long): Int {
        if (last == null || last > now || minutes == null || !minutes.isFinite() || minutes <= 0) return 0
        val elapsed = now - last
        val limit = minutes * 60000
        return when { elapsed > limit -> 2; elapsed >= limit * 0.8 -> 1; else -> 0 }
    }
    private fun pending(context: Context, id: Int) = PendingIntent.getBroadcast(context, id,
        Intent(context, CareWidgetProvider::class.java).setAction("org.babybuddy.preview.WIDGET_REPAINT")
            .setData(Uri.parse("babybuddy-care://repaint/$id")).putExtra("widgetId", id),
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
    fun cancel(context: Context, id: Int) { context.getSystemService(AlarmManager::class.java).cancel(pending(context, id)) }
    fun schedule(context: Context, id: Int, last: Long?, minutes: Double?, now: Long) {
        val manager = context.getSystemService(AlarmManager::class.java)
        val operation = pending(context, id)
        manager.cancel(operation)
        if (last == null || minutes == null || !minutes.isFinite() || minutes <= 0) return
        val limit = minutes * 60000
        val next = listOf(last + (limit * 0.8).toLong(), last + limit.toLong() + 1).firstOrNull { it > now } ?: return
        // Paint only, without waking the device or accessing the network.
        try {
            if (Build.VERSION.SDK_INT < 31 || manager.canScheduleExactAlarms()) manager.setExact(AlarmManager.RTC, next, operation)
            else manager.set(AlarmManager.RTC, next, operation)
        } catch (_: SecurityException) { manager.set(AlarmManager.RTC, next, operation) }
    }
}
