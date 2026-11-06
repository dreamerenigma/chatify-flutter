
package com.inputstudios.chatify

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.content.pm.ShortcutInfo
import android.content.pm.ShortcutManager
import android.graphics.BitmapFactory
import android.graphics.drawable.Icon
import android.os.Build
import android.os.Bundle
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat

import com.inputstudios.chatify.audio.AudioFilesRepository

import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

import java.util.concurrent.Executors

class MainActivity : FlutterFragmentActivity() {

    companion object {
        private const val PASSKEY_CHANNEL =
            "com.inputstudios.chatify/passkey"

        private const val SHORTCUT_CHANNEL =
            "com.inputstudios.chatify/shortcuts"

        private const val AUDIO_CHANNEL =
            "chatify/audio_files"

        private const val REQUEST_AUDIO_PERMISSION = 1001
    }

    private val executor = Executors.newSingleThreadExecutor()

    private lateinit var audioRepository: AudioFilesRepository

    private var permissionResult: MethodChannel.Result? = null

    // --------------------------------------------------
    // Flutter channels
    // --------------------------------------------------

    override fun configureFlutterEngine(
        flutterEngine: FlutterEngine
    ) {
        super.configureFlutterEngine(flutterEngine)

        audioRepository = AudioFilesRepository(applicationContext)

        setupPasskeyChannel(flutterEngine)

        setupShortcutChannel(flutterEngine)

        setupAudioChannel(flutterEngine)
    }

    // --------------------------------------------------
    // Passkey
    // --------------------------------------------------

    private fun setupPasskeyChannel(
        flutterEngine: FlutterEngine
    ) {
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            PASSKEY_CHANNEL
        ).setMethodCallHandler { call, result ->

            when (call.method) {

                "createPasskey" -> {
                    result.error(
                        "UNSUPPORTED",
                        "Passkey временно отключен",
                        null
                    )
                }

                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    // --------------------------------------------------
    // Chat shortcuts
    // --------------------------------------------------

    private fun setupShortcutChannel(
        flutterEngine: FlutterEngine
    ) {
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            SHORTCUT_CHANNEL
        ).setMethodCallHandler { call, result ->

            if (call.method != "pinChatShortcut") {
                result.notImplemented()
                return@setMethodCallHandler
            }

            if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) {
                result.error(
                    "UNSUPPORTED",
                    "Требуется Android 8.0 или новее",
                    null
                )
                return@setMethodCallHandler
            }

            val userId: String? = call.argument("userId")

            val username: String =
                call.argument<String>("username") ?: "Контакт"

            val imageBytes: ByteArray? =
                call.argument("imageBytes")

            if (userId.isNullOrBlank()) {
                result.error(
                    "INVALID_USER",
                    "Не указан ID контакта",
                    null
                )
                return@setMethodCallHandler
            }

            try {
                val shortcutManager =
                    getSystemService(ShortcutManager::class.java)

                if (!shortcutManager.isRequestPinShortcutSupported) {
                    result.error(
                        "UNSUPPORTED",
                        "Рабочий стол не поддерживает закрепление ярлыков",
                        null
                    )
                    return@setMethodCallHandler
                }

                val launchIntent = Intent(
                    this@MainActivity,
                    MainActivity::class.java
                ).apply {
                    action = Intent.ACTION_VIEW

                    putExtra("openChatUserId", userId)
                    putExtra("openChatUsername", username)

                    addFlags(
                        Intent.FLAG_ACTIVITY_CLEAR_TOP or
                                Intent.FLAG_ACTIVITY_SINGLE_TOP
                    )
                }

                var shortcutIcon: Icon? = null

                if (imageBytes != null && imageBytes.isNotEmpty()) {
                    val bitmap = BitmapFactory.decodeByteArray(
                        imageBytes,
                        0,
                        imageBytes.size
                    )

                    if (bitmap != null) {
                        shortcutIcon = Icon.createWithBitmap(bitmap)
                    }
                }

                if (shortcutIcon == null) {
                    shortcutIcon = Icon.createWithResource(
                        this@MainActivity,
                        R.mipmap.ic_launcher
                    )
                }

                val shortcut = ShortcutInfo.Builder(
                    this@MainActivity,
                    "chat_$userId"
                )
                    .setShortLabel(username.take(40))
                    .setLongLabel("Чат с $username")
                    .setIcon(shortcutIcon)
                    .setIntent(launchIntent)
                    .build()

                val accepted = shortcutManager.requestPinShortcut(
                    shortcut,
                    null
                )

                result.success(accepted)

            } catch (e: Exception) {
                result.error(
                    "SHORTCUT_ERROR",
                    e.message ?: "Не удалось создать ярлык",
                    null
                )
            }
        }
    }

    // --------------------------------------------------
    // Audio files
    // --------------------------------------------------

    private fun setupAudioChannel(
        flutterEngine: FlutterEngine
    ) {
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            AUDIO_CHANNEL
        ).setMethodCallHandler { call, result ->

            when (call.method) {

                "requestAudioPermission" -> {
                    requestAudioPermission(result)
                }

                "getAudioFiles" -> {

                    if (!hasAudioPermission()) {
                        result.error(
                            "PERMISSION_DENIED",
                            "Audio permission is not granted",
                            null
                        )
                        return@setMethodCallHandler
                    }

                    executor.execute {
                        try {
                            val files = audioRepository.getAudioFiles()

                            runOnUiThread {
                                result.success(files)
                            }

                        } catch (e: Exception) {
                            runOnUiThread {
                                result.error(
                                    "QUERY_ERROR",
                                    e.message,
                                    null
                                )
                            }
                        }
                    }
                }

                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    // --------------------------------------------------
    // Audio permissions
    // --------------------------------------------------

    private fun getAudioPermission(): String {
        return if (Build.VERSION.SDK_INT >= 33) {
            Manifest.permission.READ_MEDIA_AUDIO
        } else {
            Manifest.permission.READ_EXTERNAL_STORAGE
        }
    }

    private fun hasAudioPermission(): Boolean {
        return ContextCompat.checkSelfPermission(
            this,
            getAudioPermission()
        ) == PackageManager.PERMISSION_GRANTED
    }

    private fun requestAudioPermission(
        result: MethodChannel.Result
    ) {
        if (hasAudioPermission()) {
            result.success(true)
            return
        }

        if (permissionResult != null) {
            result.error(
                "REQUEST_IN_PROGRESS",
                "Permission request is already running",
                null
            )
            return
        }

        permissionResult = result

        ActivityCompat.requestPermissions(
            this,
            arrayOf(getAudioPermission()),
            REQUEST_AUDIO_PERMISSION
        )
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)

        if (requestCode == REQUEST_AUDIO_PERMISSION) {

            val granted = grantResults.isNotEmpty() && grantResults[0] == PackageManager.PERMISSION_GRANTED

            permissionResult?.success(granted)

            permissionResult = null
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)

        setIntent(intent)
    }

    override fun onDestroy() {
        permissionResult?.error("ACTIVITY_DESTROYED", "Activity was destroyed before permission result", null)

        permissionResult = null

        executor.shutdown()

        super.onDestroy()
    }
}
