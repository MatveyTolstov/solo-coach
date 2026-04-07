import org.gradle.api.file.Directory

allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// Явный путь к `solocouchmobile/build` (родитель каталога `android/`).
// Относительные `../../build` от `layout.buildDirectory` на Windows иногда
// дают неверную базу и пустые/битые intermediates при merge ресурсов.
val newBuildDir: Directory =
    rootProject.layout.projectDirectory.dir("../build")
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
