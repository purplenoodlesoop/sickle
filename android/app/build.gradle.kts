plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
    id("dev.flutter.flutter-gradle-plugin")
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
        applicationId = "app.sickle"
        minSdk = 29
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        ndk { abiFilters += "arm64-v8a" }
    }

    packaging {
        jniLibs.useLegacyPackaging = true
        jniLibs.excludes += listOf("lib/armeabi-v7a/**", "lib/x86_64/**", "lib/x86/**")
    }

    androidResources {
        ignoreAssetsPattern = "!.svn:!.git:!.ds_store:!*.scc:.*:!CVS:!thumbs.db:!picasa.ini:!*~"
    }

    // The release key lives outside the repository; nix run .#android-release names it and
    // its password, which the login keychain keeps, in these two variables.
    signingConfigs {
        create("release") {
            System.getenv("SICKLE_RELEASE_KEYSTORE")?.let { storeFile = file(it) }
            storePassword = System.getenv("SICKLE_RELEASE_PASSWORD")
            keyAlias = "sickle"
            keyPassword = System.getenv("SICKLE_RELEASE_PASSWORD")
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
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
}

flutter {
    source = "../../shell"
    target = "lib/android.dart"
}
