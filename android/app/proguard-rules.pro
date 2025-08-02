# Razorpay keep rules
-keep class com.razorpay.** { *; }
-dontwarn com.razorpay.**

# Keep AndroidX annotation
-keep class androidx.annotation.Keep
-keep @interface androidx.annotation.Keep
