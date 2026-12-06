package dev.kuralvi.kuralvi_mobile

import android.app.ActivityManager
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import android.speech.RecognitionListener
import android.speech.RecognizerIntent
import android.speech.SpeechRecognizer
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.Locale

class MainActivity : FlutterActivity() {
    private var activeRecognizer: SpeechRecognizer? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "kuralvi/device_info",
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "getTotalRamMb" -> {
                    val manager =
                        getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
                    val memInfo = ActivityManager.MemoryInfo()
                    manager.getMemoryInfo(memInfo)
                    val totalMb = (memInfo.totalMem / (1024L * 1024L)).toInt()
                    result.success(totalMb)
                }
                else -> result.notImplemented()
            }
        }

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "kuralvi/platform_stt",
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "isAvailable" -> {
                    val available = SpeechRecognizer.isRecognitionAvailable(this)
                    result.success(available)
                }
                "listenOnce" -> {
                    if (!SpeechRecognizer.isRecognitionAvailable(this)) {
                        result.error(
                            "UNAVAILABLE",
                            "Android offline SpeechRecognizer is unavailable on this device.",
                            null,
                        )
                        return@setMethodCallHandler
                    }
                    val localeTag = call.argument<String>("locale") ?: "ta-IN"
                    val preferOffline = call.argument<Boolean>("preferOffline") ?: true
                    startRecognition(localeTag, preferOffline, result)
                }
                "cancel" -> {
                    activeRecognizer?.cancel()
                    activeRecognizer?.destroy()
                    activeRecognizer = null
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "kuralvi/dialer",
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "dial" -> {
                    val rawPhone = call.argument<String>("phone") ?: ""
                    val cleanPhone = rawPhone.replace(Regex("[^0-9+*#]"), "")
                    if (cleanPhone.isEmpty()) {
                        result.success(false)
                        return@setMethodCallHandler
                    }
                    try {
                        val intent = Intent(
                            Intent.ACTION_DIAL,
                            Uri.parse("tel:$cleanPhone"),
                        )
                        startActivity(intent)
                        result.success(true)
                    } catch (_: Throwable) {
                        result.success(false)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun startRecognition(
        localeTag: String,
        preferOffline: Boolean,
        result: MethodChannel.Result,
    ) {
        activeRecognizer?.destroy()
        val recognizer = SpeechRecognizer.createSpeechRecognizer(this)
        activeRecognizer = recognizer
        var finished = false

        recognizer.setRecognitionListener(object : RecognitionListener {
            override fun onReadyForSpeech(params: Bundle?) {}
            override fun onBeginningOfSpeech() {}
            override fun onRmsChanged(rmsdB: Float) {}
            override fun onBufferReceived(buffer: ByteArray?) {}
            override fun onEndOfSpeech() {}

            override fun onError(error: Int) {
                if (finished) return
                finished = true
                recognizer.destroy()
                activeRecognizer = null
                result.error("STT_ERROR_$error", "Platform STT error code $error", error)
            }

            override fun onResults(results: Bundle?) {
                if (finished) return
                finished = true
                val matches =
                    results?.getStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION)
                val scores =
                    results?.getFloatArray(SpeechRecognizer.CONFIDENCE_SCORES)
                val transcript = matches?.firstOrNull() ?: ""
                val conf =
                    if (scores != null && scores.isNotEmpty() && scores[0] >= 0f) {
                        scores[0].toDouble()
                    } else if (transcript.isNotEmpty()) {
                        0.75
                    } else {
                        0.0
                    }
                recognizer.destroy()
                activeRecognizer = null
                result.success(
                    mapOf(
                        "transcript" to transcript,
                        "confidence" to conf,
                        "locale" to localeTag,
                    ),
                )
            }

            override fun onPartialResults(partialResults: Bundle?) {}
            override fun onEvent(eventType: Int, params: Bundle?) {}
        })

        val intent = Intent(RecognizerIntent.ACTION_RECOGNIZE_SPEECH).apply {
            putExtra(
                RecognizerIntent.EXTRA_LANGUAGE_MODEL,
                RecognizerIntent.LANGUAGE_MODEL_FREE_FORM,
            )
            putExtra(RecognizerIntent.EXTRA_LANGUAGE, Locale.forLanguageTag(localeTag).toLanguageTag())
            putExtra(RecognizerIntent.EXTRA_PREFER_OFFLINE, preferOffline)
            putExtra(RecognizerIntent.EXTRA_PARTIAL_RESULTS, true)
        }
        recognizer.startListening(intent)
    }
}
