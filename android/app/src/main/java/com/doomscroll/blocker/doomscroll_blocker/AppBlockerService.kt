package com.doomscroll.blocker.doomscroll_blocker

import android.app.ActivityManager
import android.app.AppOpsManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.app.usage.UsageEvents
import android.app.usage.UsageStatsManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.SharedPreferences
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.util.Log
import androidx.core.app.NotificationCompat
import androidx.core.content.ContextCompat
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.delay
import kotlinx.coroutines.isActive
import kotlinx.coroutines.launch

class AppBlockerService : Service() {

    companion object {
        const val TAG = "AppBlockerService"
        const val ACTION_START_BLOCKING = "ACTION_START_BLOCKING"
        const val ACTION_STOP_BLOCKING = "ACTION_STOP_BLOCKING"

        private const val NOTIFICATION_ID = 1002
        private const val CHANNEL_ID = "app_blocker_channel"
        private const val PREFS_NAME = "blocker_prefs"
        private const val KEY_SERVICE_ENABLED = "service_enabled"
        private const val KEY_BLOCK_YOUTUBE = "block_youtube"

        // Fully blocked packages (Instagram is selectively overlaid via AccessibilityService)
        private val BLOCKED_PACKAGES = listOf(
            "com.google.android.youtube",
            "com.google.android.apps.youtube.music"
        )

        private const val CHECK_INTERVAL = 1500L
        private const val NOTIFY_COOLDOWN_MS = 10000L
    }

    private var prefs: SharedPreferences? = null
    private val handler = Handler(Looper.getMainLooper())
    private val serviceScope = CoroutineScope(SupervisorJob() + Dispatchers.IO)
    private var monitoringJob: Job? = null
    private var isRunning = false
    private var packageReceiver: PackageBroadcastReceiver? = null
    private var lastNotificationTime = 0L

    inner class PackageBroadcastReceiver : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) {
            if (prefs?.getBoolean(KEY_SERVICE_ENABLED, false) != true ||
                prefs?.getBoolean(KEY_BLOCK_YOUTUBE, true) != true
            ) {
                return
            }
            if (intent?.action == Intent.ACTION_PACKAGE_RESTARTED ||
                intent?.action == Intent.ACTION_PACKAGE_ADDED
            ) {
                val packageName = intent.data?.schemeSpecificPart
                if (packageName != null && BLOCKED_PACKAGES.contains(packageName)) {
                    killApp(packageName)
                }
            }
        }
    }

    override fun onCreate() {
        super.onCreate()
        prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        createNotificationChannel()
        startForegroundWithType()

        packageReceiver = PackageBroadcastReceiver()
        val filter = IntentFilter().apply {
            addAction(Intent.ACTION_PACKAGE_RESTARTED)
            addAction(Intent.ACTION_PACKAGE_ADDED)
            addDataScheme("package")
        }
        ContextCompat.registerReceiver(
            this,
            packageReceiver,
            filter,
            ContextCompat.RECEIVER_EXPORTED
        )

        Log.d(TAG, "App Blocker Service Created")
    }

    private fun startForegroundWithType() {
        val notification = createForegroundNotification()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            startForeground(
                NOTIFICATION_ID,
                notification,
                ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE
            )
        } else {
            startForeground(NOTIFICATION_ID, notification)
        }
    }

    private fun createForegroundNotification(): Notification {
        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle("ZenScroll Shield")
            .setContentText("Monitoring addictive apps")
            .setSmallIcon(android.R.drawable.ic_lock_silent_mode)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .setCategory(NotificationCompat.CATEGORY_SERVICE)
            .setOngoing(true)
            .build()
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                "App Blocker Service",
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = "Monitors and blocks addictive apps"
                enableVibration(false)
                setSound(null, null)
            }
            val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            manager.createNotificationChannel(channel)
        }
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (prefs?.getBoolean(KEY_SERVICE_ENABLED, false) != true) {
            stopBlocking()
            return START_NOT_STICKY
        }

        when (intent?.action) {
            ACTION_START_BLOCKING -> startBlocking()
            ACTION_STOP_BLOCKING -> stopBlocking()
            null -> startBlocking()
        }

        return START_STICKY
    }

    private fun startBlocking() {
        if (isRunning && monitoringJob?.isActive == true) return
        isRunning = true

        startForegroundWithType()

        monitoringJob?.cancel()
        monitoringJob = serviceScope.launch {
            monitoringLoop()
        }

        Log.d(TAG, "Started blocking apps")
    }

    private fun stopBlocking() {
        isRunning = false
        monitoringJob?.cancel()
        monitoringJob = null
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            stopForeground(STOP_FOREGROUND_REMOVE)
        } else {
            @Suppress("DEPRECATION")
            stopForeground(true)
        }
        stopSelf()
        Log.d(TAG, "Stopped blocking apps")
    }

    private suspend fun monitoringLoop() {
        while (isRunning && serviceScope.isActive) {
            if (prefs?.getBoolean(KEY_SERVICE_ENABLED, false) != true) {
                handler.post { stopBlocking() }
                break
            }
            if (prefs?.getBoolean(KEY_BLOCK_YOUTUBE, true) == true) {
                checkAndKillApps()
            }
            delay(CHECK_INTERVAL)
        }
    }

    private fun checkAndKillApps() {
        val foregroundPkg = getForegroundPackage()
        if (foregroundPkg != null && BLOCKED_PACKAGES.contains(foregroundPkg)) {
            killApp(foregroundPkg)
        }
    }

    private fun getForegroundPackage(): String? {
        val appOps = getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
        val mode = appOps.checkOpNoThrow(
            AppOpsManager.OPSTR_GET_USAGE_STATS,
            android.os.Process.myUid(),
            packageName
        )

        if (mode == AppOpsManager.MODE_ALLOWED) {
            val usageStatsManager =
                getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
            val now = System.currentTimeMillis()
            val events = usageStatsManager.queryEvents(now - 5_000, now)
            val event = UsageEvents.Event()
            var latestPkg: String? = null
            var latestTime = 0L

            while (events.hasNextEvent()) {
                events.getNextEvent(event)
                val isForeground = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                    event.eventType == UsageEvents.Event.ACTIVITY_RESUMED
                } else {
                    @Suppress("DEPRECATION")
                    event.eventType == UsageEvents.Event.MOVE_TO_FOREGROUND
                }
                if (isForeground && event.timeStamp >= latestTime) {
                    latestTime = event.timeStamp
                    latestPkg = event.packageName
                }
            }
            return latestPkg
        }

        val activityManager = getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
        val runningProcesses = activityManager.runningAppProcesses ?: return null
        for (process in runningProcesses) {
            if (process.importance == ActivityManager.RunningAppProcessInfo.IMPORTANCE_FOREGROUND) {
                val pkg = process.pkgList?.firstOrNull() ?: process.processName
                if (BLOCKED_PACKAGES.contains(pkg)) {
                    return pkg
                }
            }
        }
        return null
    }

    private fun killApp(packageName: String) {
        try {
            val now = System.currentTimeMillis()
            if (now - lastNotificationTime >= NOTIFY_COOLDOWN_MS) {
                lastNotificationTime = now
                val activityManager = getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
                activityManager.killBackgroundProcesses(packageName)
                showBlockedNotification(packageName)
            }
        } catch (e: Exception) {
            Log.e(TAG, "Error killing $packageName: ${e.message}")
        }
    }

    private fun showBlockedNotification(packageName: String) {
        val appName = when (packageName) {
            "com.google.android.youtube" -> "YouTube"
            "com.google.android.apps.youtube.music" -> "YouTube Music"
            else -> packageName
        }

        handler.post {
            val notification = NotificationCompat.Builder(this@AppBlockerService, CHANNEL_ID)
                .setContentTitle("Blocked: $appName")
                .setContentText("App closed to prevent doomscrolling")
                .setSmallIcon(android.R.drawable.ic_lock_silent_mode)
                .setPriority(NotificationCompat.PRIORITY_LOW)
                .setCategory(NotificationCompat.CATEGORY_RECOMMENDATION)
                .setAutoCancel(true)
                .setTimeoutAfter(2000)
                .build()

            val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            manager.notify(NOTIFICATION_ID + packageName.hashCode(), notification)
        }
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onDestroy() {
        isRunning = false
        monitoringJob?.cancel()
        serviceScope.cancel()
        handler.removeCallbacksAndMessages(null)
        packageReceiver?.let {
            try {
                unregisterReceiver(it)
            } catch (_: IllegalArgumentException) {
            }
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            stopForeground(STOP_FOREGROUND_REMOVE)
        } else {
            @Suppress("DEPRECATION")
            stopForeground(true)
        }
        super.onDestroy()
        Log.d(TAG, "App Blocker Service Destroyed")
    }
}
