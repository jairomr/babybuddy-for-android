package org.babybuddy.preview.babybuddy_mobile

import android.app.Activity
import android.content.Intent
import android.content.pm.PackageInfo
import android.content.pm.PackageManager
import android.net.Uri
import android.provider.Settings
import androidx.core.content.FileProvider
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.security.MessageDigest

object AppUpdates {
    private fun hex(bytes: ByteArray) = bytes.joinToString("") { "%02x".format(it) }
    private fun certificate(info: PackageInfo): String {
        val signers = info.signingInfo?.apkContentsSigners ?: error("Missing signer")
        require(signers.size == 1)
        return hex(MessageDigest.getInstance("SHA-256").digest(signers[0].toByteArray()))
    }
    @Suppress("DEPRECATION")
    fun installed(activity: Activity): PackageInfo = activity.packageManager.getPackageInfo(activity.packageName, PackageManager.GET_SIGNING_CERTIFICATES)

    @Suppress("DEPRECATION")
    fun verify(activity: Activity, file: File, hash: String, size: Long, version: Long) {
        require(file.parentFile?.canonicalFile == File(activity.cacheDir, "app-updates").canonicalFile)
        require(file.length() == size && size in 1..(200L * 1024 * 1024))
        val digest = MessageDigest.getInstance("SHA-256")
        file.inputStream().use { stream ->
            val buffer = ByteArray(65536)
            while (true) {
                val count = stream.read(buffer)
                if (count < 0) break
                digest.update(buffer, 0, count)
            }
        }
        require(hex(digest.digest()) == hash)
        val current = installed(activity)
        val update = activity.packageManager.getPackageArchiveInfo(file.path, PackageManager.GET_SIGNING_CERTIFICATES) ?: error("Invalid APK")
        require(update.packageName == activity.packageName)
        require(update.longVersionCode == version && version > current.longVersionCode)
        require(certificate(update) == certificate(current))
    }

    fun handle(activity: Activity, call: MethodCall, result: MethodChannel.Result) {
        try {
            when (call.method) {
                "installed" -> {
                    val info = installed(activity)
                    result.success(mapOf("version_code" to info.longVersionCode, "version_name" to info.versionName, "certificate_sha256" to certificate(info)))
                }
                "permission" -> result.success(activity.packageManager.canRequestPackageInstalls())
                "settings" -> {
                    activity.startActivity(Intent(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES, Uri.parse("package:${activity.packageName}")))
                    result.success(null)
                }
                "install" -> {
                    val file = File(call.argument<String>("path")!!)
                    val hash = call.argument<String>("sha256")!!
                    val size = call.argument<Number>("size")!!.toLong()
                    val version = call.argument<Number>("version_code")!!.toLong()
                    // Hashing an APK must never block Flutter's UI thread.
                    Thread {
                        try {
                            verify(activity, file, hash, size, version)
                            activity.runOnUiThread {
                                try {
                                    require(activity.packageManager.canRequestPackageInstalls())
                                    val uri = FileProvider.getUriForFile(activity, "${activity.packageName}.note-files", file)
                                    activity.startActivity(Intent(Intent.ACTION_VIEW).setDataAndType(uri, "application/vnd.android.package-archive").addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION))
                                    result.success(null)
                                } catch (_: Exception) { result.error("install_failed", "Unable to open installer", null) }
                            }
                        } catch (_: Exception) { activity.runOnUiThread { result.error("invalid_update", "APK validation failed", null) } }
                    }.start()
                }
                else -> result.notImplemented()
            }
        } catch (_: Exception) { result.error("update_failed", "Unable to access app updates", null) }
    }
}
