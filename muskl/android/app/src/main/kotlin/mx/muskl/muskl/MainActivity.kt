package mx.muskl.muskl

import android.app.NotificationChannel
import android.app.Notification
import android.app.NotificationManager
import android.content.pm.PackageManager
import android.os.Build
import android.Manifest
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.android.FlutterActivity
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val notificationChannelId = "muskl_notifications"

    override fun onCreate(savedInstanceState: android.os.Bundle?) {
        super.onCreate(savedInstanceState)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                notificationChannelId,
                "Avisos de MUSKL",
                NotificationManager.IMPORTANCE_HIGH,
            ).apply {
                description = "Avisos del gimnasio y recordatorios de MUSKL."
            }
            getSystemService(NotificationManager::class.java)
                .createNotificationChannel(channel)
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "mx.muskl.muskl/notifications",
        ).setMethodCallHandler { call, result ->
            if (call.method != "show") {
                result.notImplemented()
                return@setMethodCallHandler
            }

            if (Build.VERSION.SDK_INT >= 33 &&
                checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) !=
                    PackageManager.PERMISSION_GRANTED
            ) {
                result.success(false)
                return@setMethodCallHandler
            }

            val title = call.argument<String>("title") ?: "MUSKL"
            val body = call.argument<String>("body") ?: "Tienes un aviso nuevo."
            val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                Notification.Builder(this, notificationChannelId)
            } else {
                Notification.Builder(this)
                    .setPriority(Notification.PRIORITY_HIGH)
            }
            val notification = builder
                .setSmallIcon(applicationInfo.icon)
                .setContentTitle(title)
                .setContentText(body)
                .setStyle(Notification.BigTextStyle().bigText(body))
                .setAutoCancel(true)
                .build()
            getSystemService(NotificationManager::class.java)
                .notify((System.currentTimeMillis() % Int.MAX_VALUE).toInt(), notification)
            result.success(true)
        }
    }
}
