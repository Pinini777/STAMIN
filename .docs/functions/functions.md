# **STAMIN: MVP 2.0**

**Versión:** 2.0.0 (The Scale-Up)

**Estado:** Approved for Development

**Architect:** CTO / Antigravity Agent Lead

**Design Philosophy:** "XP Maker Aesthetics \+ Hardcore Fitness Metrics"

## **1\. VISIÓN DEL PRODUCTO: "TU VIDA COMO UN RPG"**

**STAMIN** evoluciona de un simple tracker GPS Running a un **Ecosistema de Competencia Gamificada, donde usuarios practican actividad física, con la competencia como incentivo**.

La premisa central es la **Persistencia de Identidad**: El usuario no "usa" la app; el usuario *vive* en la app a través de su Avatar y sus estadísticas acumuladas.

A partir del MVP, incluimos los nuevos tres pilares innegociables:

1. **Identidad Visual (Avatar Engine):** Personalización profunda inspirada en *XP Maker*.  
2. **Actividad Pasiva (The Lifeline):** Conteo de pasos 24/7 con reinicio diario.  
3. **Competencia Segmentada (The Leagues):** Justicia matemática entre Corredores, Caminantes y Ciclistas.

## **2\. MÓDULO A: MOTOR DE IDENTIDAD (AVATAR SYSTEM)**

Reemplazamos la idea de "Habbo" por la estética **XP MAKER**.

* **Referencia Visual:** Sprites 2D, vista frontal, proporciones "Chibi" pero detalladas (cabeza ligeramente grande, cuerpo expresivo).  
* **Tech Stack:** Flutter CustomPainter o Stack de imágenes PNG con canal Alpha.

### **2.1. Arquitectura de Capas (Layered Rendering)**

El avatar no es una imagen estática. Es una composición dinámica de Assets superpuestos. El renderizado ocurre en tiempo real.

**Orden de Capas (Z-Index de abajo hacia arriba):**

1. **Aura (Dominion Color):** Un resplandor difuso (BoxShadow o RadialGradient) detrás del personaje que representa su "Color de Territorio" elegido.  
2. **Base Body:** Piel y forma corporal. Variaciones de tono de piel (Skin 1-10).  
3. **Eyes/Face:** Expresión facial (Ojos pixel, cejas).  
4. **Bottom (Pantalones/Shorts):** Ropa inferior.  
5. **Shoes (Zapatillas):** **EL ITEM MÁS IMPORTANTE.** Define el estatus. (Ej: "Botas de Montaña", "Zapatillas Neón", "Ruedas de Fuego").  
6. **Top (Camiseta/Musculosa):** Ropa superior.  
7. **Hair (Pelo):** Estilo y color. Debe tener volumen y sombra propia.  
8. **Accessory (Gafas/Gorra/Auriculares):** Capa superior cosmética.

### **2.2. Personalización de Dominio (User Brand)**

* **Selección de Color:** El usuario elige un color HEX (ej: \#00FF00 Neon Green).  
* **Efecto Global:** Este color tiñe:  
  * El Aura del Avatar.  
  * Los Polígonos de Territorio en el mapa.  
  * El trazo de la ruta (Polyline).  
  * Los bordes de sus tarjetas de perfil.

### **2.3. Estructura de Datos (AvatarConfig)**

En la base de datos UserProfile, almacenaremos la configuración como un JSON embebido para flexibilidad futura:

@Entity()  
class AvatarConfig {  
  int id \= 0;  
  String skinToneId;  // ej: "skin\_04"  
  String hairStyleId; // ej: "hair\_punk\_spiked"  
  String hairColorHex; // ej: "\#FF0000"  
  String topId;       // ej: "top\_tank\_basic"  
  String bottomId;    // ej: "bottom\_shorts\_running"  
  String shoesId;     // ej: "shoes\_turbo\_v1"  
  String accessoryId; // ej: "acc\_headphones"  
  String dominionColorHex; // El color del usuario  
}

## **3\. MÓDULO B: MOTOR DE ACTIVIDAD PASIVA (THE LIFELINE)**

Requisito crítico: La app debe funcionar y recompensar aunque el usuario no salga a correr explícitamente.

### **3.1. Servicio de Podómetro Background (StepCounterService)**

* **Tecnología:** Utilizaremos pedometer (sensores nativos de hardware: Sensor.TYPE\_STEP\_COUNTER en Android) para mínimo consumo de batería. REQUISITO ESTRICTO: NO usar GPS para esto.  
* **Ciclo de Vida:**  
  * El sensor emite un evento cada vez que detecta un paso.  
  * El valor del sensor es *monótono creciente* (cuenta pasos desde que se encendió el celular, no se resetea solo).  
  * **Lógica de Reinicio Diario (Daily Reset Logic):**  
    1. Almacenar en ObjectBox: lastSensorValue y stepsAtMidnightOffset.  
    2. PasosHoy \= ValorSensorActual \- stepsAtMidnightOffset.  
    3. Un BackgroundWorker o una verificación en onResume (App Lifecycle) debe detectar si DateTime.now().day \!= savedDate.day.  
    4. Si cambió el día: Guardar DailyActivity ayer, actualizar stepsAtMidnightOffset \= ValorSensorActual, resetear UI a 0\.

### **3.2. Widget "Tamagotchi" en Home**

En la pantalla principal, se mostrará un contador:

* **Feedback Animado:**  
  * \< 2000 pasos: Avatar con animación de "Idle/Aburrido" (quieto).  
  * 2000 \- 8000 pasos: Avatar "Caminando" (animación suave de 2 frames).  
  * 10000 pasos: Avatar "Celebrando" o con efecto de fuego.

## **4\. MÓDULO C: SISTEMA DE COMPETENCIA (STAMIN LEAGUES)**

Para evitar injusticias, el sistema es **Segmentado** y **Normalizado**. Un ciclista hace 20km fácil; un caminante no.

### **4.1. Las Tres Disciplinas (Class System)**

El usuario tiene estadísticas separadas para cada rol. No se mezclan peras con manzanas.

1. **🏃 STRIDER (Corredor):** La clase de resistencia y velocidad.  
2. **🚶 ROAMER (Caminante):** Enfocada en volumen de pasos diarios, exploración urbana y constancia.  
3. **🚴 RIDER (Ciclista):** Enfocada en distancias largas y velocidad sostenida.

### **4.2. Algoritmo de Puntaje (StaminScore)**

Para los Leaderboards, no ordenamos por KM. Ordenamos por **StaminScore (SP)**, un valor calculado con alta precisión decimal para evitar empates.

**Fórmula de Cálculo Maestra:**

* **![][image1]Base Metric (Métrica Base):**  
  * *Run:* Distancia (km). Multiplicador **x100**.  
  * *Walk:* Pasos. Multiplicador **x0.01** (1000 pasos \= 10 pts).  
  * *Bike:* Distancia (km). Multiplicador **x25** (4km bici \= 1km run equivalencia).  
* **Decimal Breaker (El Desempate):**  
  Se suman decimales basados en la **Intensidad**:  
  * *Run/Bike:* (VelocidadPromedio km/h) / 100\.  
  * *Walk:* (Pasos / Minuto) / 1000\.  
  * *Ejemplo:* Correr 5km (500 pts) a 10km/h \= 500.10. Correr 5km a 12km/h \= 500.12. **Gana el más rápido.**

### **4.3. Tipos de Leaderboards (Competencias Simultáneas)**

Existirán 3 tablas de clasificación activas:

1. **La Liga Semanal (The Grind):**  
   * Resetea cada Domingo a las 23:59.  
   * **Divisiones:** Bronce, Plata, Oro, Platino, Diamante, Obsidiana (Top 100 Global).  
   * **Mecánica:** Ligas de 30 personas randomizadas. Los 5 primeros suben, los 5 últimos bajan.  
2. **Dominio Territorial (The Conquest):**  
   * Ordena por **Área Total Conquistada (m²)** acumulada en la temporada.  
   * Fomenta hacer rutas nuevas y "cerrar polígonos" grandes en lugar de repetir la misma línea recta.  
3. **La Maratón Diaria (Daily Steps):**  
   * Competencia global de pasos del día. Reset diario. Solo cuenta pasos, sin GPS.

## **PLAN DE EJECUCIÓN PARA EL AGENTE (ROADMAP v2.0)**

Esta es la secuencia lógica para construir sin romper el MVP.

1. **FASE A: Data & Sensors (Cimientos)**  
   * Implementar pedometer.  
   * Crear lógica de reinicio diario de pasos (BackgroundService).  
   * Actualizar ObjectBox Schemas (DailyActivity, UserProfile expandido).  
2. **FASE B: Avatar Engine (Visuales)**  
   * Importar assets de prueba estilo XP Maker (cuerpo, ojos, ropa) en assets/avatar/.  
   * Crear widget AvatarCompositor que apile las capas.  
   * Crear pantalla AvatarEditorScreen (Selector de colores y items).  
3. **FASE C: Refactor de Competencia (Lógica)**  
   * Implementar selectores de Run/Walk/Bike en el Home.  
   * Implementar fórmulas de StaminScore diferenciadas por actividad.  
   * Crear pantalla LeaderboardScreen (Listado dummy por ahora, preparado para cloud).  
4. **FASE D: Integración Final**  
   * Montar el nuevo Home con el Avatar animado y los Pasos en tiempo real.

**FIN DE LA ESPECIFICACIÓN TÉCNICA**

[image1]: <data:image/png;base64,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>