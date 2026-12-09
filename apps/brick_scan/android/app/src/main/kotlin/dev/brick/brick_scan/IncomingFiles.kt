package dev.brick.brick_scan

import android.content.ContentResolver
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.ImageDecoder
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.OpenableColumns
import androidx.core.content.IntentCompat
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.InputStream
import java.io.OutputStream
import java.util.UUID
import java.util.concurrent.Executors

class IncomingFiles(private val context: Context) {
    private enum class Kind { PICTURE, PDF }

    private val main = Handler(Looper.getMainLooper())
    private val worker = Executors.newSingleThreadExecutor()
    private val waiting = ArrayDeque<Map<String, Any>>()
    private var channel: MethodChannel? = null
    private val root get() = File(context.cacheDir, DIRECTORY)

    fun attach(messenger: BinaryMessenger) {
        channel = MethodChannel(messenger, CHANNEL).also {
            it.setMethodCallHandler { call, result ->
                when (call.method) {
                    "take" -> result.success(waiting.removeFirstOrNull())
                    "discard" -> {
                        discard(call.arguments as? String)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
        }
    }

    fun sweep() {
        worker.execute { root.deleteRecursively() }
    }

    fun accept(intent: Intent?) {
        if (intent == null || intent.action !in ACTIONS) return
        if (intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0) return
        val uris = urisOf(intent)
        val id = UUID.randomUUID().toString()
        worker.execute {
            val items = when {
                uris.isEmpty() -> listOf(refused(UNREADABLE))
                uris.size > MAX_PICTURES -> listOf(refused(TOO_MANY))
                else -> uris.mapIndexed { index, uri -> receive(uri, File(root, id), index) }
            }
            main.post {
                waiting.addLast(mapOf("id" to id, "items" to items))
                channel?.invokeMethod("arrived", null)
            }
        }
    }

    private fun discard(id: String?) {
        if (id == null || !ID.matches(id)) return
        worker.execute { File(root, id).deleteRecursively() }
    }

    private fun urisOf(intent: Intent): List<Uri> = when (intent.action) {
        Intent.ACTION_VIEW -> listOfNotNull(intent.data)
        Intent.ACTION_SEND ->
            listOfNotNull(IntentCompat.getParcelableExtra(intent, Intent.EXTRA_STREAM, Uri::class.java))
        Intent.ACTION_SEND_MULTIPLE ->
            IntentCompat.getParcelableArrayListExtra(intent, Intent.EXTRA_STREAM, Uri::class.java).orEmpty()
        else -> emptyList()
    }

    private fun receive(uri: Uri, directory: File, index: Int): Map<String, Any> {
        val target = File(directory, "$index")
        return try {
            val source = open(uri) ?: return refused(UNREADABLE)
            directory.mkdirs()
            val whole = source.use { input -> target.outputStream().use { output -> copy(input, output) } }
            if (whole) sorted(target, nameOf(uri)) else refusedAfterDeleting(target, TOO_LARGE)
        } catch (failure: Exception) {
            refusedAfterDeleting(target, UNREADABLE)
        } catch (failure: OutOfMemoryError) {
            refusedAfterDeleting(target, UNSUPPORTED)
        }
    }

    private fun sorted(target: File, name: String): Map<String, Any> = when (kindOf(target)) {
        Kind.PDF -> kept(target, name)
        Kind.PICTURE ->
            if (target.length() > MAX_PICTURE_BYTES) refusedAfterDeleting(target, TOO_LARGE) else kept(target, name)
        null -> when {
            target.length() > MAX_PICTURE_BYTES -> refusedAfterDeleting(target, UNSUPPORTED)
            else -> redrawn(target)?.let { kept(it, name) } ?: refusedAfterDeleting(target, UNSUPPORTED)
        }
    }

    private fun open(uri: Uri): InputStream? = when (uri.scheme) {
        ContentResolver.SCHEME_CONTENT -> {
            val authority = uri.authority ?: return null
            val owner = context.packageManager.resolveContentProvider(authority, 0)?.packageName
            if (owner == context.packageName) null else context.contentResolver.openInputStream(uri)
        }
        ContentResolver.SCHEME_FILE -> {
            val file = File(uri.path ?: return null).canonicalFile
            if (isOurs(file)) null else file.inputStream()
        }
        else -> null
    }

    private fun isOurs(file: File): Boolean {
        val own = listOfNotNull(context.dataDir, context.externalCacheDir?.parentFile) +
            context.getExternalFilesDirs(null).mapNotNull { it?.parentFile }
        return own.any { file.startsWith(it.canonicalFile) }
    }

    private fun copy(input: InputStream, output: OutputStream): Boolean {
        val buffer = ByteArray(BUFFER_BYTES)
        var total = 0L
        while (true) {
            val read = input.read(buffer)
            if (read < 0) return true
            total += read
            if (total > MAX_PDF_BYTES) return false
            output.write(buffer, 0, read)
        }
    }

    private fun nameOf(uri: Uri): String {
        val shown = if (uri.scheme == ContentResolver.SCHEME_CONTENT) {
            context.contentResolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)?.use {
                if (it.moveToFirst() && !it.isNull(0)) it.getString(0) else null
            }
        } else {
            null
        }
        return (shown ?: uri.lastPathSegment.orEmpty()).take(MAX_NAME_LENGTH)
    }

    private fun kindOf(file: File): Kind? {
        val head = ByteArray(HEAD_BYTES)
        val length = file.inputStream().use { it.read(head) }
        return when {
            startsWith(head, length, JPEG) || startsWith(head, length, PNG) -> Kind.PICTURE
            (0..length - PDF.size).any { at -> PDF.indices.all { head[at + it] == PDF[it] } } -> Kind.PDF
            else -> null
        }
    }

    private fun startsWith(head: ByteArray, length: Int, mark: ByteArray): Boolean =
        length >= mark.size && mark.indices.all { head[it] == mark[it] }

    private fun redrawn(source: File): File? {
        val bitmap = try {
            decode(source)
        } catch (failure: Exception) {
            null
        } ?: return null
        val target = File(source.parentFile, "${source.name}.jpg")
        val written = target.outputStream().use { bitmap.compress(Bitmap.CompressFormat.JPEG, JPEG_QUALITY, it) }
        bitmap.recycle()
        source.delete()
        if (!written || target.length() > MAX_PICTURE_BYTES) {
            target.delete()
            return null
        }
        return target
    }

    private fun decode(source: File): Bitmap? {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
            return ImageDecoder.decodeBitmap(ImageDecoder.createSource(source)) { decoder, info, _ ->
                decoder.allocator = ImageDecoder.ALLOCATOR_SOFTWARE
                decoder.setTargetSampleSize(sampleFor(info.size.width, info.size.height))
            }
        }
        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        BitmapFactory.decodeFile(source.path, bounds)
        if (bounds.outWidth <= 0 || bounds.outHeight <= 0) return null
        val options = BitmapFactory.Options().apply { inSampleSize = sampleFor(bounds.outWidth, bounds.outHeight) }
        return BitmapFactory.decodeFile(source.path, options)
    }

    private fun sampleFor(width: Int, height: Int): Int {
        var sample = 1
        while (width.toLong() / sample * (height.toLong() / sample) > MAX_PIXELS) sample *= 2
        return sample
    }

    private fun kept(file: File, name: String): Map<String, Any> = mapOf("path" to file.path, "name" to name)

    private fun refused(reason: String): Map<String, Any> = mapOf("refused" to reason)

    private fun refusedAfterDeleting(file: File, reason: String): Map<String, Any> {
        file.delete()
        return refused(reason)
    }

    private companion object {
        const val CHANNEL = "dev.brick.brick_scan/incoming"
        const val DIRECTORY = "incoming"
        const val UNREADABLE = "unreadable"
        const val UNSUPPORTED = "unsupported"
        const val TOO_LARGE = "too_large"
        const val TOO_MANY = "too_many"
        const val MAX_PDF_BYTES = 200L * 1024 * 1024
        const val MAX_PICTURE_BYTES = 50_000_000L
        const val MAX_PICTURES = 200
        const val MAX_PIXELS = 24_000_000L
        const val MAX_NAME_LENGTH = 255
        const val BUFFER_BYTES = 64 * 1024
        const val HEAD_BYTES = 1024
        const val JPEG_QUALITY = 92
        val ACTIONS = setOf(Intent.ACTION_VIEW, Intent.ACTION_SEND, Intent.ACTION_SEND_MULTIPLE)
        val ID = Regex("[0-9a-f]{8}(-[0-9a-f]{4}){3}-[0-9a-f]{12}")
        val JPEG = byteArrayOf(0xFF.toByte(), 0xD8.toByte(), 0xFF.toByte())
        val PNG = byteArrayOf(0x89.toByte(), 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A)
        val PDF = byteArrayOf(0x25, 0x50, 0x44, 0x46, 0x2D)
    }
}
