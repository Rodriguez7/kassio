package com.kaypos.kay_pos

import android.app.admin.DevicePolicyManager
import android.content.Context
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.kaypos/kiosk"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "startLockTask" -> {
                        startLockTask()
                        result.success(true)
                    }
                    "stopLockTask" -> {
                        stopLockTask()
                        result.success(true)
                    }
                    "isInLockTaskMode" -> {
                        val dpm = getSystemService(Context.DEVICE_POLICY_SERVICE)
                            as DevicePolicyManager
                        result.success(
                            dpm.getLockTaskModeState() !=
                            DevicePolicyManager.LOCK_TASK_MODE_NONE
                        )
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
