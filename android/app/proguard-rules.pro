# Flutter wrapper & embedding
-keep class io.flutter.app.** { *; }
-keep class io.flutter.plugin.** { *; }
-keep class io.flutter.util.** { *; }
-keep class io.flutter.view.** { *; }
-keep class io.flutter.** { *; }
-keep class io.flutter.plugins.** { *; }

# Keep sqflite classes
-keep class com.tekartik.sqflite.** { *; }

# Keep Kotlin metadata
-keepattributes *Annotation*,Signature,InnerClasses,EnclosingMethod
