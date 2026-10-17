package com.kurumi33333.allflow

import android.app.AlarmManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver

class ExactAlarmPermissionReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != AlarmManager.ACTION_SCHEDULE_EXACT_ALARM_PERMISSION_STATE_CHANGED) {
            return
        }
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) return

        val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager
            ?: return
        if (!alarmManager.canScheduleExactAlarms()) return

        ScheduledNotificationBootReceiver().onReceive(
            context,
            Intent(Intent.ACTION_BOOT_COMPLETED),
        )
    }
}
