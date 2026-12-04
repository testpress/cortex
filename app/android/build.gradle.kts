allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}

subprojects {
    tasks.withType<JavaCompile>().configureEach {
        sourceCompatibility = "17"
        targetCompatibility = "17"
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}

// Plugin modules that hardcode a compileSdk below the app's. AGP 9 enforces
// the minCompileSdk declared in dependency AAR metadata, so a module whose
// compileSdk is lower than its dependencies' minimum fails
// checkDebugAarMetadata. Raise them to the app's compileSdk
// (flutter.compileSdkVersion, 36 today) until upstream publishes fixed
// versions, and drop an entry once it does.
//
// `image_cropper` is not listed: it was fixed by upgrading to 12.2.1.
// `jni` is not listed on purpose: it pins 35 deliberately.
val pluginCompileSdkOverrides =
    mapOf(
        "connectivity_plus" to 36,
        "flutter_keyboard_visibility_temp_fork" to 36,
        "flutter_local_notifications" to 36,
        "flutter_secure_storage" to 36,
        "open_filex" to 36,
        "package_info_plus" to 36,
        "payu_checkoutpro_flutter" to 36,
        "permission_handler_android" to 36,
        "quill_native_bridge_android" to 36,
        "razorpay_flutter" to 36,
        "sqlite3_flutter_libs" to 36,
        "tpstreams_player_sdk" to 36,
    )

val raisePluginCompileSdk =
    object : org.gradle.api.Action<Project> {
        override fun execute(subproject: Project) {
            val compileSdkOverride = pluginCompileSdkOverrides[subproject.name]
            if (compileSdkOverride != null) {
                subproject.afterEvaluate {
                    subproject.extensions.findByName("android")?.withGroovyBuilder {
                        "compileSdkVersion"(compileSdkOverride)
                    }
                }
            }
        }
    }

subprojects(raisePluginCompileSdk)

// file_picker 11.x applies the Kotlin Gradle Plugin only below AGP 9 and
// expects AGP's built-in Kotlin above it. This app keeps
// android.builtInKotlin=false, and Flutter's KGP detection is textual: it sees
// file_picker's conditional `apply plugin: 'org.jetbrains.kotlin.android'`
// line, so Flutter does not apply KGP either, and the module's Kotlin sources
// are never compiled — its plugin class is missing when the app compiles.
// Apply KGP here the way Flutter does for plugins that never apply it, and
// keep the module on the same KGP version the app uses.
val configureFilePickerKotlin =
    object : org.gradle.api.Action<Project> {
        override fun execute(subproject: Project) {
            if (subproject.name != "file_picker") {
                return
            }
            subproject.buildscript.dependencies.add(
                "classpath",
                "org.jetbrains.kotlin:kotlin-gradle-plugin:2.4.0",
            )
            subproject.pluginManager.apply("kotlin-android")

            // The plugin also skips `kotlinOptions { jvmTarget = 17 }` on AGP 9,
            // so Kotlin falls back to the Gradle JVM while its Java still
            // compiles at 17, and KGP fails the JVM-target consistency check.
            // Align the module's Java target with the Kotlin default.
            subproject.afterEvaluate {
                subproject.extensions.findByName("android")?.withGroovyBuilder {
                    "compileOptions" {
                        "setSourceCompatibility"(JavaVersion.VERSION_21)
                        "setTargetCompatibility"(JavaVersion.VERSION_21)
                    }
                }
                subproject.tasks.withType<JavaCompile>().configureEach {
                    sourceCompatibility = "21"
                    targetCompatibility = "21"
                }
            }
        }
    }

subprojects(configureFilePickerKotlin)
