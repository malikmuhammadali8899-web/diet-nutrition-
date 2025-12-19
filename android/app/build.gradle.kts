plugins {
    id("com.android.application")
    id("kotlin-android")
    id("com.google.gms.google-services")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.classproject"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_11.toString()
    }

    defaultConfig {
        applicationId = "com.example.classproject"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    // 🔥 FIX — remove duplicate debug signingConfig
    // Flutter already creates debug signingConfig internally

    buildTypes {
        getByName("debug") {
            // uses auto-generated debug signing config
        }
        getByName("release") {
            // Using debug keystore for testing ONLY
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

flutter {
    source = "../.."
}

dependencies {
    // Firebase BoM controls all Firebase versions
    implementation(platform("com.google.firebase:firebase-bom:34.6.0"))

    // Firebase Authentication

    // (optional) Firebase Analytics
}
