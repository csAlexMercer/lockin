-keep class com.dexterous.flutterlocalnotifications.** { *; }

# Keep generated plugin registration in release builds.
-keep class io.flutter.plugins.GeneratedPluginRegistrant { *; }

# Keep AndroidX startup initializers used by some dependencies.
-keep class androidx.startup.** { *; }