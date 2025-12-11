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
    afterEvaluate {
        plugins.withId("com.android.library") {
            try {
                val libExt = extensions.findByName("android") as? com.android.build.gradle.LibraryExtension
                if (libExt != null) {
                    val ns = libExt.namespace
                    if (ns == null || ns.isBlank()) {
                        val safeName = project.name.replace(Regex("[^A-Za-z0-9_]"), "_")
                        libExt.namespace = "com.example.$safeName"
                        println("Set namespace for ${project.name} -> ${libExt.namespace}")
                    }
                }
            } catch (e: Exception) {
                println("Namespace workaround skipped for ${project.name}: ${e.message}")
            }
        }
    }
}
