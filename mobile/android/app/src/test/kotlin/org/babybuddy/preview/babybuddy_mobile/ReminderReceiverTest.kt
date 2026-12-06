package org.babybuddy.preview.babybuddy_mobile

import android.Manifest
import android.app.AlarmManager
import android.app.Application
import android.app.Notification
import android.app.NotificationManager
import android.content.Intent
import org.junit.Assert.*
import org.junit.Before
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [33], application = Application::class)
class ReminderReceiverTest {
    private lateinit var app: Application
    private val key = "fixture|countdowns|1|deadline"
    private fun row(kind: String = "countdowns", id: String = key) = mapOf<String, Any?>(
        "key" to id, "kind" to kind, "title" to "Burping", "body" to "Test Child",
        "at" to System.currentTimeMillis() + 60000,
        "expires" to System.currentTimeMillis() + 3660000,
        "cancelled" to false)
    @Before fun setup() {
        app = RuntimeEnvironment.getApplication()
        shadowOf(app).grantPermissions(Manifest.permission.POST_NOTIFICATIONS)
        Reminders.enable(app, true)
    }
    @Test fun schedulesRestoresAndDeliversCountdownOnce() {
        Reminders.updateCountdown(app, row())
        val alarms = shadowOf(app.getSystemService(AlarmManager::class.java))
        assertEquals(1, alarms.scheduledAlarms.size)
        ReminderReceiver().onReceive(app, Intent(Intent.ACTION_BOOT_COMPLETED))
        assertEquals(1, alarms.scheduledAlarms.size)
        val intent = Intent("CARE_REMINDER").putExtra("key", key)
        ReminderReceiver().onReceive(app, intent)
        val manager = app.getSystemService(NotificationManager::class.java)
        val notification = shadowOf(manager).getNotification(key, 0)
        assertNotNull(notification)
        assertEquals("Countdown time elapsed: Burping", notification.extras.getString(Notification.EXTRA_TITLE))
        assertEquals("Test Child", notification.extras.getString(Notification.EXTRA_TEXT))
        manager.cancel(key, 0)
        // A subsequent synchronization or receiver invocation cannot alert twice.
        Reminders.updateCountdown(app, row())
        ReminderReceiver().onReceive(app, intent)
        assertNull(shadowOf(manager).getNotification(key, 0))
    }
    @Test fun cancellingCountdownKeepsMedicationAlarm() {
        Reminders.replace(app, mapOf("items" to listOf(row("doses", "dose")), "until" to 0L, "syncedAt" to 0L))
        Reminders.updateCountdown(app, row())
        val alarms = shadowOf(app.getSystemService(AlarmManager::class.java))
        assertEquals(2, alarms.scheduledAlarms.size)
        Reminders.updateCountdown(app, row() + ("cancelled" to true))
        assertEquals(1, alarms.scheduledAlarms.size)
        ReminderReceiver().onReceive(app, Intent("CARE_REMINDER").putExtra("key", key))
        assertEquals(0, shadowOf(app.getSystemService(NotificationManager::class.java)).size())
    }
    @Test fun careGapResetsWithoutRemovingOtherReminders() {
        Reminders.replace(app, mapOf("items" to listOf(row("doses", "dose"), row("events", "event"), row()), "until" to 0L, "syncedAt" to 0L))
        Reminders.replaceCareGaps(app, mapOf("items" to listOf(row("feeding_gap", "feeding-old"), row("diaper_gap", "diaper"))))
        Reminders.show(app, "feeding-old")
        val notifications = shadowOf(app.getSystemService(NotificationManager::class.java))
        assertEquals("Feeding interval reached: Burping", notifications.getNotification("feeding-old", 0).extras.getString(Notification.EXTRA_TITLE))
        app.getSystemService(NotificationManager::class.java).cancel("feeding-old", 0)
        Reminders.replaceCareGaps(app, mapOf("items" to listOf(row("feeding_gap", "feeding-old"), row("diaper_gap", "diaper"))))
        Reminders.show(app, "feeding-old")
        assertNull(notifications.getNotification("feeding-old", 0))
        Reminders.replaceCareGaps(app, mapOf("items" to listOf(row("feeding_gap", "feeding-new"), row("diaper_gap", "diaper"))))
        Reminders.show(app, "feeding-old")
        assertNull(notifications.getNotification("feeding-old", 0))
        assertEquals(5, shadowOf(app.getSystemService(AlarmManager::class.java)).scheduledAlarms.size)
        Reminders.replaceCareGaps(app, mapOf("items" to emptyList<Map<String, Any?>>()))
        assertEquals(3, shadowOf(app.getSystemService(AlarmManager::class.java)).scheduledAlarms.size)
    }
    @Test fun skippedDoseCancelsOnlyItsAlarmAndVisibleNotification() {
        val skipped = "account|doses|1:date|date"
        val next = "account|doses|1:next|next"
        Reminders.replace(app, mapOf("items" to listOf(row("doses", skipped), row("doses", next), row("events", "event")), "until" to 0L, "syncedAt" to 0L))
        Reminders.show(app, skipped)
        val notifications = shadowOf(app.getSystemService(NotificationManager::class.java))
        assertNotNull(notifications.getNotification(skipped, 0))
        Reminders.removeDose(app, mapOf("prefix" to "account|doses|1:date|"))
        assertNull(notifications.getNotification(skipped, 0))
        assertEquals(2, shadowOf(app.getSystemService(AlarmManager::class.java)).scheduledAlarms.size)
        ReminderReceiver().onReceive(app, Intent(Intent.ACTION_BOOT_COMPLETED))
        assertEquals(2, shadowOf(app.getSystemService(AlarmManager::class.java)).scheduledAlarms.size)
        Reminders.show(app, skipped)
        assertNull(notifications.getNotification(skipped, 0))
    }
    @Test fun newFeedingRemovesAlreadyVisibleOldReminderAndKeepsMedication() {
        Reminders.replace(app, mapOf("items" to listOf(row("doses", "dose")), "until" to 0L, "syncedAt" to 0L))
        Reminders.replaceCareGaps(app, mapOf("items" to listOf(row("feeding_gap", "old"))))
        Reminders.show(app, "old")
        val notifications = shadowOf(app.getSystemService(NotificationManager::class.java))
        assertNotNull(notifications.getNotification("old", 0))
        Reminders.replaceCareGaps(app, mapOf("items" to listOf(row("feeding_gap", "new"))))
        assertNull(notifications.getNotification("old", 0))
        ReminderReceiver().onReceive(app, Intent("CARE_REMINDER").putExtra("key", "old"))
        assertNull(notifications.getNotification("old", 0))
        assertEquals(2, shadowOf(app.getSystemService(AlarmManager::class.java)).scheduledAlarms.size)
        Reminders.show(app, "dose")
        assertNotNull(notifications.getNotification("dose", 0))
    }
    @Test fun newDiaperChangeCancelsVisibleOldAlertAndKeepsFeedingAndMedication() {
        Reminders.replace(app, mapOf("items" to listOf(row("doses", "dose")), "until" to 0L, "syncedAt" to 0L))
        Reminders.replaceCareGaps(app, mapOf("items" to listOf(row("feeding_gap", "feeding"), row("diaper_gap", "diaper-old"))))
        Reminders.show(app, "diaper-old")
        val notifications = shadowOf(app.getSystemService(NotificationManager::class.java))
        assertNotNull(notifications.getNotification("diaper-old", 0))
        Reminders.replaceCareGaps(app, mapOf("items" to listOf(row("feeding_gap", "feeding"), row("diaper_gap", "diaper-new"))))
        assertNull(notifications.getNotification("diaper-old", 0))
        ReminderReceiver().onReceive(app, Intent("CARE_REMINDER").putExtra("key", "diaper-old"))
        assertNull(notifications.getNotification("diaper-old", 0))
        assertEquals(3, shadowOf(app.getSystemService(AlarmManager::class.java)).scheduledAlarms.size)
        Reminders.show(app, "feeding")
        Reminders.show(app, "dose")
        assertNotNull(notifications.getNotification("feeding", 0))
        assertNotNull(notifications.getNotification("dose", 0))
    }
    @Test fun revokedPermissionAndLogoutPreventDelivery() {
        Reminders.updateCountdown(app, row())
        shadowOf(app).denyPermissions(Manifest.permission.POST_NOTIFICATIONS)
        Reminders.show(app, key)
        val notifications = shadowOf(app.getSystemService(NotificationManager::class.java))
        assertEquals(0, notifications.size())
        shadowOf(app).grantPermissions(Manifest.permission.POST_NOTIFICATIONS)
        Reminders.clear(app)
        Reminders.show(app, key)
        assertEquals(0, notifications.size())
        assertEquals(0, shadowOf(app.getSystemService(AlarmManager::class.java)).scheduledAlarms.size)
    }
}
