package com.example.taksh_e_commerce

import android.app.Activity
import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.ActivityNotFoundException
import android.content.ContentResolver
import android.content.Intent
import android.media.AudioAttributes
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import android.speech.RecognizerIntent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    /** Voice search waiting for the speech popup's answer (one at a time). */
    private var pendingVoiceResult: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Voice search: the phone's own speech popup (Google), so the app needs
        // no microphone permission. See lib/core/voice/voice_search.dart.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, VOICE_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "isAvailable" -> result.success(
                        voiceIntent(null, null).resolveActivity(packageManager) != null
                    )
                    "listen" -> startVoiceSearch(
                        call.argument<String>("locale"),
                        call.argument<String>("prompt"),
                        result
                    )
                    else -> result.notImplemented()
                }
            }
        // Stable phone id (ANDROID_ID: same after reinstalling the app), only to stop referral
        // abuse. See lib/core/device/device_id.dart.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, DEVICE_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "androidId" -> try {
                        result.success(
                            Settings.Secure.getString(contentResolver, Settings.Secure.ANDROID_ID)
                        )
                    } catch (e: Exception) {
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun voiceIntent(locale: String?, prompt: String?): Intent =
        Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH).apply {
            putExtra(
                RecognizerIntent.EXTRA_LANGUAGE_MODEL,
                RecognizerIntent.LANGUAGE_MODEL_FREE_FORM
            )
            putExtra(RecognizerIntent.EXTRA_MAX_RESULTS, 1)
            if (!locale.isNullOrBlank()) putExtra(RecognizerIntent.EXTRA_LANGUAGE, locale)
            if (!prompt.isNullOrBlank()) putExtra(RecognizerIntent.EXTRA_PROMPT, prompt)
        }

    private fun startVoiceSearch(locale: String?, prompt: String?, result: MethodChannel.Result) {
        if (pendingVoiceResult != null) {
            result.error("busy", "Voice search is already open", null)
            return
        }
        pendingVoiceResult = result
        try {
            @Suppress("DEPRECATION")
            startActivityForResult(voiceIntent(locale, prompt), VOICE_REQUEST_CODE)
        } catch (e: ActivityNotFoundException) {
            pendingVoiceResult = null
            result.error("unavailable", "No speech recogniser on this phone", null)
        } catch (e: Exception) {
            pendingVoiceResult = null
            result.error("failed", e.message, null)
        }
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode == VOICE_REQUEST_CODE) {
            val text = if (resultCode == Activity.RESULT_OK) {
                data?.getStringArrayListExtra(RecognizerIntent.EXTRA_RESULTS)?.firstOrNull()
            } else {
                null // cancelled or nothing heard
            }
            pendingVoiceResult?.success(text)
            pendingVoiceResult = null
            return
        }
        @Suppress("DEPRECATION")
        super.onActivityResult(requestCode, resultCode, data)
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        createPushChannel()
    }

    /**
     * The channel push notifications are shown on (Android 8+). It must exist before a push
     * arrives; the id (taksh_orders_v5) matches the manifest's default_notification_channel_id and the server's
     * FCM_ANDROID_CHANNEL_ID.
     */
    private fun createPushChannel() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val manager = getSystemService(NotificationManager::class.java) ?: return
        // Channel sound cannot be changed once a channel exists, so the custom
        // sound lives on a new id (v5) and the legacy channel is removed.
        manager.deleteNotificationChannel("taksh_orders")
        manager.deleteNotificationChannel("taksh_orders_v2")
        manager.deleteNotificationChannel("taksh_orders_v3")
        manager.deleteNotificationChannel("taksh_orders_v4")
        val soundUri = Uri.parse(
            "${ContentResolver.SCHEME_ANDROID_RESOURCE}://$packageName/raw/taksh_ding"
        )
        val audioAttributes = AudioAttributes.Builder()
            .setUsage(AudioAttributes.USAGE_NOTIFICATION)
            .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
            .build()
        val channel = NotificationChannel(
            "taksh_orders_v5",
            "Orders and payments",
            NotificationManager.IMPORTANCE_HIGH
        ).apply {
            description = "Updates about your orders, payments and refunds"
            enableLights(true)
            lightColor = 0xFFFFA340.toInt()
            enableVibration(true)
            setShowBadge(true)
            setSound(soundUri, audioAttributes)
        }
        manager.createNotificationChannel(channel)
    }

    companion object {
        private const val VOICE_CHANNEL = "taksh/voice_search"
        private const val DEVICE_CHANNEL = "taksh/device"
        private const val VOICE_REQUEST_CODE = 7341
    }
}
