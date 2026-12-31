package com.karimov.qubrix

import android.app.Activity
import android.content.ClipData
import android.content.ClipboardManager
import android.content.ContentValues
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.MediaStore
import android.provider.Settings
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import kotlin.concurrent.thread

class QrImageProvider : FileProvider()

class MainActivity : FlutterActivity() {
    private val createDocument = 4107
    private var pending: Pair<ByteArray, MethodChannel.Result>? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "qubrix/media")
            .setMethodCallHandler { call, result ->
                if (call.method == "settings") {
                    startActivity(Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                        Uri.parse("package:$packageName")))
                    result.success(true)
                    return@setMethodCallHandler
                }
                val png = call.arguments as? ByteArray
                if (png == null) {
                    result.error("invalid", "Expected a PNG", null)
                    return@setMethodCallHandler
                }
                val name = "Qubrix-${System.currentTimeMillis()}.png"
                when (call.method) {
                    "copy" -> write(result) {
                        val dir = File(cacheDir, "qr-clipboard").apply { mkdirs() }
                        val expiry = System.currentTimeMillis() - 86_400_000L
                        dir.listFiles()?.filter { it.lastModified() < expiry }?.forEach { it.delete() }
                        val file = File(dir, name).apply { writeBytes(png) }
                        val uri = FileProvider.getUriForFile(this, "$packageName.clipboard", file)
                        getSystemService(ClipboardManager::class.java)
                            .setPrimaryClip(ClipData.newUri(contentResolver, "Qubrix", uri))
                    }
                    "save" -> if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                        write(result) {
                            val values = ContentValues().apply {
                                put(MediaStore.Images.Media.DISPLAY_NAME, name)
                                put(MediaStore.Images.Media.MIME_TYPE, "image/png")
                                put(MediaStore.Images.Media.RELATIVE_PATH, "Pictures/Qubrix")
                                put(MediaStore.Images.Media.IS_PENDING, 1)
                            }
                            val uri = checkNotNull(contentResolver.insert(
                                MediaStore.Images.Media.EXTERNAL_CONTENT_URI, values))
                            try {
                                writePng(uri, png)
                                values.clear()
                                values.put(MediaStore.Images.Media.IS_PENDING, 0)
                                check(contentResolver.update(uri, values, null, null) > 0)
                            } catch (error: Exception) {
                                contentResolver.delete(uri, null, null)
                                throw error
                            }
                        }
                    } else {
                        // The system picker grants access only to the selected file.
                        val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                            addCategory(Intent.CATEGORY_OPENABLE)
                            type = "image/png"
                            putExtra(Intent.EXTRA_TITLE, name)
                        }
                        if (pending != null || intent.resolveActivity(packageManager) == null) {
                            result.error("picker", "File picker unavailable", null)
                        } else {
                            pending = Pair(png, result)
                            startActivityForResult(intent, createDocument)
                        }
                    }
                    else -> result.notImplemented()
                }
            }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode != createDocument) {
            super.onActivityResult(requestCode, resultCode, data)
            return
        }
        val (png, result) = pending ?: return
        pending = null
        val uri = data?.data
        if (uri == null || resultCode != Activity.RESULT_OK) result.success(false)
        else write(result) { writePng(uri, png) }
    }

    private fun writePng(uri: Uri, png: ByteArray) {
        checkNotNull(contentResolver.openOutputStream(uri)).use { it.write(png) }
    }

    private fun write(result: MethodChannel.Result, operation: () -> Unit) {
        thread {
            try {
                operation()
                runOnUiThread { result.success(true) }
            } catch (error: Exception) {
                runOnUiThread { result.error("media", error.message, null) }
            }
        }
    }
}
