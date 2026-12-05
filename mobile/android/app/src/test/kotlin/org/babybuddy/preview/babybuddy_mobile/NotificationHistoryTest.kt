package org.babybuddy.preview.babybuddy_mobile

import android.Manifest
import android.app.Application
import android.app.AlarmManager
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
class NotificationHistoryTest {
    private lateinit var app: Application
    @Before fun setup() {
        app = RuntimeEnvironment.getApplication()
        Reminders.clear(app)
        shadowOf(app).grantPermissions(Manifest.permission.POST_NOTIFICATIONS)
        Reminders.enable(app, true)
    }
    @Test fun onlyPostedNotificationsAreRecordedAndReadDoesNotChangeAlarms() {
        val key = "server|user|doses|1"
        Reminders.replace(app, mapOf("items" to listOf(mapOf("key" to key, "kind" to "doses", "title" to "Test", "body" to "Dose", "at" to System.currentTimeMillis() + 1000, "expires" to System.currentTimeMillis() + 60000)), "until" to 0, "syncedAt" to 0))
        assertTrue(NotificationHistory.list(app, "server|user").isEmpty())
        shadowOf(app).denyPermissions(Manifest.permission.POST_NOTIFICATIONS)
        Reminders.show(app, key)
        assertTrue(NotificationHistory.list(app, "server|user").isEmpty())
        shadowOf(app).grantPermissions(Manifest.permission.POST_NOTIFICATIONS)
        Reminders.show(app, key)
        Reminders.show(app, key)
        assertEquals(1, NotificationHistory.list(app, "server|user").size)
        assertEquals(false, NotificationHistory.list(app, "server|user").single()["read"])
        val before = shadowOf(app.getSystemService(AlarmManager::class.java)).scheduledAlarms.size
        NotificationHistory.markRead(app, "other", key)
        assertEquals(false, NotificationHistory.list(app, "server|user").single()["read"])
        NotificationHistory.markRead(app, "server|user", key)
        assertEquals(true, NotificationHistory.list(app, "server|user").single()["read"])
        assertEquals(before, shadowOf(app.getSystemService(AlarmManager::class.java)).scheduledAlarms.size)
        Reminders.enable(app, false)
        assertEquals(1, NotificationHistory.list(app, "server|user").size)
        Reminders.clear(app)
        assertTrue(NotificationHistory.list(app, "server|user").isEmpty())
    }
    @Test fun expiresReadAndUnreadAt72HoursAndPersistsCleanup() {
        val now = System.currentTimeMillis()
        val retention = 72L * 60 * 60 * 1000
        val items = org.json.JSONArray()
        for ((key, age, read) in listOf(Triple("old", retention + 1, false),
            Triple("boundary", retention, true), Triple("recent", retention - 60000, false))) {
            items.put(org.json.JSONObject().put("key", "server|user|$key")
                .put("title", key).put("body", "Body").put("at", now - age).put("read", read))
        }
        val prefs = app.getSharedPreferences("notification_history", 0)
        prefs.edit().putString("items", items.toString()).commit()
        assertEquals(listOf("recent"), NotificationHistory.list(app, "server|user").map { it["title"] })
        assertEquals(1, org.json.JSONArray(prefs.getString("items", "[]")).length())
        NotificationHistory.record(app, "server|user|new", "new", "Body")
        assertEquals(2, NotificationHistory.list(app, "server|user").size)
    }
    @Test fun historyIsBoundedNewestFirstAndScoped() {
        for (i in 1..105) NotificationHistory.record(app, "server|user|$i", "Title $i", "Body")
        val rows = NotificationHistory.list(app, "server|user")
        assertEquals(100, rows.size)
        assertEquals("Title 105", rows.first()["title"])
        assertEquals("Title 6", rows.last()["title"])
        assertTrue(NotificationHistory.list(app, "server|other").isEmpty())
        NotificationHistory.markRead(app, "server|user", "server|user|105")
        NotificationHistory.record(app, "server|user|105", "Title 105", "Body")
        assertEquals(true, NotificationHistory.list(app, "server|user").first()["read"])
    }
}
