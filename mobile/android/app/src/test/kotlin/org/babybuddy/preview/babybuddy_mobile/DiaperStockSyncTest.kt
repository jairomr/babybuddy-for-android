package org.babybuddy.preview.babybuddy_mobile

import android.Manifest
import android.app.*
import android.app.job.JobScheduler
import org.junit.Assert.*
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.Shadows.shadowOf
import org.robolectric.annotation.Config

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [33], application = Application::class)
class DiaperStockSyncTest {
    @Test fun stockEpisodesDeduplicateAndDisappearOnlyWhenServerRemovesThem() {
        val app = RuntimeEnvironment.getApplication()
        shadowOf(app).grantPermissions(Manifest.permission.POST_NOTIFICATIONS)
        Reminders.enable(app, true)
        val generation = DiaperStockSync.generation(app)
        val key = "server|user|diaper:7:3"
        val row = mapOf("key" to key, "kind" to "diaper_stock", "title" to "Diaper inventory", "body" to "Three days", "at" to System.currentTimeMillis()+1000, "expires" to System.currentTimeMillis()+86400000)
        assertNotNull(app.getSystemService(JobScheduler::class.java).getPendingJob(DiaperStockSync.JOB_ID))
        assertTrue(DiaperStockSync.apply(app, generation, mapOf("items" to listOf(row))))
        Reminders.show(app,key)
        Reminders.show(app,key)
        assertEquals(1,app.getSystemService(NotificationManager::class.java).activeNotifications.size)
        DiaperStockSync.apply(app,generation,mapOf("items" to listOf(row)))
        Reminders.show(app,key)
        assertEquals(1,app.getSystemService(NotificationManager::class.java).activeNotifications.size)
        DiaperStockSync.apply(app,generation,mapOf("items" to emptyList<Any>()))
        assertEquals(0,app.getSystemService(NotificationManager::class.java).activeNotifications.size)
        Reminders.clear(app)
        assertFalse(DiaperStockSync.apply(app,generation,mapOf("items" to listOf(row))))
        assertNull(app.getSystemService(JobScheduler::class.java).getPendingJob(DiaperStockSync.JOB_ID))
    }
}
