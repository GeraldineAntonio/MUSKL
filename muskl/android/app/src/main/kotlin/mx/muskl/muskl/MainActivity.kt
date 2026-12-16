package mx.muskl.muskl

import android.app.NotificationChannel
import android.app.Notification
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.pm.PackageManager
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import android.Manifest
import androidx.core.content.FileProvider
import androidx.core.app.ActivityCompat
import java.io.File
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.android.FlutterActivity
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val notificationChannelId = "muskl_notifications"
    private val cameraPermissionRequestCode = 7412
    private val locationPermissionRequestCode = 7413
    private var pendingPermissionResult: MethodChannel.Result? = null
    private var nativeNotificationChannel: MethodChannel? = null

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
            "mx.muskl.muskl/permissions",
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "isFreshInstall" -> {
                    val info = packageManager.getPackageInfo(packageName, 0)
                    result.success(info.firstInstallTime == info.lastUpdateTime)
                }
                "isCameraPermissionGranted" -> result.success(
                    checkSelfPermission(Manifest.permission.CAMERA) ==
                        PackageManager.PERMISSION_GRANTED,
                )
                "isLocationPermissionGranted" -> result.success(
                    checkSelfPermission(Manifest.permission.ACCESS_COARSE_LOCATION) ==
                        PackageManager.PERMISSION_GRANTED ||
                        checkSelfPermission(Manifest.permission.ACCESS_FINE_LOCATION) ==
                        PackageManager.PERMISSION_GRANTED,
                )
                "requestCameraPermission" -> {
                    if (checkSelfPermission(Manifest.permission.CAMERA) ==
                        PackageManager.PERMISSION_GRANTED
                    ) {
                        result.success(true)
                    } else if (pendingPermissionResult != null) {
                        result.error(
                            "PERMISSION_IN_PROGRESS",
                            "La solicitud ya está abierta.",
                            null,
                        )
                    } else {
                        pendingPermissionResult = result
                        ActivityCompat.requestPermissions(
                            this,
                            arrayOf(Manifest.permission.CAMERA),
                            cameraPermissionRequestCode,
                        )
                    }
                }
                "requestLocationPermission" -> {
                    if (checkSelfPermission(Manifest.permission.ACCESS_COARSE_LOCATION) ==
                            PackageManager.PERMISSION_GRANTED ||
                        checkSelfPermission(Manifest.permission.ACCESS_FINE_LOCATION) ==
                            PackageManager.PERMISSION_GRANTED
                    ) {
                        result.success(true)
                    } else if (pendingPermissionResult != null) {
                        result.error(
                            "PERMISSION_IN_PROGRESS",
                            "La solicitud ya está abierta.",
                            null,
                        )
                    } else {
                        pendingPermissionResult = result
                        ActivityCompat.requestPermissions(
                            this,
                            arrayOf(
                                Manifest.permission.ACCESS_COARSE_LOCATION,
                                Manifest.permission.ACCESS_FINE_LOCATION,
                            ),
                            locationPermissionRequestCode,
                        )
                    }
                }
                "openAppSettings" -> {
                    startActivity(Intent(
                        Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                        Uri.fromParts("package", packageName, null),
                    ))
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }

        nativeNotificationChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "mx.muskl.muskl/notifications",
        )
        nativeNotificationChannel?.setMethodCallHandler { call, result ->
            if (call.method == "getOpenedNotification") {
                val values = notificationData(intent)
                values?.keys?.forEach { intent.removeExtra("muskl_$it") }
                result.success(values)
                return@setMethodCallHandler
            }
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
            val notificationId = (System.currentTimeMillis() % Int.MAX_VALUE).toInt()
            val openIntent = Intent(this, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP
                putExtra("muskl_kind", call.argument<String>("kind"))
                putExtra("muskl_notification_id", call.argument<String>("notification_id"))
                putExtra("muskl_announcement_id", call.argument<String>("announcement_id"))
            }
            val pendingIntent = PendingIntent.getActivity(
                this,
                notificationId,
                openIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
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
                .setContentIntent(pendingIntent)
                .setAutoCancel(true)
                .build()
            getSystemService(NotificationManager::class.java)
                .notify(notificationId, notification)
            result.success(true)
        }

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "mx.muskl.muskl/app_updates",
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "getInstalledVersion" -> {
                    val info = packageManager.getPackageInfo(packageName, 0)
                    val buildNumber = if (Build.VERSION.SDK_INT >= 28) {
                        info.longVersionCode
                    } else {
                        @Suppress("DEPRECATION")
                        info.versionCode.toLong()
                    }
                    result.success(mapOf(
                        "version" to info.versionName,
                        "buildNumber" to buildNumber.toString(),
                    ))
                }
                "getCacheDirectory" -> result.success(cacheDir.absolutePath)
                "canInstallPackages" -> result.success(
                    Build.VERSION.SDK_INT < Build.VERSION_CODES.O ||
                        packageManager.canRequestPackageInstalls(),
                )
                "requestInstallPermission" -> {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                        startActivity(Intent(
                            Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES,
                            Uri.parse("package:$packageName"),
                        ))
                    }
                    result.success(null)
                }
                "installApk" -> {
                    val path = call.argument<String>("path")
                    if (path == null || !File(path).isFile) {
                        result.error("APK_NOT_FOUND", "No se encontró la APK descargada.", null)
                    } else {
                        val apkUri = FileProvider.getUriForFile(
                            this,
                            "$packageName.fileprovider",
                            File(path),
                        )
                        val installIntent = Intent(Intent.ACTION_INSTALL_PACKAGE).apply {
                            data = apkUri
                            addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                        }
                        startActivity(installIntent)
                        result.success(null)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        notificationData(intent)?.let { data ->
            nativeNotificationChannel?.invokeMethod("opened", data)
        }
    }

    private fun notificationData(intent: Intent): Map<String, String>? {
        val kind = intent.getStringExtra("muskl_kind") ?: return null
        val data = mutableMapOf("kind" to kind)
        intent.getStringExtra("muskl_notification_id")?.let {
            data["notification_id"] = it
        }
        intent.getStringExtra("muskl_announcement_id")?.let {
            data["announcement_id"] = it
        }
        return data
    }

    @Deprecated("Deprecated in Android, still used by ActivityCompat callback")
    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != cameraPermissionRequestCode &&
            requestCode != locationPermissionRequestCode
        ) return
        val granted = grantResults.any { it == PackageManager.PERMISSION_GRANTED }
        pendingPermissionResult?.success(granted)
        pendingPermissionResult = null
    }
}
