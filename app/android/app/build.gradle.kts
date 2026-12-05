import org.gradle.api.artifacts.component.ModuleComponentIdentifier
import java.util.zip.ZipFile

plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// These AARs ship -printmapping directives that write into Gradle's immutable transform cache.
val payuModulesWithMappingRules = setOf(
    "native-otp-assist",
    "payu-asset-library-android",
    "payu-checkout-pro",
    "payu-checkout-pro-base",
    "payu-checkout-pro-ui",
    "payu-core-networking",
    "payu-custom-browser",
    "payu-gpay",
    "payuanalytics",
    "phonepe-intent",
    "upisdk",
)

android {
    namespace = "com.example.app"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.example.app"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = if (project.findProject(":zoom") != null) 28 else flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        val host = project.findProperty("DEEP_LINK_HOST") as String? ?: "testpress.in"
        val whiteLabeledHost = project.findProperty("WHITE_LABELED_HOST") as String? ?: host
        manifestPlaceholders["deepLinkHost"] = host
        manifestPlaceholders["whiteLabeledHost"] = whiteLabeledHost
    }

    signingConfigs {
        create("release") {
            val keystorePath = project.findProperty("android.injected.signing.store.file") as String?
            if (!keystorePath.isNullOrEmpty()) {
                val keystoreFile = file(keystorePath)
                if (keystoreFile.exists()) {
                    storeFile = keystoreFile
                    storePassword = project.findProperty("android.injected.signing.store.password") as String?
                    keyAlias = project.findProperty("android.injected.signing.key.alias") as String?
                    keyPassword = project.findProperty("android.injected.signing.key.password") as String?
                }
            }
        }
    }

    buildTypes {
        release {
            val releaseSigning = signingConfigs.getByName("release")
            signingConfig = if (releaseSigning.storeFile != null) {
                releaseSigning
            } else {
                signingConfigs.getByName("debug")
            }
            proguardFiles(getDefaultProguardFile("proguard-android-optimize.txt"), "proguard-rules.pro")
            optimization.keepRules {
                ignoreFrom(*payuModulesWithMappingRules.map { "in.payu:$it" }.toTypedArray())
            }
        }
    }
}

androidComponents.onVariants(androidComponents.selector().withBuildType("release")) { variant ->
    val payuArchives = variant.runtimeConfiguration.incoming.artifactView {
        componentFilter { component ->
            component is ModuleComponentIdentifier &&
                component.group == "in.payu" && component.module in payuModulesWithMappingRules
        }
    }.files
    val generatePayuRules = tasks.register<GeneratePayuConsumerRules>(
        "generate${variant.name.replaceFirstChar { it.uppercaseChar() }}PayuConsumerRules",
    ) {
        archives.from(payuArchives)
        rulesFile.set(layout.buildDirectory.file("generated/payu/${variant.name}/consumer-rules.pro"))
    }
    variant.proguardFiles.add(generatePayuRules.flatMap { it.rulesFile })
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

configurations.all {
    if (project.findProject(":zoom") != null) {
        exclude(group = "eu.simonbinder", module = "sqlite3-native-library")
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.4")
    implementation("androidx.appcompat:appcompat:1.6.1")
}

if (file("google-services.json").exists()) {
    apply(plugin = "com.google.gms.google-services")
}

@CacheableTask
abstract class GeneratePayuConsumerRules : DefaultTask() {
    @get:InputFiles
    @get:PathSensitive(PathSensitivity.NAME_ONLY)
    abstract val archives: ConfigurableFileCollection

    @get:OutputFile
    abstract val rulesFile: RegularFileProperty

    @TaskAction
    fun generate() {
        val mappingDirective = Regex("^\\s*-printmapping(?:\\s|$)")
        val output = rulesFile.get().asFile
        output.parentFile.mkdirs()
        output.bufferedWriter().use { writer ->
            for (archive in archives.files.sortedBy { it.name }) {
                ZipFile(archive).use { aar ->
                    val rules = requireNotNull(aar.getEntry("proguard.txt")) {
                        "Review the PayU consumer rule filter for ${archive.name}: proguard.txt is missing."
                    }
                    writer.appendLine("# Consumer rules from ${archive.name}")
                    aar.getInputStream(rules).bufferedReader().useLines { lines ->
                        lines.filterNot(mappingDirective::containsMatchIn).forEach { writer.appendLine(it) }
                    }
                    writer.appendLine()
                }
            }
        }
    }
}
