# Keep your Flutter app entry point
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.embedding.** { *; }

# Keep MainActivity and FlutterActivity
-keep class com.shersi.chennai_pg.MainActivity { *; }
-keep class io.flutter.embedding.android.FlutterActivity { *; }

# -- smart_auth plugin and Google Credentials API --
-keep class com.google.android.gms.auth.api.credentials.** { *; }
-dontwarn com.google.android.gms.auth.api.credentials.**

# -- Play Core and SplitInstall --
-keep class com.google.android.play.core.** { *; }
-dontwarn com.google.android.play.core.**

# -- Flutter PlayStore SplitApplication support --
-keep class io.flutter.embedding.android.FlutterPlayStoreSplitApplication { *; }
-keep class io.flutter.embedding.engine.deferredcomponents.** { *; }

# -- Razorpay SDK keep annotations --
-keep class proguard.annotation.Keep { *; }
-keep class proguard.annotation.KeepClassMembers { *; }
-dontwarn proguard.annotation.**

# -- Common AndroidX/Flutter plugin patterns --
-keep class androidx.** { *; }
-dontwarn androidx.**

# -- Prevent R8 from removing Flutter plugin classes using reflection --
-keep class io.flutter.** { *; }
-dontwarn io.flutter.**

# -- Google Play Tasks --
-keep class com.google.android.play.core.tasks.** { *; }
-dontwarn com.google.android.play.core.tasks.**

# -- Fix credentialToMap issue --
-keepclassmembers class * {
    @androidx.annotation.Keep *;
}