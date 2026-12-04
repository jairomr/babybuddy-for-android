package org.babybuddy.preview.babybuddy_mobile

import android.app.Activity
import android.provider.Settings
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import org.junit.Assert.*
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.Robolectric
import org.robolectric.RobolectricTestRunner
import org.robolectric.Shadows
import org.robolectric.annotation.Config
import java.io.File

@RunWith(RobolectricTestRunner::class)
@Config(sdk = [33], application = android.app.Application::class)
class AppUpdatesTest {
    @Test fun permissionAndSettingsUseAndroidInstallationSource() {
        val controller = Robolectric.buildActivity(Activity::class.java).setup()
        val activity = controller.get()
        var value: Any? = null
        var failure: String? = null
        val result = object : MethodChannel.Result {
            override fun success(result: Any?) { value = result }
            override fun error(code: String, message: String?, details: Any?) { failure = code }
            override fun notImplemented() { failure = "not_implemented" }
        }
        AppUpdates.handle(activity, MethodCall("permission", null), result)
        assertEquals(false, value)
        AppUpdates.handle(activity, MethodCall("settings", null), result)
        val intent = Shadows.shadowOf(activity).nextStartedActivity
        assertEquals(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES, intent.action)
        assertEquals("package:${activity.packageName}", intent.data.toString())
        AppUpdates.handle(activity, MethodCall("other", null), result)
        assertEquals("not_implemented", failure)
        AppUpdates.handle(activity, MethodCall("install", emptyMap<String, Any>()), result)
        assertEquals("update_failed", failure)
        controller.pause().stop().destroy()
    }
    @Test fun rejectsOutsideFilesSizeAndHashBeforeReadingPackage() {
        val controller = Robolectric.buildActivity(Activity::class.java).setup()
        val activity = controller.get()
        val directory = File(activity.cacheDir, "app-updates").apply { mkdirs() }
        val file = File(directory, "update.apk").apply { writeText("apk") }
        for ((candidate, size, hash) in listOf(
            Triple(File(activity.cacheDir, "outside.apk"), 3L, "bad"),
            Triple(file, 4L, "bad"), Triple(file, 3L, "bad")
        )) {
            try { AppUpdates.verify(activity, candidate, hash, size, 38); fail("Expected rejection") }
            catch (_: IllegalArgumentException) {}
        }
        file.delete()
        controller.pause().stop().destroy()
    }
}
