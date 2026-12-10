# Release builds are shrunk by R8. Room (used by WorkManager, which the
# Google Mobile Ads SDK pulls in) creates its generated *_Impl database
# classes by reflection, so R8 must not remove or rename them; otherwise the
# app crashes on first launch with
# "Failed to create an instance of androidx.work.impl.WorkDatabase".
-keep class * extends androidx.room.RoomDatabase { <init>(); }
-keep class androidx.work.impl.WorkDatabase_Impl { *; }
-keep class androidx.work.** { *; }
-dontwarn androidx.work.**
