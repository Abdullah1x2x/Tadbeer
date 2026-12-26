package org.tadbeer.quran

import android.app.*
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.net.URL
import java.util.concurrent.Executors
import javax.net.ssl.HttpsURLConnection

// The Activity and Flutter engine may disappear when the task is dismissed.
class SurahDownloadService : Service() {
    private class Transfer(val reply: MethodChannel.Result) {
        @Volatile var cancelled = false
        @Volatile var connection: HttpsURLConnection? = null
    }

    companion object {
        var visible = false
        private const val CHANNEL = "recitation_downloads"
        private const val ACTIVE = 720000
        private val transfers = mutableMapOf<String, Transfer>()

        fun start(context: Context, call: MethodCall, result: MethodChannel.Result) {
            val key = call.argument<String>("key")!!
            if (key in transfers) return result.success(false)
            val intent = Intent(context, SurahDownloadService::class.java)
            for (name in listOf("key", "base", "title", "complete", "failed", "channel")) {
                intent.putExtra(name, call.argument<String>(name)!!)
            }
            intent.putExtra("ids", call.argument<List<Int>>("ids")!!.toIntArray())
            transfers[key] = Transfer(result)
            try {
                if (Build.VERSION.SDK_INT >= 26) context.startForegroundService(intent)
                else context.startService(intent)
            } catch (e: Exception) {
                transfers.remove(key)
                result.error("start", e.message, null)
            }
        }

        fun cancel(key: String) {
            transfers[key]?.let {
                it.cancelled = true
                it.connection?.disconnect()
            }
        }
    }

    private val worker = Executors.newFixedThreadPool(3)
    private val main = Handler(Looper.getMainLooper())
    private val manager by lazy { getSystemService(NotificationManager::class.java) }
    override fun onBind(intent: Intent?) = null

    @Suppress("DEPRECATION")
    private fun notice(title: String): Notification.Builder {
        val builder = if (Build.VERSION.SDK_INT >= 26) Notification.Builder(this, CHANNEL)
                      else Notification.Builder(this)
        val open = PendingIntent.getActivity(this, 0, Intent(this, MainActivity::class.java),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)
        return builder.setSmallIcon(R.drawable.ic_stat_tadbeer).setContentTitle(title)
            .setContentIntent(open).setOnlyAlertOnce(true)
    }

    override fun onStartCommand(intent: Intent, flags: Int, startId: Int): Int {
        val key = intent.getStringExtra("key")!!
        val title = intent.getStringExtra("title")!!
        val ids = intent.getIntArrayExtra("ids")!!
        if (Build.VERSION.SDK_INT >= 26) {
            manager.createNotificationChannel(NotificationChannel(CHANNEL,
                intent.getStringExtra("channel")!!, NotificationManager.IMPORTANCE_LOW))
        }
        val progress = notice(title).setOngoing(true)
        startForeground(ACTIVE, progress.setProgress(ids.size, 0, false).build())
        val task = transfers.getValue(key)
        worker.execute {
            val ok = runCatching {
                val folder = File(filesDir, "recitations/" + key.substringBefore(':'))
                folder.mkdirs()
                val base = intent.getStringExtra("base")!!
                ids.forEachIndexed { index, id ->
                    check(!task.cancelled)
                    val file = File(folder, "$id.mp3")
                    if (!file.exists()) fetch(task, URL("$base$id.mp3"), file)
                    main.post {
                        if (transfers.size == 1 && transfers[key] === task) {
                            manager.notify(ACTIVE, progress.setProgress(ids.size, index + 1, false).build())
                        }
                    }
                }
            }.isSuccess
            main.post {
                transfers.remove(key)
                if (!visible && !task.cancelled) {
                    val text = intent.getStringExtra(if (ok) "complete" else "failed")
                    manager.notify(key, ACTIVE + 1, notice(text!!).setContentText(title)
                        .setAutoCancel(true).build())
                }
                task.reply.success(ok && !task.cancelled)
                if (transfers.isEmpty()) {
                    stopForeground(STOP_FOREGROUND_REMOVE)
                    stopSelf()
                }
            }
        }
        return START_NOT_STICKY
    }

    private fun fetch(task: Transfer, url: URL, file: File) {
        require(url.host == "cdn.islamic.network")
        val http = url.openConnection() as HttpsURLConnection
        task.connection = http
        val part = File.createTempFile("audio", ".part", file.parentFile)
        try {
            http.connectTimeout = 20000
            http.readTimeout = 30000
            http.instanceFollowRedirects = false
            check(http.responseCode == 200)
            http.inputStream.use { input ->
                part.outputStream().use { output ->
                    val buffer = ByteArray(32768)
                    var size = 0
                    while (true) {
                        check(!task.cancelled)
                        val n = input.read(buffer)
                        if (n < 0) break
                        size += n
                        check(size <= 32 * 1024 * 1024)
                        output.write(buffer, 0, n)
                    }
                    check(size > 0 && (http.contentLength < 0 || size == http.contentLength))
                }
            }
            check(!task.cancelled && (file.exists() || part.renameTo(file)))
        } finally {
            part.delete()
            task.connection = null
            http.disconnect()
        }
    }

    override fun onDestroy() {
        worker.shutdownNow()
        super.onDestroy()
    }
}
