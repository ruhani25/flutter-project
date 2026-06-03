plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android") // আধুনিক Kotlin plugin
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.lu_campus_wallet"
    compileSdk = flutter.compileSdkVersion

    // ✅ NDK version fix (NDK 27)
    ndkVersion = "27.0.12077973"

    compileOptions {
        // ✅ Use Java 17 (recommended for new Flutter/Gradle)
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        applicationId = "com.example.lu_campus_wallet"

        // ✅ Firebase Auth requires minSdk 23 or higher
        // Flutter config minSdk ছোট হলেও কমপক্ষে 23 নেবে
        minSdk = maxOf(23, flutter.minSdkVersion)

        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}
