package dev.minimalreader.minimal_reader

import android.Manifest
import android.app.Activity
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.provider.DocumentsContract
import android.provider.DocumentsContract.Document
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.FileInputStream
import java.nio.ByteBuffer
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors

/**
 * SAF 桥：选书库文件夹 → 拿持久授权 → 扫描 → 全量/区间读字节。
 *
 * 使用 ACTION_OPEN_DOCUMENT_TREE + takePersistableUriPermission，
 * 授权在设备重启后依然有效（只要用户没撤销）。
 */
class MainActivity : FlutterActivity() {
    private val channelName = "minimal_reader/saf"
    private val secretChannelName = "minimal_reader/secrets"
    private val prefsName = "minimal_reader_saf"
    private val keyDir = "saved_dir_uri"
    private val requestPickDir = 1001
    private val requestAllFiles = 1002
    private val requestReadStorage = 1003
    private var pendingPickResult: MethodChannel.Result? = null
    private var pendingPermResult: MethodChannel.Result? = null
    private val ioExecutor: ExecutorService = Executors.newFixedThreadPool(4)
    private val secretStore: AndroidSecretStore by lazy { AndroidSecretStore(this) }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "pickDirectory" -> pickDirectory(result)
                    "savedDirectory" -> result.success(prefs().getString(keyDir, null))
                    "saveDirectory" -> {
                        val dir = call.argument<String>("uri")
                        if (dir.isNullOrEmpty()) {
                            prefs().edit().remove(keyDir).apply()
                        } else {
                            prefs().edit().putString(keyDir, dir).apply()
                        }
                        result.success(null)
                    }
                    "clearDirectory" -> {
                        prefs().edit().remove(keyDir).apply()
                        result.success(null)
                    }
                    "hasAllFilesPermission" -> result.success(hasAllFilesPermission())
                    "requestAllFilesPermission" -> requestAllFilesPermission(result)
                    "downloadDirectoryPath" -> {
                        val dir = Environment.getExternalStoragePublicDirectory(
                            Environment.DIRECTORY_DOWNLOADS
                        )
                        result.success(dir?.absolutePath)
                    }
                    "scan" -> scan(call.argument<String>("uri"), result)
                    "readBytes" -> readBytes(call.argument<String>("uri"), result)
                    "readRange" -> {
                        val uri = call.argument<String>("uri")
                        val offset = (call.argument<Number>("offset"))?.toLong() ?: 0L
                        val length = (call.argument<Number>("length"))?.toInt() ?: 0
                        readRange(uri, offset, length, result)
                    }
                    else -> result.notImplemented()
                }
            }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, secretChannelName)
            .setMethodCallHandler { call, result ->
                val key = call.argument<String>("key")
                if (key.isNullOrEmpty()) {
                    result.error("invalid_key", "键名不能为空", null)
                    return@setMethodCallHandler
                }
                ioExecutor.execute {
                    try {
                        when (call.method) {
                            "read" -> {
                                val value = secretStore.read(key)
                                runOnUiThread { result.success(value) }
                            }
                            "write" -> {
                                val value = call.argument<String>("value")
                                if (value == null) {
                                    secretStore.delete(key)
                                } else {
                                    secretStore.write(key, value)
                                }
                                runOnUiThread { result.success(null) }
                            }
                            "delete" -> {
                                secretStore.delete(key)
                                runOnUiThread { result.success(null) }
                            }
                            else -> runOnUiThread { result.notImplemented() }
                        }
                    } catch (e: Exception) {
                        // 仅返回异常类名，避免任何潜在敏感信息外泄到日志
                        runOnUiThread {
                            result.error("secret_store_error", e.javaClass.simpleName, null)
                        }
                    }
                }
            }
    }

    override fun onDestroy() {
        ioExecutor.shutdownNow()
        super.onDestroy()
    }

    private fun prefs() = getSharedPreferences(prefsName, MODE_PRIVATE)

    private fun pickDirectory(result: MethodChannel.Result) {
        if (pendingPickResult != null) {
            result.error("busy", "选择器已经打开了", null)
            return
        }
        pendingPickResult = result
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT_TREE).apply {
            addFlags(
                Intent.FLAG_GRANT_READ_URI_PERMISSION or
                    Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION or
                    Intent.FLAG_GRANT_PREFIX_URI_PERMISSION
            )
        }
        @Suppress("DEPRECATION")
        startActivityForResult(intent, requestPickDir)
    }

    private fun hasAllFilesPermission(): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            Environment.isExternalStorageManager()
        } else {
            checkSelfPermission(Manifest.permission.READ_EXTERNAL_STORAGE) ==
                PackageManager.PERMISSION_GRANTED
        }
    }

    private fun requestAllFilesPermission(result: MethodChannel.Result) {
        if (hasAllFilesPermission()) {
            result.success(true)
            return
        }
        if (pendingPermResult != null) {
            result.error("busy", "权限申请正在进行中", null)
            return
        }
        pendingPermResult = result
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            try {
                val intent = Intent(
                    Settings.ACTION_MANAGE_APP_ALL_FILES_ACCESS_PERMISSION,
                    Uri.parse("package:$packageName")
                )
                @Suppress("DEPRECATION")
                startActivityForResult(intent, requestAllFiles)
            } catch (_: Exception) {
                try {
                    val fallback = Intent(Settings.ACTION_MANAGE_ALL_FILES_ACCESS_PERMISSION)
                    @Suppress("DEPRECATION")
                    startActivityForResult(fallback, requestAllFiles)
                } catch (_: Exception) {
                    pendingPermResult = null
                    result.success(false)
                }
            }
        } else {
            requestPermissions(
                arrayOf(Manifest.permission.READ_EXTERNAL_STORAGE),
                requestReadStorage
            )
        }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == requestAllFiles) {
            val res = pendingPermResult ?: return
            pendingPermResult = null
            res.success(hasAllFilesPermission())
            return
        }
        if (requestCode != requestPickDir) return
        val result = pendingPickResult ?: return
        pendingPickResult = null

        val uri = data?.data
        if (resultCode != Activity.RESULT_OK || uri == null) {
            result.success(null)
            return
        }
        try {
            contentResolver.takePersistableUriPermission(
                uri,
                Intent.FLAG_GRANT_READ_URI_PERMISSION
            )
            prefs().edit().putString(keyDir, uri.toString()).apply()
            result.success(uri.toString())
        } catch (e: SecurityException) {
            result.error("grant_failed", "无法持久化目录权限：${e.message}", null)
        }
    }

    @Deprecated("Deprecated in Java")
    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != requestReadStorage) return
        val res = pendingPermResult ?: return
        pendingPermResult = null
        val granted = grantResults.isNotEmpty() &&
            grantResults[0] == PackageManager.PERMISSION_GRANTED
        res.success(granted)
    }

    private fun scan(uriString: String?, result: MethodChannel.Result) {
        if (uriString.isNullOrEmpty()) {
            result.error("no_uri", "目录 URI 为空", null)
            return
        }
        val treeUri = Uri.parse(uriString)
        ioExecutor.execute {
            try {
                val files = ArrayList<HashMap<String, Any?>>()
                val rootId = DocumentsContract.getTreeDocumentId(treeUri)
                val childrenUri =
                    DocumentsContract.buildChildDocumentsUriUsingTree(treeUri, rootId)
                collect(treeUri, childrenUri, files, depth = 0)
                runOnUiThread { result.success(files) }
            } catch (e: Exception) {
                runOnUiThread { result.error("scan_failed", e.toString(), null) }
            }
        }
    }

    private fun collect(
        treeUri: Uri,
        childrenUri: Uri,
        out: MutableList<HashMap<String, Any?>>,
        depth: Int
    ) {
        if (depth > 8) return
        val projection = arrayOf(
            Document.COLUMN_DOCUMENT_ID,
            Document.COLUMN_DISPLAY_NAME,
            Document.COLUMN_MIME_TYPE,
            Document.COLUMN_SIZE,
            Document.COLUMN_LAST_MODIFIED
        )
        contentResolver.query(childrenUri, projection, null, null, null)?.use { cursor ->
            while (cursor.moveToNext()) {
                val docId = cursor.getString(0) ?: continue
                val name = cursor.getString(1) ?: continue
                val mime = cursor.getString(2)
                val size = if (cursor.isNull(3)) 0L else cursor.getLong(3)
                val modified = if (cursor.isNull(4)) 0L else cursor.getLong(4)

                if (mime == Document.MIME_TYPE_DIR) {
                    val childUri =
                        DocumentsContract.buildChildDocumentsUriUsingTree(treeUri, docId)
                    collect(treeUri, childUri, out, depth + 1)
                } else if (name.lowercase().endsWith(".txt")) {
                    val docUri = DocumentsContract.buildDocumentUriUsingTree(treeUri, docId)
                    out.add(
                        hashMapOf(
                            "name" to name,
                            "uri" to docUri.toString(),
                            "size" to size,
                            "modified" to modified
                        )
                    )
                }
            }
        }
    }

    private fun readBytes(uriString: String?, result: MethodChannel.Result) {
        if (uriString.isNullOrEmpty()) {
            result.error("no_uri", "文件 URI 为空", null)
            return
        }
        val uri = Uri.parse(uriString)
        ioExecutor.execute {
            try {
                val bytes = contentResolver.openInputStream(uri)?.use { it.readBytes() }
                runOnUiThread {
                    if (bytes != null) result.success(bytes)
                    else result.error("read_failed", "无法打开文件流", null)
                }
            } catch (e: Exception) {
                runOnUiThread { result.error("read_failed", e.toString(), null) }
            }
        }
    }

    /**
     * 按字节区间 `[offset, offset + length)` 读取，优先使用 FileChannel 随机 seek，
     * 对不支持 seek 的流式 DocumentProvider 自动回落为 skip + 分块读取。
     */
    private fun readRange(
        uriString: String?,
        offset: Long,
        length: Int,
        result: MethodChannel.Result
    ) {
        if (uriString.isNullOrEmpty()) {
            result.error("no_uri", "文件 URI 为空", null)
            return
        }
        if (offset < 0 || length <= 0) {
            result.success(ByteArray(0))
            return
        }
        val uri = Uri.parse(uriString)
        ioExecutor.execute {
            try {
                val bytes = readRangeViaChannel(uri, offset, length)
                    ?: readRangeViaStream(uri, offset, length)
                runOnUiThread {
                    if (bytes != null) result.success(bytes)
                    else result.error("read_failed", "无法打开文件流", null)
                }
            } catch (e: Exception) {
                runOnUiThread { result.error("read_failed", e.toString(), null) }
            }
        }
    }

    private fun readRangeViaChannel(uri: Uri, offset: Long, length: Int): ByteArray? {
        return try {
            contentResolver.openFileDescriptor(uri, "r")?.use { pfd ->
                FileInputStream(pfd.fileDescriptor).channel.use { channel ->
                    val size = channel.size()
                    if (offset >= size) return ByteArray(0)
                    val toRead = minOf(length.toLong(), size - offset).toInt()
                    val buf = ByteBuffer.allocate(toRead)
                    var pos = offset
                    while (buf.hasRemaining()) {
                        val n = channel.read(buf, pos)
                        if (n <= 0) break
                        pos += n
                    }
                    if (buf.position() == toRead) buf.array()
                    else buf.array().copyOf(buf.position())
                }
            }
        } catch (_: Exception) {
            null
        }
    }

    private fun readRangeViaStream(uri: Uri, offset: Long, length: Int): ByteArray? {
        return contentResolver.openInputStream(uri)?.use { stream ->
            var remaining = offset
            val skipBuf = ByteArray(16 * 1024)
            while (remaining > 0) {
                val skipped = stream.skip(remaining)
                if (skipped > 0) {
                    remaining -= skipped
                } else {
                    val r = stream.read(skipBuf, 0, minOf(skipBuf.size.toLong(), remaining).toInt())
                    if (r <= 0) return ByteArray(0)
                    remaining -= r
                }
            }
            val out = ByteArrayOutputStream(minOf(length, 64 * 1024))
            var left = length
            while (left > 0) {
                val r = stream.read(skipBuf, 0, minOf(skipBuf.size, left))
                if (r <= 0) break
                out.write(skipBuf, 0, r)
                left -= r
            }
            out.toByteArray()
        }
    }
}
