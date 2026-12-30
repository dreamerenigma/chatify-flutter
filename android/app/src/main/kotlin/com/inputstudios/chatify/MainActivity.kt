package com.inputstudios.chatify

import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.content.pm.ShortcutInfo
import android.content.pm.ShortcutManager
import android.graphics.BitmapFactory
import android.graphics.drawable.Icon
import android.os.Build
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import com.inputstudios.chatify.audio.AudioFilesRepository
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import android.graphics.Bitmap
import android.graphics.Canvas
import android.content.pm.ResolveInfo
import java.io.ByteArrayOutputStream
import java.util.concurrent.Executors
import android.net.Uri

class MainActivity : FlutterFragmentActivity() {

    companion object {
        private const val PASSKEY_CHANNEL = "com.inputstudios.chatify/passkey"
        private const val SHORTCUT_CHANNEL = "com.inputstudios.chatify/shortcuts"
        private const val AUDIO_CHANNEL = "chatify/audio_files"
        private const val REQUEST_AUDIO_PERMISSION = 1001
        private const val INSTALLED_APPS_CHANNEL = "chatify/installed_apps"
        private const val REQUEST_EXTERNAL_APP = 2001

        private const val BROWSER_PICKER_CHANNEL = "chatify/browser_picker"
    }

    private val executor = Executors.newSingleThreadExecutor()
    private lateinit var audioRepository: AudioFilesRepository
    private var permissionResult: MethodChannel.Result? = null

    private var externalAppResult: MethodChannel.Result? = null

    // --------------------------------------------------
    // Flutter channels
    // --------------------------------------------------
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        audioRepository = AudioFilesRepository(applicationContext)
        setupPasskeyChannel(flutterEngine)
        setupShortcutChannel(flutterEngine)
        setupAudioChannel(flutterEngine)
        setupInstalledAppsChannel(flutterEngine)
        setupBrowserPickerChannel(flutterEngine)
    }

    // --------------------------------------------------
    // Passkey
    // --------------------------------------------------
    private fun setupPasskeyChannel(flutterEngine: FlutterEngine) {
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, PASSKEY_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "createPasskey" -> {
                    result.error("UNSUPPORTED", "Passkey временно отключен", null)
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
    private fun setupShortcutChannel(flutterEngine: FlutterEngine) {
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SHORTCUT_CHANNEL).setMethodCallHandler { call, result ->

            if (call.method != "pinChatShortcut") {
                result.notImplemented()
                return@setMethodCallHandler
            }

            if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) {
                result.error("UNSUPPORTED", "Требуется Android 8.0 или новее", null)
                return@setMethodCallHandler
            }

            val userId: String? = call.argument("userId")
            val username: String = call.argument<String>("username") ?: "Контакт"
            val imageBytes: ByteArray? = call.argument("imageBytes")

            if (userId.isNullOrBlank()) {
                result.error("INVALID_USER", "Не указан ID контакта", null)
                return@setMethodCallHandler
            }

            try {
                val shortcutManager =
                    getSystemService(ShortcutManager::class.java)

                if (!shortcutManager.isRequestPinShortcutSupported) {
                    result.error("UNSUPPORTED", "Рабочий стол не поддерживает закрепление ярлыков", null)
                    return@setMethodCallHandler
                }

                val launchIntent = Intent(this@MainActivity, MainActivity::class.java).apply {
                    action = Intent.ACTION_VIEW

                    putExtra("openChatUserId", userId)
                    putExtra("openChatUsername", username)

                    addFlags(Intent.FLAG_ACTIVITY_CLEAR_TOP or Intent.FLAG_ACTIVITY_SINGLE_TOP)
                }

                var shortcutIcon: Icon? = null

                if (imageBytes != null && imageBytes.isNotEmpty()) {
                    val bitmap = BitmapFactory.decodeByteArray(imageBytes, 0, imageBytes.size)

                    if (bitmap != null) {
                        shortcutIcon = Icon.createWithBitmap(bitmap)
                    }
                }

                if (shortcutIcon == null) {
                    shortcutIcon = Icon.createWithResource(this@MainActivity, R.mipmap.ic_launcher)
                }

                val shortcut = ShortcutInfo.Builder(this@MainActivity, "chat_$userId")
                    .setShortLabel(username.take(40))
                    .setLongLabel("Чат с $username")
                    .setIcon(shortcutIcon)
                    .setIntent(launchIntent)
                    .build()

                val accepted = shortcutManager.requestPinShortcut(shortcut, null)

                result.success(accepted)

            } catch (e: Exception) {
                result.error("SHORTCUT_ERROR", e.message ?: "Не удалось создать ярлык", null)
            }
        }
    }

    // --------------------------------------------------
    // Audio files
    // --------------------------------------------------
    private fun setupAudioChannel(flutterEngine: FlutterEngine) {
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, AUDIO_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "requestAudioPermission" -> {
                    requestAudioPermission(result)
                }

                "getAudioFiles" -> {
                    if (!hasAudioPermission()) {
                        result.error("PERMISSION_DENIED", "Audio permission is not granted", null)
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
                                result.error("QUERY_ERROR", e.message, null)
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
    // Installed apps
    // --------------------------------------------------
    private fun setupInstalledAppsChannel(flutterEngine: FlutterEngine) {
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, INSTALLED_APPS_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "getAvailableApps" -> {
                    executor.execute {
                        try {
                            val apps = getAvailableApps()

                            runOnUiThread {
                                result.success(apps)
                            }
                        } catch (e: Exception) {
                            runOnUiThread {
                                result.error("APPS_QUERY_ERROR", e.message ?: "Не удалось получить приложения", null)
                            }
                        }
                    }
                }
                "openApp" -> {
                    val packageName = call.argument<String>("packageName")
                    val mimeType = call.argument<String>("mimeType") ?: "*/*"

                    if (packageName.isNullOrBlank()) {
                        result.error("INVALID_PACKAGE", "Не указан packageName", null)
                        return@setMethodCallHandler
                    }

                    openExternalApp(packageName, mimeType, result)
                }

                else -> result.notImplemented()
            }
        }
    }

    private fun getAvailableApps(): List<Map<String, Any>> {
        val mimeTypes = listOf("image/*", "video/*", "application/pdf", "application/*", "text/*", "*/*")
        val apps = mutableMapOf<String, MutableSet<String>>()

        for (mimeType in mimeTypes) {

            val intent = Intent(Intent.ACTION_GET_CONTENT).apply {
                type = mimeType
                addCategory(Intent.CATEGORY_OPENABLE)
            }

            val resolvedApps = queryIntentActivitiesCompat(intent)
            for (resolveInfo in resolvedApps) {

                val packageName =
                    resolveInfo.activityInfo.packageName

                if (packageName == packageNameOfApp()) {
                    continue
                }

                apps.getOrPut(packageName) {
                    mutableSetOf()
                }.add(mimeType)
            }
        }

        return apps.mapNotNull { (packageName, supportedTypes) ->
            try {
                val packageInfo = packageManager.getApplicationInfo(packageName, 0)
                val appName = packageManager.getApplicationLabel(packageInfo).toString()
                val drawable = packageManager.getApplicationIcon(packageInfo)
                val bitmap = Bitmap.createBitmap(96, 96, Bitmap.Config.ARGB_8888)
                val canvas = Canvas(bitmap)

                drawable.setBounds(0, 0, canvas.width, canvas.height)

                drawable.draw(canvas)

                val outputStream = ByteArrayOutputStream()

                bitmap.compress(Bitmap.CompressFormat.PNG, 100, outputStream)
                bitmap.recycle()

                mapOf("packageName" to packageName, "appName" to appName, "icon" to outputStream.toByteArray(), "mimeTypes" to supportedTypes.toList())

            } catch (e: Exception) {
                null
            }
        }.sortedBy {
            it["appName"].toString().lowercase()
        }
    }

    private fun packageNameOfApp(): String {
        return applicationContext.packageName
    }

    // --------------------------------------------------
    // Browser picker
    // --------------------------------------------------
    private fun setupBrowserPickerChannel(flutterEngine: FlutterEngine) {
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "chatify/browser_picker").setMethodCallHandler { call, result ->
            when (call.method) {
                "showBrowserPicker" -> showBrowserPicker(result)
                else -> result.notImplemented()
            }
        }
    }

    private fun showBrowserPicker(result: MethodChannel.Result) {
        try {
            val intent = Intent(Intent.ACTION_VIEW, Uri.parse("https://www.google.com")).apply {
                addCategory(Intent.CATEGORY_BROWSABLE)
            }

            val activities = queryIntentActivitiesCompat(intent)

            android.util.Log.d("BrowserPicker", "Found handlers: ${activities.map { it.activityInfo.packageName }}")

            if (activities.isEmpty()) {
                result.error("NO_BROWSERS", "Не найдено приложений для открытия HTTPS-ссылок", null)
                return
            }

            val chooser = Intent.createChooser(intent, "Выберите браузер")

            startActivity(chooser)
            result.success(true)

        } catch (e: Exception) {
            android.util.Log.e("BrowserPicker", "Failed to show picker", e)

            result.error("BROWSER_PICKER_ERROR", e.message ?: "Не удалось открыть список браузеров", null)
        }
    }

    private fun queryIntentActivitiesCompat(intent: Intent): List<ResolveInfo> {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            packageManager.queryIntentActivities(intent, PackageManager.ResolveInfoFlags.of(PackageManager.MATCH_DEFAULT_ONLY.toLong()))
        } else {
            @Suppress("DEPRECATION")
            packageManager.queryIntentActivities(intent, PackageManager.MATCH_DEFAULT_ONLY)
        }
    }

    private fun openExternalApp(packageName: String, mimeType: String, result: MethodChannel.Result) {
        if (externalAppResult != null) {
            result.error("REQUEST_IN_PROGRESS", "Предыдущий запрос ещё не завершён", null)
            return
        }

        try {
            val intent = Intent(Intent.ACTION_GET_CONTENT).apply {
                type = mimeType
                addCategory(Intent.CATEGORY_OPENABLE)
                setPackage(packageName)
            }

            if (intent.resolveActivity(packageManager) == null) {
                result.error("APP_NOT_AVAILABLE", "Приложение больше недоступно", null)
                return
            }

            externalAppResult = result

            startActivityForResult(intent, REQUEST_EXTERNAL_APP)

        } catch (e: Exception) {
            externalAppResult = null
            result.error("APP_LAUNCH_ERROR", e.message ?: "Не удалось открыть приложение", null)
        }
    }

    @Suppress("DEPRECATION")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)

        if (requestCode == REQUEST_EXTERNAL_APP) {
            val result = externalAppResult ?: return

            externalAppResult = null

            if (resultCode == RESULT_OK) {
                val uri = data?.data

                if (uri != null) {
                    result.success(mapOf("uri" to uri.toString(), "mimeType" to (data.type ?: contentResolver.getType(uri) ?: "*/*")))
                } else {
                    result.success(null)
                }

            } else {
                result.success(null)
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
        return ContextCompat.checkSelfPermission(this, getAudioPermission()) == PackageManager.PERMISSION_GRANTED
    }

    private fun requestAudioPermission(result: MethodChannel.Result) {
        if (hasAudioPermission()) {
            result.success(true)
            return
        }

        if (permissionResult != null) {
            result.error("REQUEST_IN_PROGRESS", "Permission request is already running", null)
            return
        }

        permissionResult = result

        ActivityCompat.requestPermissions(this, arrayOf(getAudioPermission()), REQUEST_AUDIO_PERMISSION)
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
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
        externalAppResult?.error("ACTIVITY_DESTROYED", "Activity была закрыта", null)
        externalAppResult = null
        super.onDestroy()
    }
}
