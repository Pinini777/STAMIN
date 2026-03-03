# **STAMIN 2.0: AVATAR SYSTEM SPECIFICATION (XP MAKER STYLE)**

**Versión:** 1.0 (Pixel Engine)

**Referencia Estética:** RPG Maker XP / Stardew Valley / Kaizer Sprites.

**Resolución Base:** 16-bit Style (High Pixel Density).

**Tech Stack:** Flutter CustomPainter \+ ImageShader para recoloreado dinámico.

## **1\. CONCEPTUALIZACIÓN VISUAL (The Look)**

El avatar no es una imagen estática; es un **Spritesheet Animado**.

Para el MVP y la v2.0, utilizaremos el estándar de la industria **4x4 Grid** (4 direcciones, 4 frames de animación), aunque inicialmente solo usaremos la vista **FRONTAL** (Dashboard/Perfil) y **LATERAL** (Mapa/Running).

### **1.1. Especificaciones del Canvas (Para Generación de Assets)**

* **Tamaño del Frame (Personaje):** 64x64 píxeles (proporción áurea para detalle Chibi).  
* **Tamaño del Spritesheet:** 256x256 píxeles (4 frames horizontal x 4 direcciones vertical).  
* **Estilo de Trazo:** Pixel Art limpio, "Outlines" (bordes) oscuros pero no negros puros (ej: marrón muy oscuro para piel), shading cel-shaded.

### **1.2. Direcciones del Spritesheet (Estándar RPG)**

* **Fila 1 (Top):** Down (Vista Frontal \- **Principal en Dashboard**).  
* **Fila 2:** Left (Vista Lateral Izquierda).  
* **Fila 3:** Right (Vista Lateral Derecha \- **Principal en Mapa**).  
* **Fila 4 (Bottom):** Up (Vista Trasera).

## **2\. ARQUITECTURA DE CAPAS (THE PAPER DOLL)**

El motor de renderizado (AvatarCompositor) apilará las imágenes en el siguiente orden estricto (Z-Index 0 es el fondo).

| Z-Index | Layer ID | Descripción | Propiedad de Color |
| :---- | :---- | :---- | :---- |
| 0 | aura | Efecto de resplandor (Territorio) | **Tinted (User Color)** |
| 1 | back\_hair | Pelo largo (detrás del cuello) | **Tinted (Hair Color)** |
| 2 | body | Cuerpo base (piel y anatomía) | **Tinted (Skin Tone)** |
| 3 | eyes | Ojos y expresión base | Original (Pupilas fijas) |
| 4 | socks | Calcetines (Opcional) | Original / Tinted |
| 5 | bottom | Pantalones / Shorts / Leggings | **Tinted (Primary/Sec)** |
| 6 | shoes | Zapatillas (**Item Clave**) | Original (Diseño único) |
| 7 | top | Camiseta / Musculosa / Sudadera | **Tinted (Primary/Sec)** |
| 8 | front\_hair | Flequillo y patillas | **Tinted (Hair Color)** |
| 9 | accessory\_face | Gafas, Máscaras, Barba | Original |
| 10 | accessory\_head | Gorras, Auriculares, Halos | Original |

## **3\. SISTEMA DE RECOLOREADO (DYNAMIC TINTING)**

Para evitar generar miles de imágenes, usaremos **Grayscale Masks** (Máscaras en escala de grises) para la ropa y el cuerpo.

* **Regla de Asset:** Los assets de ropa (top, bottom) y cuerpo (body) deben generarse en **Escala de Grises (Blanco, Gris, Negro)**.  
* **Lógica de Código:**  
  * El usuario selecciona "Rojo Fuego".  
  * Flutter aplica un ColorFilter.mode(color, BlendMode.modulate) sobre el sprite gris.  
  * *Resultado:* Los píxeles blancos se vuelven rojo brillante, los grises se vuelven rojo oscuro (sombra).  
* **Excepción:** Los shoes (Zapatillas) y accessories (Gafas) suelen tener diseños específicos multicolor, por lo que se cargarán a todo color sin tintado.

## **4\. ESTRUCTURA DE ARCHIVOS (ASSET TREE)**

Esta es la estructura que debes crear en la carpeta assets/ del proyecto. El agente leerá los archivos de aquí dinámicamente.

assets/  
└── avatar/  
    ├── bases/  
    │   ├── body\_male.png        (Grayscale)  
    │   ├── body\_female.png      (Grayscale)  
    │   └── eyes\_default.png     (Color)  
    ├── hair/  
    │   ├── hair\_spiked\_front.png (Grayscale)  
    │   ├── hair\_spiked\_back.png  (Grayscale)  
    │   ├── hair\_long\_front.png   (Grayscale)  
    │   └── hair\_long\_back.png    (Grayscale)  
    ├── clothes/  
    │   ├── top\_tank.png         (Grayscale \- Musculosa)  
    │   ├── top\_hoodie.png       (Grayscale \- Buzo)  
    │   ├── bottom\_shorts.png    (Grayscale \- Short Running)  
    │   └── bottom\_leggings.png  (Grayscale \- Calzas)  
    ├── shoes/  
    │   ├── shoe\_basic\_white.png (Color)  
    │   ├── shoe\_neon\_runner.png (Color)  
    │   └── shoe\_gold\_pro.png    (Color \- Unlockable)  
    └── accessories/  
        ├── acc\_cap\_backward.png (Color)  
        └── acc\_headphones.png   (Color)

## **5\. MODELO DE DATOS (CONFIGURACIÓN JSON)**

El AvatarConfig que guardaremos en ObjectBox tendrá este formato:

{  
  "gender": "male",  
  "skinColor": "0xFFE0AC69",  
  "hairId": "spiked",  
  "hairColor": "0xFF602020",  
  "eyeId": "default",  
  "topId": "hoodie",  
  "topColorPrimary": "0xFFFF0000",  
  "bottomId": "shorts",  
  "bottomColor": "0xFF1A1A1A",  
  "shoesId": "neon\_runner",  
  "accessoryId": "headphones",  
  "dominionColor": "0xFF00FF00"  
}

## **6\. LOGICA DE EDITOR (UI FLOW)**

La pantalla AvatarEditorScreen funcionará así:

1. **Preview en vivo (Centro):** Render del personaje animado (Idle) a escala 4x.  
2. **Selector de Categoría (Tabs):** Iconos de (Cuerpo, Pelo, Ropa, Zapas).  
3. **Carrusel de Items (Abajo):** Lista horizontal de los PNGs disponibles en assets.  
   * Los items bloqueados por nivel aparecen con un candado y en silueta negra.  
4. **Paleta de Colores (Derecha/Flotante):**  
   * Grid de colores predefinidos (Paleta STAMIN).  
   * Color Picker (Solo para usuarios Premium/Nivel alto, opcional).

## **7\. OPTIMIZACIÓN DE RENDIMIENTO**

* **Caching:** Al guardar el avatar, generaremos una **Snapshot (PNG aplanado)** de las 4 vistas y la guardaremos en el caché local del dispositivo.  
* **Uso:** En el Mapa y en las Listas de amigos, usaremos la Snapshot (1 sola imagen) en lugar de renderizar las 10 capas en tiempo real para mantener 60 FPS.  
* **Editor:** Solo el Editor y el Perfil principal usarán el renderizado por capas en vivo.

**FIN DE LA ESPECIFICACIÓN**