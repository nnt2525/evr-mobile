import java.io.FileInputStream
import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    // ปลั๊กอินของ Flutter ต้องอยู่หลังปลั๊กอินของ Android และ Kotlin
    id("dev.flutter.flutter-gradle-plugin")
}

// ใช้ Firebase (Push) เฉพาะเมื่อมีไฟล์ android/app/google-services.json
// ไฟล์นี้ห้าม commit ถ้ายังไม่มี แอปต้อง build ผ่านและเปิดได้ตามปกติ
if (file("google-services.json").exists()) {
    apply(plugin = "com.google.gms.google-services")
}

// กุญแจเซ็นแอปสำหรับ Play Store อ่านจาก android/key.properties (ห้าม commit ดูตัวอย่างใน key.properties.example)
val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    FileInputStream(keystorePropertiesFile).use { keystoreProperties.load(it) }
}

android {
    namespace = "com.cpeup.evr"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        // flutter_local_notifications ต้องใช้ เพื่อให้คำสั่งเรื่องเวลาแบบใหม่ทำงานบน Android รุ่นเก่าได้
        isCoreLibraryDesugaringEnabled = true
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        // ชื่อประจำตัวแอปบน Play Store เปลี่ยนไม่ได้หลังอัปขึ้นไปแล้ว
        applicationId = "com.cpeup.evr"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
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
            // มี key.properties ใช้กุญแจจริง ไม่มีใช้กุญแจทดสอบ เพื่อให้ลองแบบ release ในเครื่องได้
            signingConfig =
                if (keystorePropertiesFile.exists()) signingConfigs.getByName("release")
                else signingConfigs.getByName("debug")
        }
    }
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}

flutter {
    source = "../.."
}
