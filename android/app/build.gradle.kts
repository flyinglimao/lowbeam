import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// ---------------------------------------------------------------------------
// Release signing
//
// Reads `android/key.properties` (storeFile / storePassword / keyAlias / keyPassword).
// `storeFile` is resolved relative to `android/app/`.
//  - File present            -> release builds are signed with that key.
//  - File absent, local      -> falls back to the debug key and prints a warning.
//  - File absent, CI=true    -> a release build fails immediately.
// ---------------------------------------------------------------------------
val keyPropertiesFile = rootProject.file("key.properties")
val hasReleaseKey = keyPropertiesFile.exists()
val keyProperties = Properties().apply {
    if (hasReleaseKey) keyPropertiesFile.inputStream().use { load(it) }
}
val isCi = System.getenv("CI")?.equals("true", ignoreCase = true) == true

fun requireKeyProperty(name: String): String =
    keyProperties.getProperty(name)?.takeIf { it.isNotBlank() }
        ?: throw GradleException("android/key.properties 缺少 `$name`")

android {
    namespace = "com.flyinglimao.lowbeam"
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // NOTE: applicationId identifies this app on every device. Never change it after the
        // first release, otherwise updates will install as a different app.
        applicationId = "com.flyinglimao.lowbeam"
        minSdk = 26
        targetSdk = 37
        // Release builds get these from `flutter build apk --build-name --build-number`.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (hasReleaseKey) {
            create("release") {
                storeFile = file(requireKeyProperty("storeFile"))
                storePassword = requireKeyProperty("storePassword")
                keyAlias = requireKeyProperty("keyAlias")
                keyPassword = requireKeyProperty("keyPassword")
            }
        }
    }

    buildTypes {
        release {
            // R8 規則（保留 Shizuku UserService，見檔案內說明）。
            proguardFiles("proguard-rules.pro")
            signingConfig = if (hasReleaseKey) {
                signingConfigs.getByName("release")
            } else {
                signingConfigs.getByName("debug")
            }
        }
    }
}

// Decide what to do about a missing key only when a release build is actually requested,
// so `flutter test`, debug builds and unit tests keep working without a keystore.
gradle.taskGraph.whenReady {
    val releaseRequested = allTasks.any {
        it.project == project && it.name.contains("Release", ignoreCase = true)
    }
    if (releaseRequested && !hasReleaseKey) {
        if (isCi) {
            throw GradleException(
                "CI 上的 release build 需要 android/key.properties，但檔案不存在。" +
                    "請確認 keystore secrets 已設定並在 build 前產生該檔案。"
            )
        }
        logger.warn(
            "WARNING: android/key.properties 不存在，release build 改用 debug key 簽章。" +
                "這個 APK 不能拿來發版（之後無法用正式 key 更新）。"
        )
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    implementation("dev.rikka.shizuku:api:13.1.5")
    implementation("dev.rikka.shizuku:provider:13.1.5")

    testImplementation("junit:junit:4.13.2")
    // 單元測試在 JVM 上跑，沒有 Android 內建的 org.json。
    testImplementation("org.json:json:20240303")
}

flutter {
    source = "../.."
}
