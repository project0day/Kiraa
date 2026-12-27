# KIRAA release rules — plugin-provided rules are merged automatically.
# Keep line numbers for readable production stack traces.
-keepattributes SourceFile,LineNumberTable
-renamesourcefileattribute SourceFile

# flutter_local_notifications serializes pending reminder payloads
-keep class com.dexterous.** { *; }

# geolocator / permission_handler use reflection-safe APIs
-keep class com.baseflow.** { *; }
