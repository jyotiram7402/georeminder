import org.jetbrains.kotlin.gradle.dsl.JvmTarget

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin plugins.
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")
}

android {
    namespace = "com.jyotiram.georeminder"
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.jyotiram.georeminder"
        minSdk = 23
        targetSdk = 36
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        multiDexEnabled = true
    }

    buildTypes {
        release {
            // Signed with the debug key so `flutter build apk/appbundle` works
            // out of the box. Swap in a real upload key for Play Store releases
            // (see docs/BUILD_INSTRUCTIONS.md).
            signingConfig = signingConfigs.getByName("debug")

            // R8 code/resource shrinking is OFF by default to guarantee a clean
            // release build on any machine. proguard-rules.pro is ready if you
            // enable it after verifying on a device:
            //   isMinifyEnabled = true
            //   isShrinkResources = true
            //   proguardFiles(
            //       getDefaultProguardFile("proguard-android-optimize.txt"),
            //       "proguard-rules.pro",
            //   )
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
