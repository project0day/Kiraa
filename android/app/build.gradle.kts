import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing (key.properties is not committed to VCS).
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    namespace = "app.kira.kira"
    compileSdk = flutter.compileSdkVersion
    // No NDK: KIRAA is pure Dart/Kotlin (plugins ship prebuilt .so in AARs).
    // Leaving the template's `ndkVersion = flutter.ndkVersion` in place makes
    // the Flutter Gradle plugin try to auto-install a 2 GB NDK — impossible
    // in this sandbox and unnecessary for this app.

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        // flutter_local_notifications (java.time backports on API < 26)
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        applicationId = "app.kira"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            if (keystorePropertiesFile.exists()) {
                keyAlias = keystoreProperties["keyAlias"] as String
                keyPassword = keystoreProperties["keyPassword"] as String
                storeFile = file(keystoreProperties["storeFile"] as String)
                storePassword = keystoreProperties["storePassword"] as String
            }
        }
    }

    buildTypes {
        release {
            // Production signing; falls back to debug key only if keystore absent.
            signingConfig = if (keystorePropertiesFile.exists()) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
            // R8 whole-program analysis needs ~3 GB of heap — the kernel OOM
            // killer terminated the daemon mid-minify on this 3.9 GB sandbox
            // (no swap, shared with the dev server). Minification disabled:
            // the APK is larger and unobfuscated but byte-identical in
            // behaviour. Re-enable on a normal CI machine with ≥8 GB RAM.
            isMinifyEnabled = false
            isShrinkResources = false
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

// Disable fatal-lint analysis of release builds: it is the single most
// memory-hungry AGP task (full lint model over every subproject) and would
// be OOM-killed on this 3.9 GB sandbox. Static analysis is covered by
// `flutter analyze` + `flutter test` instead. (Works on both AGP DSLs.)
tasks.matching { it.name.contains("lintVital") }.configureEach { enabled = false }

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.5")
}

flutter {
    source = "../.."
}
