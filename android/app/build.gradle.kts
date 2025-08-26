plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services") // Plugin Google Services
}

android {
    namespace = "com.dev.ndougalma_front"
    compileSdk = 34

    defaultConfig {
        applicationId = "com.dev.ndougalma_front"
        minSdkVersion flutter.minSdkVersion
             targetSdk = 34
        versionCode = 1
        versionName = "1.0"
    }

    buildTypes {
        release {
            isMinifyEnabled = false
            isShrinkResources = false
        }
    }
}

dependencies {
    implementation(platform("com.google.firebase:firebase-bom:33.1.2"))
    implementation("com.google.firebase:firebase-analytics")
}
