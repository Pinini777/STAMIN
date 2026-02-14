# Build Errors Log

## [2026-02-12] NDK Version Mismatch & Kotlin Plugin Outdated
- **Error:** The build failed due to an NDK version mismatch (Requires 27.0.12077973) and an outdated Kotlin Gradle Plugin.
- **Status:** Fixed.
- **Fix:** Explicitly set NDK version in `app/build.gradle.kts` and updated Kotlin plugin to `1.9.22` in `settings.gradle.kts`.

## [2026-02-12] Unsupported Class File Major Version 68 (Java 24)
- **Error:** Gradle build failed with `unsupported class file major version 68`. This indicates the build is running on Java 24 (or a preview version), which is likely not supported by the current Gradle/AGP capability or Kotlin compiler.
- **Status:** Fixed.
- **Fix:** Configured `org.gradle.java.home` in `android/gradle.properties` to point to `C:/Program Files/Eclipse Adoptium/jdk-21.0.2.13-hotspot`.

## [2026-02-12] Kotlin Compilation Error (Metadata Version Mismatch)
- **Error:** `package_info_plus` failed to compile because it depends on `kotlin-stdlib` 2.x (metadata version 2.2.0), but the project was using Kotlin Gradle Plugin 1.9.22 (which expects metadata 1.9.0).
- **Status:** Fixed.
- **Fix:** Upgraded Kotlin Gradle Plugin to `2.1.0` in `android/settings.gradle.kts` to support newer dependencies.
