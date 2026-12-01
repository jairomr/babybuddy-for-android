package org.babybuddy.preview.babybuddy_mobile

import android.Manifest
import android.app.Application
import android.content.Context
import org.junit.Assert.*
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [33], application = Application::class, qualifiers = "en")
class ReminderLanguageTest {
    @Test fun reminderUsesSavedLanguageInsteadOfDeviceLanguage() {
        val app = RuntimeEnvironment.getApplication()
        Reminders.clear(app)
        shadowOf(app).grantPermissions(Manifest.permission.POST_NOTIFICATIONS)
        val preferences = app.getSharedPreferences("app_language", Context.MODE_PRIVATE)
        preferences.edit().putString("tag", "pt-BR").commit()
        try {
            Reminders.enable(app, true)
            val key = "server|user|countdowns|language"
            Reminders.replace(app, mapOf("items" to listOf(mapOf("key" to key, "kind" to "countdowns", "title" to "Test", "body" to "Child", "at" to System.currentTimeMillis() + 1000, "expires" to System.currentTimeMillis() + 60000)), "until" to 0, "syncedAt" to 0))
            Reminders.show(app, key)
            assertEquals("Tempo da contagem encerrado: Test", NotificationHistory.list(app, "server|user").single()["title"])
        } finally {
            preferences.edit().clear().commit()
            Reminders.clear(app)
        }
    }
}
