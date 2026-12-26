package com.sunvine.sunvine_ev

import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Process
import android.print.PrintAttributes
import android.print.PrintManager
import android.webkit.WebResourceRequest
import android.webkit.WebView
import android.webkit.WebViewClient
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val integrityChannelName = "com.sunvine.ev/integrity"
    private val platformChannelName = "com.sunvine.ev/platform"
    private var platformChannel: MethodChannel? = null
    private var initialDeepLink: String? = null
    private var activePrintWebView: WebView? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        initialDeepLink = extractDeepLink(intent)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, integrityChannelName)
            .setMethodCallHandler { call, result ->
                if (call.method == "check") {
                    result.success(evaluateIntegrity())
                } else {
                    result.notImplemented()
                }
            }

        platformChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            platformChannelName,
        ).also { channel ->
            channel.setMethodCallHandler { call, result ->
                when (call.method) {
                    "getInitialDeepLink" -> {
                        val link = initialDeepLink
                        initialDeepLink = null
                        result.success(link)
                    }
                    "openExternalUrl" -> {
                        val url = call.argument<String>("url")
                        result.success(openExternalUrl(url))
                    }
                    "shareText" -> {
                        val title = call.argument<String>("title") ?: "Sunvine EV Receipt"
                        val text = call.argument<String>("text") ?: ""
                        result.success(shareText(title, text))
                    }
                    "printHtml" -> {
                        val jobName = call.argument<String>("jobName") ?: "Sunvine_EV_Receipt"
                        val html = call.argument<String>("html") ?: ""
                        printHtml(jobName, html, result)
                    }
                    else -> result.notImplemented()
                }
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        val link = extractDeepLink(intent) ?: return
        platformChannel?.invokeMethod("onDeepLink", link)
    }

    private fun extractDeepLink(intent: Intent?): String? {
        if (intent?.action != Intent.ACTION_VIEW) return null
        return intent.dataString
    }

    private fun openExternalUrl(url: String?): Boolean {
        if (url.isNullOrBlank()) return false
        return try {
            val viewIntent = Intent(Intent.ACTION_VIEW, Uri.parse(url)).apply {
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            }
            startActivity(viewIntent)
            true
        } catch (_: Exception) {
            false
        }
    }

    private fun shareText(title: String, text: String): Boolean {
        if (text.isBlank()) return false
        return try {
            val sendIntent = Intent(Intent.ACTION_SEND).apply {
                type = "text/plain"
                putExtra(Intent.EXTRA_SUBJECT, title)
                putExtra(Intent.EXTRA_TEXT, text)
            }
            startActivity(Intent.createChooser(sendIntent, title))
            true
        } catch (_: Exception) {
            false
        }
    }

    private fun printHtml(jobName: String, html: String, result: MethodChannel.Result) {
        if (html.isBlank()) {
            result.success(false)
            return
        }
        val webView = WebView(this)
        activePrintWebView = webView
        webView.webViewClient = object : WebViewClient() {
            override fun shouldOverrideUrlLoading(
                view: WebView?,
                request: WebResourceRequest?,
            ): Boolean = false

            override fun onPageFinished(view: WebView?, url: String?) {
                val printManager = getSystemService(Context.PRINT_SERVICE) as? PrintManager
                if (printManager == null || view == null) {
                    result.success(false)
                    activePrintWebView = null
                    return
                }
                val adapter = view.createPrintDocumentAdapter(jobName)
                printManager.print(jobName, adapter, PrintAttributes.Builder().build())
                result.success(true)
                activePrintWebView = null
            }
        }
        webView.loadDataWithBaseURL(null, html, "text/HTML", "UTF-8", null)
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
