# Flutter & Firebase ProGuard / R8 rules for Skillora release builds

-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Keep Firebase model/serializer classes
-keepattributes Signature
-keepattributes *Annotation*
-keepclassmembers class com.google.firebase.** { *; }
-dontwarn com.google.firebase.**
