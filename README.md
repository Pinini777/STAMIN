# STAMIN

STAMIN es una aplicacion movil de Running desarrollada en Flutter que combina rastreo GPS, conquista territorial y progresion RPG para motivar la actividad fisica diaria.

El proyecto es desarrollado por su laburante de confianza, con asistencia de Agentes, aplicando Skills. El IDE utilizado fue Antigravity. 

---

## Funcionalidades

**Rastreo GPS activo.** : Registra distancia, tiempo, velocidad y ritmo en tiempo real. Los datos se persisten localmente de forma inmediata (offline-first).

**Conquista territorial.**:(A MEJORAR)  Al finalizar una sesion, el sistema aplica el algoritmo Convex Hull sobre los puntos GPS para calcular y visualizar el area geografica conquistada.

**Sistema de XP y niveles.**:(A MEJORAR) Cada sesion otorga puntos de experiencia segun distancia y tiempo. Formula: 100 XP por kilometro + 5 XP por minuto.

**Podometro diario.** Conteo de pasos en segundo plano usando sensores del dispositivo. Reinicio automatico a medianoche. Historial semanal, mensual y anual.

**Audio retro.** Sintetizador PCM 8-bit generado en tiempo de ejecucion. No utiliza archivos de audio en disco.

---

## Stack Tecnologico

- Flutter 3 / Dart 3
- Riverpod (gestion de estado y dependencias)
- ObjectBox (base de datos local embebida, offline-first) (A CAMBIAR)
- flutter_map + OpenStreetMap (mapa vectorial)
- Geolocator (GPS en tiempo real)
- Pedometer (conteo de pasos)
- audioplayers (reproduccion de audio PCM sintetizado)

---

## Como ejecutar

1. Instalar dependencias:
   ```
   flutter clean
   flutter pub get
   ```

2. Generar codigo (ObjectBox + Riverpod):
   ```
   dart run build_runner build --delete-conflicting-outputs
   ```

3. Ejecutar en dispositivo:
   ```
   flutter run --release
   ```

Se requiere un dispositivo Android fisico o emulador con soporte de GPS para probar las funcionalidades de rastreo.

---

## Documentacion

La documentacion tecnica completa se encuentra en el directorio `.docs/`.

El punto de entrada es `.docs/INDEX.md`, que enlaza todos los documentos del proyecto, nombrados uno por uno (En ingles por que se lee mas fachero):

- ARCHITECTURE.md: estructura en capas y flujo de datos.
- STACK.md: tecnologias utilizadas y justificacion.
- CURRENT_STATE.md: estado actual del MVP e hitos completados.
- DATA_PERSISTENCE_LOCAL.md: entidades ObjectBox y contratos de repositorio.
- UI_UX.md: sistema de diseno, componentes y reglas visuales.
- TROUBLESHOOTING.md: errores conocidos y soluciones.
- SERVICES.md: documentacion de todas las funciones publicas de los servicios principales.

El subdirectorio `.docs/functions/` contiene especificaciones de funcionalidades futuras y en diseno.
