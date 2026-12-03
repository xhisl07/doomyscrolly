package com.doomscroll.blocker.doomscroll_blocker

import android.Manifest
import android.accessibilityservice.AccessibilityServiceInfo
import android.app.AppOpsManager
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.provider.Settings
import androidx.annotation.NonNull
import androidx.core.app.ActivityCompat
import androidx.core.app.NotificationManagerCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.Result

class MainActivity : FlutterActivity() {

    companion object {
        const val CHANNEL = "com.doomscroll.blocker/control"
        const val PREFS_NAME = "blocker_prefs"
        const val KEY_SERVICE_ENABLED = "service_enabled"
        const val KEY_USER_EXPLICIT_STATE = "user_explicit_service_state"
        const val KEY_BLOCK_REELS = "block_reels"
        const val KEY_BLOCK_FOR_YOU = "block_for_you"
        const val KEY_BLOCK_CHAT_REELS = "block_chat_reels"
        const val KEY_BLOCK_YOUTUBE = "block_youtube"
        const val KEY_MAX_REELS_BEFORE_BLOCK = "max_reels_before_block"
        private const val KEY_MIGRATED_REEL_DEFAULT = "migrated_reel_default_v3"
        private const val KEY_ASKED_NOTIFICATION_PERM = "asked_notification_perm"
        private const val REQUEST_CODE_NOTIFICATIONS = 1001
    }

    private var methodChannel: MethodChannel? = null
    private var prefs: SharedPreferences? = null

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        prefs = getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)

        methodChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
        methodChannel?.setMethodCallHandler { call, result ->
            handleMethodCall(call, result)
        }
    }

    private fun handleMethodCall(call: MethodCall, result: Result) {
        when (call.method) {
            "getStatus" -> getStatus(result)
            "enableService" -> enableService(call, result)
            "disableService" -> disableService(result)
            "updateSettings" -> updateSettings(call, result)
            "openAccessibilitySettings" -> openAccessibilitySettings(result)
            "openOverlaySettings" -> openOverlaySettings(result)
            "openUsageStatsSettings" -> openUsageStatsSettings(result)
            "openNotificationSettings" -> openNotificationSettings(result)
            "isAccessibilityEnabled" -> result.success(isAccessibilityServiceEnabled())
            "isOverlayEnabled" -> result.success(isOverlayPermissionGranted())
            "isUsageStatsEnabled" -> result.success(isUsageStatsPermissionGranted())
            "isNotificationEnabled" -> result.success(isNotificationPermissionGranted())
            else -> result.notImplemented()
        }
    }

    private fun getStatus(result: Result) {
        val accessibilityEnabled = isAccessibilityServiceEnabled()
        val overlayEnabled = isOverlayPermissionGranted()

        // Auto-enable once accessibility is granted unless the user explicitly paused the shield
        if (prefs?.contains(KEY_USER_EXPLICIT_STATE) != true && accessibilityEnabled) {
            prefs?.edit()?.putBoolean(KEY_SERVICE_ENABLED, true)?.apply()
        }

        // One-time migration for old 10-reel default on upgraded installs
        if (prefs?.getBoolean(KEY_MIGRATED_REEL_DEFAULT, false) != true) {
            prefs?.edit()?.apply {
                putBoolean(KEY_MIGRATED_REEL_DEFAULT, true)
                if ((prefs?.getInt(KEY_MAX_REELS_BEFORE_BLOCK, 0) ?: 0) == 10) {
                    putInt(KEY_MAX_REELS_BEFORE_BLOCK, 0)
                }
                apply()
            }
        }

        val serviceEnabled = prefs?.getBoolean(KEY_SERVICE_ENABLED, false) ?: false

        // Ensure services match persisted state after returning from permission screens
        if (serviceEnabled) {
            startServices()
        }

        val settings = mapOf(
            "blockReels" to (prefs?.getBoolean(KEY_BLOCK_REELS, true) ?: true),
            "blockForYou" to (prefs?.getBoolean(KEY_BLOCK_FOR_YOU, true) ?: true),
            "blockChatReels" to (prefs?.getBoolean(KEY_BLOCK_CHAT_REELS, true) ?: true),
            "blockYouTube" to (prefs?.getBoolean(KEY_BLOCK_YOUTUBE, true) ?: true),
            "maxReelsBeforeBlock" to (prefs?.getInt(KEY_MAX_REELS_BEFORE_BLOCK, 0) ?: 0)
        )
        val status = mapOf(
            "serviceEnabled" to serviceEnabled,
            "settings" to settings,
            "accessibilityEnabled" to accessibilityEnabled,
            "overlayEnabled" to overlayEnabled,
            "usageStatsEnabled" to isUsageStatsPermissionGranted(),
            "notificationsEnabled" to isNotificationPermissionGranted()
        )
        result.success(status)
    }

    private fun enableService(call: MethodCall, result: Result) {
        val blockReels = call.argument<Boolean>("blockReels") ?: true
        val blockForYou = call.argument<Boolean>("blockForYou") ?: true
        val blockChatReels = call.argument<Boolean>("blockChatReels") ?: true
        val blockYouTube = call.argument<Boolean>("blockYouTube") ?: true
        val maxReelsBeforeBlock = call.argument<Int>("maxReelsBeforeBlock") ?: 0

        prefs?.edit()?.apply {
            putBoolean(KEY_SERVICE_ENABLED, true)
            putBoolean(KEY_USER_EXPLICIT_STATE, true)
            putBoolean(KEY_BLOCK_REELS, blockReels)
            putBoolean(KEY_BLOCK_FOR_YOU, blockForYou)
            putBoolean(KEY_BLOCK_CHAT_REELS, blockChatReels)
            putBoolean(KEY_BLOCK_YOUTUBE, blockYouTube)
            putInt(KEY_MAX_REELS_BEFORE_BLOCK, maxReelsBeforeBlock)
            apply()
        }

        startServices()
        result.success(true)
    }

    private fun disableService(result: Result) {
        prefs?.edit()?.apply {
            putBoolean(KEY_SERVICE_ENABLED, false)
            putBoolean(KEY_USER_EXPLICIT_STATE, true)
            apply()
        }

        stopServices()
        result.success(true)
    }

    private fun updateSettings(call: MethodCall, result: Result) {
        prefs?.edit()?.apply {
            call.argument<Boolean>("blockReels")?.let { putBoolean(KEY_BLOCK_REELS, it) }
            call.argument<Boolean>("blockForYou")?.let { putBoolean(KEY_BLOCK_FOR_YOU, it) }
            call.argument<Boolean>("blockChatReels")?.let { putBoolean(KEY_BLOCK_CHAT_REELS, it) }
            call.argument<Boolean>("blockYouTube")?.let { putBoolean(KEY_BLOCK_YOUTUBE, it) }
            call.argument<Int>("maxReelsBeforeBlock")?.let { putInt(KEY_MAX_REELS_BEFORE_BLOCK, it) }
            apply()
        }

        result.success(true)
    }

    private fun startServices() {
        val blockerIntent = Intent(this, AppBlockerService::class.java).apply {
            action = AppBlockerService.ACTION_START_BLOCKING
        }
        ContextCompat.startForegroundService(this, blockerIntent)
    }

    private fun stopServices() {
        stopService(Intent(this, AppBlockerService::class.java))
    }

    private fun openAccessibilitySettings(result: Result) {
        val intent = Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS)
        startActivity(intent)
        result.success(true)
    }

    private fun openOverlaySettings(result: Result) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            val intent = Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION)
            intent.data = Uri.parse("package:$packageName")
            startActivity(intent)
        }
        result.success(true)
    }

    private fun openUsageStatsSettings(result: Result) {
        val intent = Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS)
        startActivity(intent)
        result.success(true)
    }

    private fun openNotificationSettings(result: Result) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            val granted = ContextCompat.checkSelfPermission(
                this,
                Manifest.permission.POST_NOTIFICATIONS
            ) == PackageManager.PERMISSION_GRANTED
            val alreadyAsked = prefs?.getBoolean(KEY_ASKED_NOTIFICATION_PERM, false) ?: false

            if (!granted && (!alreadyAsked || ActivityCompat.shouldShowRequestPermissionRationale(this, Manifest.permission.POST_NOTIFICATIONS))) {
                prefs?.edit()?.putBoolean(KEY_ASKED_NOTIFICATION_PERM, true)?.apply()
                ActivityCompat.requestPermissions(
                    this,
                    arrayOf(Manifest.permission.POST_NOTIFICATIONS),
                    REQUEST_CODE_NOTIFICATIONS
                )
                result.success(true)
                return
            }
        }

        val intent = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).apply {
                putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
            }
        } else {
            Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                data = Uri.parse("package:$packageName")
            }
        }
        startActivity(intent)
        result.success(true)
    }

    private fun isAccessibilityServiceEnabled(): Boolean {
        val accessibilityManager =
            getSystemService(Context.ACCESSIBILITY_SERVICE) as android.view.accessibility.AccessibilityManager
        val services =
            accessibilityManager.getEnabledAccessibilityServiceList(AccessibilityServiceInfo.FEEDBACK_ALL_MASK)
        return services.any {
            val info = it.resolveInfo?.serviceInfo
            (info != null && info.packageName == packageName && info.name.endsWith("BlockerAccessibilityService")) ||
                it.id.contains("BlockerAccessibilityService")
        }
    }

    private fun isOverlayPermissionGranted(): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            Settings.canDrawOverlays(this)
        } else {
            true
        }
    }

    private fun isUsageStatsPermissionGranted(): Boolean {
        val appOps = getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
        val mode = appOps.checkOpNoThrow(
            AppOpsManager.OPSTR_GET_USAGE_STATS,
            android.os.Process.myUid(),
            packageName
        )
        return mode == AppOpsManager.MODE_ALLOWED
    }

    private fun isNotificationPermissionGranted(): Boolean {
        val enabled = NotificationManagerCompat.from(this).areNotificationsEnabled()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            val runtimeGranted = ContextCompat.checkSelfPermission(
                this,
                Manifest.permission.POST_NOTIFICATIONS
            ) == PackageManager.PERMISSION_GRANTED
            return enabled && runtimeGranted
        }
        return enabled
    }
}
