allprojects {
    repositories {
        google()
        mavenCentral()
    }

    // razorpay_flutter asks for 'com.razorpay:checkout:1.6.+'. A '+' version makes Gradle
    // download maven-metadata.xml on every build, and Maven Central answers 429 (Too Many
    // Requests) to busy CI runners. Pinning the version skips that lookup.
    configurations.all {
        resolutionStrategy.eachDependency {
            if (requested.group == "com.razorpay" && requested.name == "checkout") {
                useVersion("1.6.41")
            }
        }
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

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
