package com.sunvine.sunvine_ev

import android.os.Process
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "com.sunvine.ev/integrity"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                if (call.method == "check") {
                    result.success(evaluateIntegrity())
                } else {
                    result.notImplemented()
                }
            }
    }

    private fun evaluateIntegrity(): Map<String, Any?> {
        val allowedPackages = setOf("com.sunvine.ev", "com.sunvine.ev.dev")
        val pkg = applicationContext.packageName
        if (!allowedPackages.contains(pkg)) {
            return mapOf(
                "isCloned" to true,
                "reason" to "Unauthorized package identity: $pkg",
            )
        }

        // Android Dual Apps / Second Space / Work Profile clones run under secondary userId (!= 0).
        val userId = Process.myUid() / 100000
        if (userId != 0) {
            return mapOf(
                "isCloned" to true,
                "reason" to "App cloning / secondary user profile ($userId) is not permitted.",
            )
        }

        val dataPath = applicationContext.filesDir.absolutePath.lowercase()
        val cloneIndicators = listOf("parallel", "dual", "clone", "virtual", "lbe", "multiapp")
        if (cloneIndicators.any { dataPath.contains(it) }) {
            return mapOf(
                "isCloned" to true,
                "reason" to "Virtual/cloned container environment detected.",
            )
        }

        return mapOf("isCloned" to false, "packageName" to pkg, "userId" to userId)
    }
}
