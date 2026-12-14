# Android practice build 1.3.0 (4)

December 13, 2026. Flutter 3.50.3, JDK 17, Android SDK 36, Gradle 9.5.0. Package com.jbraxton.stepquest, API 24 minimum. See signature.txt for the APK hash, ABI list and successful signature verification. The APK uses an Android test signing key. Both CLOUD and QA are off.

The initial release build lost its Gradle daemon during R8 optimization. For the downloadable practice APK the retry used two workers with shrinking and release lint disabled. This increases the file size. Flutter analysis passed separately. Run release lint before distribution. From android with local.properties configured and dependencies available, the corresponding Gradle command is

    ./gradlew :app:assembleRelease -Ptarget-platform=android-arm,android-arm64,android-x64 -Pshrink=false -x lintVitalRelease --max-workers=2 -Pkotlin.compiler.execution.strategy=in-process

This local check does not cover deployment, real step measurements, sign-in, delivery of notifications or live Firebase dashboards.

The earlier 1.1 Android emulator screenshots were removed with the retired artwork. Repeat installation and relaunch testing on this version before submission. A different test signing certificate may require removing the older practice app, which deletes its local save.
All twelve packaged PNG files matched the corresponding original uploads byte for byte. The signature was verified. The 1.3 APK has not been installed on a device in this check.
