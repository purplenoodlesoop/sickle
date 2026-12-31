import java.util.Properties

plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
    id("dev.flutter.flutter-gradle-plugin")
}

// Where Nix says who signs the updates and the releases, and what a test calls itself (nix/updates.nix).
val updates =
    Properties().apply {
        rootProject.file("updates.properties").takeIf { it.exists() }?.inputStream()?.use(::load)
    }

android {
    namespace = "app.sickle"
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        manifestPlaceholders["moltListen"] = updates.getProperty("listen", "")
        applicationId = updates.getProperty("app", "app.sickle")
        minSdk = 29
        targetSdk = flutter.targetSdkVersion
        versionCode = updates.getProperty("build")?.toIntOrNull() ?: flutter.versionCode
        versionName = flutter.versionName
        manifestPlaceholders["updateKey"] = updates.getProperty("key", "")
        manifestPlaceholders["releaseSigner"] = updates.getProperty("signer", "")
        ndk { abiFilters += "arm64-v8a" }
    }

    // The Android half of molt. Flutter registers plugins for an app of its own, not for one around it.
    sourceSets {
        getByName("main").java.srcDir("../../shell/packages/molt/android/src/main/kotlin")
    }

    packaging {
        jniLibs.useLegacyPackaging = true
        jniLibs.excludes += listOf("lib/armeabi-v7a/**", "lib/x86_64/**", "lib/x86/**")
    }

    androidResources {
        ignoreAssetsPattern = "!.svn:!.git:!.ds_store:!*.scc:.*:!CVS:!thumbs.db:!picasa.ini:!*~"
    }

    buildTypes {
        release {
            proguardFiles("proguard-rules.pro")
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

dependencies {
    implementation("org.mozilla.geckoview:geckoview:160.0.20261116130455")
    implementation("com.google.android.gms:play-services-code-scanner:16.1.0")
    implementation("androidx.fragment:fragment-ktx:1.8.9")
    implementation("androidx.core:core-ktx:1.17.0")
    implementation("androidx.lifecycle:lifecycle-runtime-ktx:2.9.4")
    implementation("androidx.media:media:1.7.1")
    implementation("org.bouncycastle:bcprov-jdk18on:1.86")
}

flutter {
    source = "../../shell"
    target = "lib/android.dart"
}
