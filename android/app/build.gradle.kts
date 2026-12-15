plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.tithi.periodtracker"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "com.tithi.periodtracker"
        // Android 8.0 (API 26) and newer, as decided in Phase 0.
        minSdk = 26
        // Follows Flutter's default, which tracks the current Play requirement.
        // Re-checked against Play's rules in Phase 11.
        targetSdk = flutter.targetSdkVersion
        // Version name and code come from `version:` in pubspec.yaml.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // Phase 11 replaces this with the upload-key signing config.
            // Until then, release builds are signed with the debug key so
            // `flutter run --release` works for performance testing.
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
