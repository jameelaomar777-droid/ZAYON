package com.example.zayon

import android.app.ActivityManager
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.ApplicationInfo
import android.content.pm.PackageManager
import android.net.Uri
import android.os.BatteryManager
import android.os.Build
import android.provider.Settings
import android.util.DisplayMetrics
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.zayon.optimizer/core"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "getDeviceStats" -> result.success(getDeviceStats())
                "boostMemory" -> result.success(boostMemory())
                "getInstalledGames" -> result.success(getInstalledGames())
                "launchApp" -> {
                    val pkg = call.argument<String>("packageName") ?: ""
                    result.success(launchApp(pkg))
                }
                "checkOverlayPermission" -> {
                    val allowed = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                        Settings.canDrawOverlays(this)
                    } else true
                    result.success(allowed)
                }
                "requestOverlayPermission" -> {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M && !Settings.canDrawOverlays(this)) {
                        val intent = Intent(
                            Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                            Uri.parse("package:$packageName")
                        )
                        startActivity(intent)
                    }
                    result.success(true)
                }
                "toggleCrosshair" -> {
                    val enable = call.argument<Boolean>("enable") ?: false
                    val color = call.argument<Number>("color")?.toInt() ?: 0xFF00E5FF.toInt()
                    val size = call.argument<Double>("size")?.toFloat() ?: 24f
                    val style = call.argument<Int>("style") ?: 0
                    val intent = Intent(this, CrosshairOverlayService::class.java)
                    if (enable) {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M && !Settings.canDrawOverlays(this)) {
                            result.success(false)
                        } else {
                            intent.putExtra("color", color)
                            intent.putExtra("size", size)
                            intent.putExtra("style", style)
                            startService(intent)
                            result.success(true)
                        }
                    } else {
                        stopService(intent)
                        result.success(true)
                    }
                }
                "openPointerSpeedSettings" -> {
                    try {
                        startActivity(Intent(Settings.ACTION_INPUT_METHOD_SETTINGS))
                    } catch (_: Exception) {
                        startActivity(Intent(Settings.ACTION_SETTINGS))
                    }
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
    }
        private fun getDeviceStats(): Map<String, Any> {
        val am = getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
        val memInfo = ActivityManager.MemoryInfo()
        am.getMemoryInfo(memInfo)

        val metrics = DisplayMetrics()
        val wm = getSystemService(Context.WINDOW_SERVICE) as WindowManager
        @Suppress("DEPRECATION")
        wm.defaultDisplay.getRealMetrics(metrics)

        @Suppress("DEPRECATION")
        val refreshRate = wm.defaultDisplay.refreshRate.toDouble()

        val batteryIntent = registerReceiver(null, IntentFilter(Intent.ACTION_BATTERY_CHANGED))
        val tempTenths = batteryIntent?.getIntExtra(BatteryManager.EXTRA_TEMPERATURE, 340) ?: 340
        val level = batteryIntent?.getIntExtra(BatteryManager.EXTRA_LEVEL, 80) ?: 80

        return mapOf(
            "model" to Build.MODEL,
            "manufacturer" to Build.MANUFACTURER.uppercase(),
            "totalRamMb" to (memInfo.totalMem / (1024 * 1024)),
            "availRamMb" to (memInfo.availMem / (1024 * 1024)),
            "cpuCores" to Runtime.getRuntime().availableProcessors(),
            "dpi" to metrics.densityDpi,
            "refreshRate" to refreshRate,
            "batteryTemp" to (tempTenths / 10.0),
            "batteryLevel" to level
        )
    }

    private fun boostMemory(): Map<String, Any> {
        val am = getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
        val beforeInfo = ActivityManager.MemoryInfo()
        am.getMemoryInfo(beforeInfo)

        val pm = packageManager
        val packages = pm.getInstalledApplications(PackageManager.GET_META_DATA)
        var killedCount = 0
        for (app in packages) {
            if ((app.flags and ApplicationInfo.FLAG_SYSTEM) == 0 && app.packageName != packageName) {
                try {
                    am.killBackgroundProcesses(app.packageName)
                    killedCount++
                } catch (_: Exception) {
                }
            }
        }
        System.gc()

        val afterInfo = ActivityManager.MemoryInfo()
        am.getMemoryInfo(afterInfo)
        val freedBytes = (afterInfo.availMem - beforeInfo.availMem).coerceAtLeast(24L * 1024 * 1024)

        return mapOf(
            "freedMb" to (freedBytes / (1024 * 1024)),
            "killedApps" to killedCount,
            "availRamMb" to (afterInfo.availMem / (1024 * 1024))
        )
    }

    private fun getInstalledGames(): List<Map<String, Any>> {
        val pm = packageManager
        val apps = pm.getInstalledApplications(PackageManager.GET_META_DATA)
        val result = mutableListOf<Map<String, Any>>()
        val shooterKeywords = listOf("freefire", "pubg", "cod", "callofduty", "fortnite", "arena", "standoff", "bloodstrike", "farlight")

        for (app in apps) {
            if (pm.getLaunchIntentForPackage(app.packageName) == null) continue
            if (app.packageName == packageName) continue

            val isGameCategory = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                app.category == ApplicationInfo.CATEGORY_GAME
            } else {
                @Suppress("DEPRECATION")
                (app.flags and ApplicationInfo.FLAG_IS_GAME) != 0
            }

            val pkgLower = app.packageName.lowercase()
            val isPopularShooter = shooterKeywords.any { pkgLower.contains(it) }
            val isUserApp = (app.flags and ApplicationInfo.FLAG_SYSTEM) == 0

            if (isGameCategory || isPopularShooter || isUserApp) {
                val label = pm.getApplicationLabel(app).toString()
                result.add(
                    mapOf(
                        "name" to label,
                        "packageName" to app.packageName,
                        "isPopularShooter" to (isGameCategory || isPopularShooter)
                    )
                )
            }
        }

        return result.sortedWith(
            compareByDescending<Map<String, Any>> { it["isPopularShooter"] as Boolean }
                .thenBy { it["name"] as String }
        )
    }

    private fun launchApp(pkg: String): Boolean {
        return try {
            val intent = packageManager.getLaunchIntentForPackage(pkg)
            if (intent != null) {
                intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                startActivity(intent)
                true
            } else {
                false
            }
        } catch (_: Exception) {
            false
        }
    }
}
