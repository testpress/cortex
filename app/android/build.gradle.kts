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

// Plugin modules that hardcode an old compileSdk. AGP 9 enforces the
// minCompileSdk declared in dependency AAR metadata, so these modules fail
// checkDebugAarMetadata until their compileSdk is raised. Keep this list
// minimal and drop an entry once upstream publishes a fixed version.
// The value matches flutter.compileSdkVersion used by the app module.
val pluginCompileSdkOverrides = mapOf("payu_checkoutpro_flutter" to 36)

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
