# Add project specific ProGuard rules here.
# You can learn more about ProGuard rules at:
# https://developer.android.com/studio/build/shrink-code

# Keep Flutter embedding and native methods
-keep class io.flutter.embedding.** { *; }
-keep class io.flutter.plugin.** { *; }
-keepclassmembers class * {
    native <methods>;
}

# Keep Firebase classes used via reflection
-keep class com.google.firebase.** { *; }

# Keep Kotlin metadata
-keep class kotlin.Metadata { *; }

# Add other rules as needed for libraries that use reflection or JNI.