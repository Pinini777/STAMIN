# **STAMIN 2.0: COMPETITION, TERRITORY & SECURITY SPECIFICATION**

**Versión:** 1.0 (Deep Mechanics)

**Scope:** Ligas, Conquista Territorial y Anti-Trampas

**Philosophy:** "Fair Play, Brutal Competition"

## **1\. SISTEMA DE LIGAS (THE ASCENSION)**

El corazón de la retención. No es solo "quién corre más", sino "quién es más consistente y eficaz".

### **1.1. Arquitectura de Divisiones**

El ecosistema se divide en 7 estratos. Cada liga tiene 3 subdivisiones (III, II, I) excepto la última.

1. **BRONZE (Hierro):** El punto de entrada. (Sub-div: III, II, I)  
2. **SILVER (Acero):** Usuarios activos ocasionales.  
3. **GOLD (Titanio):** El promedio comprometido.  
4. **PLATINUM (Cromo):** Atletas constantes.  
5. **DIAMOND (Neón):** Elite local.  
6. **OBSIDIAN (Sombra):** Top 1% regional.  
7. **AETHER (Luz):** Top 100 Global (Ranking numérico absoluto).

### **1.2. Mecánica de Temporada (The Weekly Cycle)**

* **Duración:** 7 días (Lunes 00:00 a Domingo 23:59).  
* **Grupos (Buckets):** Los usuarios se agrupan aleatoriamente en "Salas" de 30 personas de su mismo nivel.  
* **Ascenso/Descenso (The Cut):**  
  * **Zona de Ascenso (Top 5):** Suben a la siguiente división \+ Cofre de Recompensa (Items de Avatar).  
  * **Zona Segura (6 \- 25):** Se mantienen.  
  * **Zona de Peligro (Bottom 5):** Descienden de división.

### **1.3. Algoritmo de Puntaje Ponderado (Weighted Score)**

Para evitar que gane simplemente "quien tiene más tiempo libre", el puntaje se calcula con pesos específicos según la clase.

**Fórmula General:**

#### **![][image1]A. STRIDER (Corredor)**

* **Distancia (40%):** Volumen total.  
* **Ritmo/Pace (40%):** Velocidad relativa a su histórico (mejora personal).  
* **Elevación (20%):** Metros ganados (premia el esfuerzo en cuestas).

#### **B. ROAMER (Caminante)**

* **Pasos Totales (50%):** Volumen puro.  
* **Consistencia (40%):** Rachas de días consecutivos.  
* **Exploración (10%):** Cantidad de "Celdas Nuevas" visitadas (no repetir ruta).

#### **C. RIDER (Ciclista)**

* **Distancia (50%):** Volumen masivo.  
* **Velocidad Media (30%):** Intensidad.  
* **Potencia/Elevación (20%):** Esfuerzo.

## **2\. SISTEMA DE DOMINIO (TERRITORY WARS)**

Para manejar el "Robo de Territorios" de forma técnica y precisa, abandonamos la idea de polígonos superpuestos caóticos. Adoptamos el **Sistema de Grilla Geoespacial (H3 Hexagons)**.

### **2.1. El Concepto de "Celdas" (The Grid)**

* El mapa del mundo está dividido en hexágonos de \~50 metros de diámetro (H3 Resolución 9 o 10).  
* **Estado de una Celda:**  
  * OwnerID: Quién la posee actualmente.  
  * DefenseValue: Qué tan difícil es robarla (basado en el esfuerzo realizado para capturarla).  
  * Color: El color HEX del dueño.

### **2.2. Mecánica de Conquista (The Painting)**

1. El usuario corre. Su GPS traza una línea.  
2. El sistema calcula qué Celdas (Hexágonos) fueron atravesadas o encerradas por el Convex Hull.  
3. **Captura Virgen:** Si la celda no tiene dueño (Owner: null), pasa a ser tuya automáticamente.  
4. **Cálculo de Área Total:** Tu Dominio \= Cantidad de Celdas Tuyas \* Área de Celda.

### **2.3. Mecánica de Robo (The Heist)**

¿Qué pasa si User A corre por el territorio de User B?

* **Conflicto:** Se detecta intersección de celdas.  
* **La Batalla:** Se compara el Effort de la sesión actual de A vs. el DefenseValue de B en esa celda.  
  * *Ejemplo:* User B capturó la celda corriendo a 5:00 min/km (Defense: 80 pts).  
  * User A pasa por encima caminando (Attack: 20 pts) \-\> **Fallo. No se roba.**  
  * User A pasa haciendo sprints (Attack: 90 pts) \-\> **Éxito. La celda cambia de color.**  
* **Notificación:** "¡Alerta\! \[User A\] te ha robado 15 celdas en 'Parque Central'. ¡Recupéralas\!"

### **2.4. Ambigüedades Geométricas**

* **Pregunta:** ¿Si parto el territorio de otro por la mitad?  
* **Respuesta (Sistema de Celdas):** No importa. Como el territorio no es un polígono único, sino un conjunto de celdas (píxeles en el mapa), puedes robar una línea en el medio de su territorio, dejando un "camino de tu color" atravesando el suyo. Es visualmente impactante y técnicamente robusto.

## **3\. SISTEMA ANTI-CHEAT (THE WATCHDOG)**

Protección de la integridad competitiva mediante 3 anillos de seguridad.

### **3.1. Anillo 1: Validación Física (Physics Engine)**

Analizamos los datos crudos antes de guardarlos.

* **Speed Cap:**  
  * Si Velocidad \> 45 km/h en modo Runner \-\> **Flag** (Va en auto o moto).  
  * Si Velocidad \> 100 km/h en modo Bici \-\> **Flag**.  
* **Teleport Check:** Si la distancia entre dos puntos consecutivos (1 seg) es \> 20 metros \-\> **Flag** (GPS Spoofing).

### **3.2. Anillo 2: Cross-Check de Sensores (Sensor Fusion)**

* **GPS vs Pasos:** Si la sesión registra **5 km de distancia** pero el Podómetro del hardware registra **\< 100 pasos** \-\> **TRAMPA CONFIRMADA** (Usuario en monopatín eléctrico, auto o moto lenta).  
* **Acción:** La sesión se marca como INVALID y no suma para Ligas ni Territorios.

### **3.3. Anillo 3: Integridad del Dispositivo**

* **Mock Locations:** Verificar IsMockLocation en cada punto GPS (Android API). Si es true, descartar punto.  
* **Root/Jailbreak:** (Opcional para fase avanzada) Detectar si el dispositivo está rooteado para inyectar datos falsos.

### **3.4. Sistema de Reporte y Baneo (The Banhammer)**

* **Botón de Reporte:** En el perfil de un usuario sospechoso.  
* **Shadowban:** Si un usuario acumula 3 Flags de validación física, entra en "Shadowban".  
  * Él *cree* que está jugando y ganando territorios.  
  * Pero *nadie más* ve sus territorios ni aparece en los Leaderboards públicos.

## **4\. IDENTIDAD VISUAL: XP MAKER STYLE**

Confirmamos la estética **XP MAKER / RPG MAKER**.

* **Proporciones:** Cabezones (Chibi), cuerpo pequeño.  
* **Perspectiva:** Frontal o 3/4 isométrico.  
* **Personalización:**  
  * No usamos vectores. Usamos **Pixel Art PNGs**.  
  * El sistema debe soportar "Tinting" (Teñir) de sprites (ej: Usar un sprite de camiseta blanca y teñirlo de rojo por código para ahorrar assets).  
* **Animación:**  
  * Idle (Respirando).  
  * Walk (4 frames).  
  * Run (4 frames rápidos con estela de viento).

**FIN DE LA ESPECIFICACIÓN**

[image1]: <data:image/png;base64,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>