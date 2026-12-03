package com.doomscroll.blocker.doomscroll_blocker

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log
import androidx.core.content.ContextCompat

class BootReceiver : BroadcastReceiver() {

    companion object {
        private const val TAG = "BootReceiver"
        private const val PREFS_NAME = "blocker_prefs"
        private const val KEY_SERVICE_ENABLED = "service_enabled"
    }

    override fun onReceive(context: Context, intent: Intent) {
        val action = intent.action
        if (action == Intent.ACTION_BOOT_COMPLETED ||
            action == "android.intent.action.QUICKBOOT_POWERON"
        ) {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val serviceEnabled = prefs.getBoolean(KEY_SERVICE_ENABLED, false)

            if (serviceEnabled) {
                Log.d(TAG, "Boot completed, restarting enabled services")

                val blockerIntent = Intent(context, AppBlockerService::class.java).apply {
                    this.action = AppBlockerService.ACTION_START_BLOCKING
                }
                ContextCompat.startForegroundService(context, blockerIntent)
            }
        }
    }
}
