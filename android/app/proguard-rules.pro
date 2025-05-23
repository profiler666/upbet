# Flutter
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Firebase
-keep class com.google.firebase.** { *; }
-keep class com.google.android.gms.** { *; }

# Keep native methods
-keepclasseswithmembernames class * { native <methods>; }

# Common Flutter plugin keep rules
-keep class io.flutter.plugins.sharedpreferences.** { *; }
-keep class io.flutter.plugins.imagepicker.** { *; }
-keep class io.flutter.plugins.pathprovider.** { *; }
-keep class io.flutter.plugins.firebase.** { *; }
-keep class io.flutter.plugins.urllauncher.** { *; }
-keep class io.flutter.plugins.connectivity.** { *; }
-keep class io.flutter.plugins.permissionhandler.** { *; }
-keep class io.flutter.plugins.sqflite.** { *; }
-keep class io.flutter.plugins.hive.** { *; }
-keep class io.flutter.plugins.hive_flutter.** { *; }
-keep class io.flutter.plugins.googlefonts.** { *; }
-keep class io.flutter.plugins.cachednetworkimage.** { *; }
-keep class io.flutter.plugins.shimmer.** { *; }