package com.example.resqnow

import android.content.Intent
import android.content.pm.PackageManager
import android.content.pm.ResolveInfo
import android.app.AlertDialog
import android.content.SharedPreferences
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.resqnow/app_launcher"
    private val PREFS_NAME = "UnityAppPrefs"
    private val SELECTED_APP_KEY = "selected_unity_app"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "showAppChooser" -> {
                    try {
                        val prefs = getSharedPreferences(PREFS_NAME, MODE_PRIVATE)
                        val savedPackage = prefs.getString(SELECTED_APP_KEY, null)
                        
                        // If already saved, launch directly
                        if (savedPackage != null) {
                            launchApp(savedPackage, result)
                            return@setMethodCallHandler
                        }
                        
                        // Get all launchable apps
                        val mainIntent = Intent(Intent.ACTION_MAIN, null)
                        mainIntent.addCategory(Intent.CATEGORY_LAUNCHER)
                        
                        val apps = packageManager.queryIntentActivities(mainIntent, 0)
                            .sortedBy { it.loadLabel(packageManager).toString().lowercase() }
                        
                        // Create app names and packages arrays
                        val appNames = apps.map { 
                            it.loadLabel(packageManager).toString()
                        }.toTypedArray()
                        
                        val appPackages = apps.map { 
                            it.activityInfo.packageName 
                        }.toTypedArray()
                        
                        // Show dialog on UI thread
                        runOnUiThread {
                            AlertDialog.Builder(this)
                                .setTitle("Select AR App (Will be saved)")
                                .setItems(appNames) { dialog, which ->
                                    val selectedPackage = appPackages[which]
                                    
                                    // Save selection
                                    prefs.edit().putString(SELECTED_APP_KEY, selectedPackage).apply()
                                    
                                    // Launch the app
                                    launchApp(selectedPackage, result)
                                }
                                .setNegativeButton("Cancel") { dialog, _ ->
                                    dialog.dismiss()
                                    result.success("Cancelled")
                                }
                                .setNeutralButton("Reset Saved App") { dialog, _ ->
                                    prefs.edit().remove(SELECTED_APP_KEY).apply()
                                    dialog.dismiss()
                                    result.success("Reset")
                                }
                                .show()
                        }
                        
                    } catch (e: Exception) {
                        result.error("CHOOSER_ERROR", "Failed to show chooser: ${e.message}", null)
                    }
                }
                "launchApp" -> {
                    val packageName = call.argument<String>("packageName")
                    if (packageName != null) {
                        launchApp(packageName, result)
                    } else {
                        result.error("INVALID_ARGUMENT", "Package name is required", null)
                    }
                }
                "resetSavedApp" -> {
                    try {
                        val prefs = getSharedPreferences(PREFS_NAME, MODE_PRIVATE)
                        prefs.edit().remove(SELECTED_APP_KEY).apply()
                        result.success("Reset successful")
                    } catch (e: Exception) {
                        result.error("RESET_ERROR", "Failed to reset: ${e.message}", null)
                    }
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }
    
    private fun launchApp(packageName: String, result: MethodChannel.Result) {
        try {
            val launchIntent = packageManager.getLaunchIntentForPackage(packageName)
            if (launchIntent != null) {
                launchIntent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                launchIntent.addFlags(Intent.FLAG_ACTIVITY_CLEAR_TOP)
                startActivity(launchIntent)
                result.success("App launched: $packageName")
            } else {
                result.error("APP_NOT_FOUND", "App not found or has no launch activity", null)
            }
        } catch (e: Exception) {
            result.error("LAUNCH_ERROR", "Failed to launch app: ${e.message}", null)
        }
    }
}
