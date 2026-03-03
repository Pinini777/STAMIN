# Solucion de Problemas y Errores de Compilacion

Este documento registra los errores de compilacion y configuracion de entorno encontrados durante el desarrollo de STAMIN, junto con sus causas identificadas y soluciones verificadas.

---

## Problemas de Entorno Android (Gradle y Kotlin)

### 1. Incompatibilidad de Version del NDK

Sintoma: el proceso de construccion falla indicando que se requiere una version especifica del NDK, por ejemplo `27.0.12077973`.

Causa: las dependencias nativas de ObjectBox requieren una version concreta del NDK de Android. Si no esta instalada, el build falla antes de compilar.

Solucion:
- Abrir el SDK Manager de Android Studio.
- Instalar la version del NDK indicada en el mensaje de error.
- Verificar que `ndkVersion` en `android/app/build.gradle.kts` coincida con la version instalada.

### 2. Version de Java no Soportada (Major Version 68)

Sintoma: error `unsupported class file major version 68` durante la construccion.

Causa: Gradle se esta ejecutando con Java 24, que aun no es compatible con el Android Gradle Plugin actualmente utilizado. La version major 68 del bytecode corresponde a Java 24.

Solucion:
- Definir `org.gradle.java.home` en `android/gradle.properties` apuntando a una instalacion de JDK 17 o JDK 21 (versiones LTS estables con soporte garantizado de AGP).

### 3. Error de Metadatos de Kotlin (Dependency Mismatch)

Sintoma: librerias como `package_info_plus` o `pedometer` fallan al compilar con un error de version de metadatos de Kotlin, por ejemplo: "esperando 1.9.0 pero encontrando 2.2.0".

Causa: algunas dependencias recientes han sido compiladas con Kotlin 2.x. Si el proyecto usa el plugin de Kotlin 1.x, los metadatos son incompatibles.

Solucion:
- Actualizar el `kotlin-gradle-plugin` en `android/settings.gradle.kts` a la version `2.1.0` o superior.

### 4. Plugin de Kotlin Desactualizado

Sintoma: warning o error durante el build indicando que el plugin de Kotlin no cumple con la version minima requerida por alguna dependencia.

Solucion:
- Verificar la version del plugin en `android/settings.gradle.kts` dentro del bloque `plugins`.
- Actualizar a la version mas reciente estable (actualmente `2.1.0`).

---

## Comandos de Diagnostico y Limpieza

Antes de reportar cualquier error de compilacion, ejecutar en orden:

```bash
flutter clean
flutter pub get
flutter doctor -v
```

`flutter clean` elimina los artefactos de build previos que puedan estar causando conflictos de cache.

`flutter pub get` resuelve y descarga las dependencias declaradas en `pubspec.yaml`.

`flutter doctor -v` genera un informe completo del entorno de desarrollo, incluyendo versiones de Flutter SDK, Dart, JDK, Android SDK y NDK instalados.

---

## Nota sobre Rutas en Windows

Flutter en Windows generalmente maneja rutas con espacios o caracteres especiales, pero es preferible instalar el SDK de Android en una ruta sin espacios para evitar posibles fallos intermitentes en herramientas del sistema de build (Gradle, aapt2) que no siempre escapan las rutas correctamente.
