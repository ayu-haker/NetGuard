package com.netguard.netguard

import android.content.Intent
import android.os.Build
import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.netguard.app/vpn"

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "startVpn" -> {
                    val intent = Intent(this, NetGuardVpnService::class.java)
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                        startForegroundService(intent)
                    } else {
                        startService(intent)
                    }
                    result.success(true)
                }
                "stopVpn" -> {
                    val intent = Intent(this, NetGuardVpnService::class.java)
                    stopService(intent)
                    result.success(true)
                }
                "isVpnRunning" -> {
                    result.success(NetGuardVpnService.isRunning)
                }
                "updateBlocklist" -> {
                    val domains = call.argument<List<String>>("domains") ?: emptyList()
                    NetGuardVpnService.updateBlocklist(domains)
                    result.success(true)
                }
                "getStats" -> {
                    val stats = mapOf(
                        "blocked" to NetGuardVpnService.blockedCount.get(),
                        "allowed" to NetGuardVpnService.allowedCount.get()
                    )
                    result.success(stats)
                }
                "clearStats" -> {
                    NetGuardVpnService.clearStats()
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
    }
}
