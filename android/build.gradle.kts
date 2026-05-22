allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}
subprojects {
    project.evaluationDependsOn(":app")
}

subprojects {
    val configureAndroid: Project.() -> Unit = {
        if (plugins.hasPlugin("com.android.library")) {
            val android = extensions.findByName("android")
            if (android != null) {
                try {
                    val getNamespace = android.javaClass.getMethod("getNamespace")
                    val setNamespace = android.javaClass.getMethod("setNamespace", String::class.java)
                    if (getNamespace.invoke(android) == null) {
                        val fallbackNamespace = "com.example.${name.replace("_", "").replace("-", "")}"
                        setNamespace.invoke(android, fallbackNamespace)
                        println("Injected namespace '$fallbackNamespace' into project '$name'")
                    }
                    
                    try {
                        val setCompileSdk = android.javaClass.getMethod("setCompileSdk", Int::class.java)
                        setCompileSdk.invoke(android, 34)
                    } catch (e: Exception) {
                        try {
                            val compileSdkVersion = android.javaClass.getMethod("compileSdkVersion", Int::class.java)
                            compileSdkVersion.invoke(android, 34)
                        } catch (e2: Exception) {}
                    }
                    
                    val manifestFile = file("src/main/AndroidManifest.xml")
                    if (manifestFile.exists()) {
                        var manifestContent = manifestFile.readText()
                        if (manifestContent.contains("package=")) {
                            manifestContent = manifestContent.replace(Regex("""package="[^"]+""""), "")
                            manifestFile.writeText(manifestContent)
                            println("Removed package attribute from manifest of project '$name'")
                        }
                    }
                } catch (e: Exception) {
                    // Ignore if reflection fails
                }
            }
        }
    }

    if (state.executed) {
        configureAndroid()
    } else {
        afterEvaluate {
            configureAndroid()
        }
    }
}



tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
