# ROIBeer release rules.
#
# Saved clubs are persisted as JSON with Gson, using the Kotlin property names as keys.
# If R8 renames or strips those fields, previously saved data stops loading after an update,
# so the model classes and their field names must be kept as-is.
-keep class com.roibeer.app.MugClubEntry { *; }
-keepclassmembers class com.roibeer.app.MugClubEntry { *; }

# Gson reflection and generic type tokens (TypeToken<List<MugClubEntry>> needs Signature).
-keepattributes Signature, *Annotation*, EnclosingMethod, InnerClasses
-keep class com.google.gson.reflect.TypeToken { *; }
-keep class * extends com.google.gson.reflect.TypeToken
-dontwarn sun.misc.**
