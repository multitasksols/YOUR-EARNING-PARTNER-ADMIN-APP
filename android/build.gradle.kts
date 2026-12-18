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
    val configureAndroid: Project.() -> Unit = {
        val android = extensions.findByName("android")
        if (android != null) {
            var updated = false
            for (method in android.javaClass.methods) {
                if ((method.name == "compileSdkVersion" || method.name == "setCompileSdkVersion" || method.name == "setCompileSdk") && method.parameterCount == 1) {
                    val paramType = method.parameterTypes[0]
                    if (paramType == Int::class.javaPrimitiveType || paramType == java.lang.Integer::class.java) {
                        try {
                            method.invoke(android, 36)
                            updated = true
                            break
                        } catch (_: Throwable) {
                        }
                    }
                }
            }
            if (!updated) {
                for (method in android.javaClass.methods) {
                    if ((method.name == "compileSdkVersion" || method.name == "setCompileSdkVersion") && method.parameterCount == 1) {
                        if (method.parameterTypes[0] == String::class.java) {
                            try {
                                method.invoke(android, "android-36")
                                break
                            } catch (_: Throwable) {
                            }
                        }
                    }
                }
            }
        }
    }

    if (name != "app") {
        if (state.executed) {
            configureAndroid()
        } else {
            afterEvaluate {
                configureAndroid()
            }
        }
    }
}

subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
