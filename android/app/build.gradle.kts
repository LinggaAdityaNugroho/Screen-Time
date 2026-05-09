plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services")
}

// ... (bagian plugins tetap sama)

android {
    namespace = "com.example.screen_time"
    compileSdk = flutter.compileSdkVersion

    ndkVersion = "28.2.13676358"

    // 🔥 PERBAIKAN: Signing Config yang benar untuk KTS
    signingConfigs {
        create("release") {
            val debugConfig = getByName("debug")
            keyAlias = debugConfig.keyAlias
            keyPassword = debugConfig.keyPassword // Ganti .body jadi .keyPassword
            storeFile = debugConfig.storeFile
            storePassword = debugConfig.storePassword
        }
    }

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        // Abaikan warning deprecated dulu, yang penting build jalan
        jvmTarget = "17" 
    }

    defaultConfig {
        applicationId = "com.example.screen_time"
        minSdk = 24 
        // 🔥 PERBAIKAN: Properti yang benar adalah targetSdkVersion
        targetSdk = flutter.targetSdkVersion 
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        getByName("release") {
            // 🔥 Hubungkan ke signingConfigs yang kita buat tadi
            signingConfig = signingConfigs.getByName("release")
            
            isMinifyEnabled = false
            isShrinkResources = false
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }
}


dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
    implementation(platform("com.google.firebase:firebase-bom:34.12.0"))
}

flutter {
    source = "../.."
}
