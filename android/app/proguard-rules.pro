# Guava (pulled in by awesome_notifications) references J2ObjC compile-only
# annotations that are absent from the Android classpath. R8 treats that as a
# missing class unless this warning is suppressed. AGP generated the same rule
# in build/app/outputs/mapping/prodRelease/missing_rules.txt.
-dontwarn com.google.j2objc.annotations.RetainedWith
