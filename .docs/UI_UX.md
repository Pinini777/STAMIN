# Guia de Estilo Visual (UI/UX) - STAMIN

Identidad visual: "Arcade Quest". Fusion de fitness moderno con estetica de videojuego retro. La aplicacion transmite ambicion, velocidad y nostalgia de juegos clasicos sin caer en clises de neon ni diseno generico.

Restriccion general: ningun cambio de UI debe alterar la logica de negocio, providers, GPS ni la base de datos. Las modificaciones visuales se limitan exclusivamente a la capa de presentacion.

---

## 1. Filosofia de Diseno

Modernidad: los datos de carrera en tiempo real (distancia, ritmo, velocidad) utilizan la tipografia Inter Black para maxima legibilidad incluso en movimiento.

Retro: los encabezados de nivel, botones de accion principal y elementos de gamificacion usan la fuente "Press Start 2P", siempre en mayusculas.

Fusion: las esquinas pixel-notch coexisten con superficies limpias. Los degradados vibrantes contrastan con sombras duras de estilo retro.

Map-First: el mapa ocupa el 100% de la pantalla. Toda la interfaz flota sobre el sin obstruiro.

---

## 2. Paleta de Colores

Definida en `lib/core/theme/app_colors.dart`.

### Colores de Marca

`primary` - Arcade Yellow `#FFCA28`. Color principal de marca. Se usa para CTAs, territorio GPS, barra de XP y acentos principales.

`secondary` - Crimson Arcade `#E63946`. Indica urgencia: pausar, detener y estados de error. Contrasta con el amarillo.

`accent` - Power Violet `#7B2FBE`. Usado para XP, niveles, logros y elementos de gamificacion especiales.

`success` - Victory Green `#2ECC71`. Indica exito, accion completada o reanudar tracking.

`xpGold` - XP Gold `#FFD700`. Barras de experiencia, medallas y efectos de level-up.

### Modo Claro (Default)

`backgroundLight` `#FAFAF8` - Fondo general. Off-white calido, no esteril.
`surfaceLight` `#FFFFFF` - Tarjetas y contenedores elevados.
`surfaceVariantLight` `#F2F0EC` - Inputs y chips no seleccionados.
`textPrimaryLight` `#1D1D1F` - Texto principal.
`textSecondaryLight` `#6E6E73` - Etiquetas secundarias y labels.
`textDisabledLight` `#AEAEB2` - Placeholders e iconos inactivos.
`dividerLight` `#E5E5EA` - Separadores horizontales.

### Modo Oscuro (Deep Navy)

`backgroundDark` `#0F1923` - Fondo principal. Azul marino profundo, no negro puro.
`surfaceDark` `#1A2736` - Tarjetas y contenedores elevados.
`surfaceVariantDark` `#243447` - Inputs y chips no seleccionados.
`textPrimaryDark` `#F5F5F7` - Texto principal. Blanco suave.
`textSecondaryDark` `#98989D` - Etiquetas secundarias y labels.
`textDisabledDark` `#48484A` - Placeholders e iconos inactivos.
`dividerDark` `#38383A` - Separadores horizontales.

### Gradientes

`questGradient` - De `#FFCA28` a `#7B2FBE`. Amarillo a Violeta. Usado en el boton principal de accion (INICIAR).

`sunsetGradient` - De `#FFCA28` a `#E63946`. Amarillo a Carmesi. Usado en acciones premium o especiales.

---

## 3. Tipografia

Datos en movimiento: fuente Inter (Black 900, Bold 700). Se usa para distancia, ritmo y tiempo en la pantalla de carrera activa. TamaÃ±o grande para legibilidad inmediata.

Identidad retro: fuente "Press Start 2P". Se usa en encabezados de nivel, botones CTA y todos los labels de gamificacion. Siempre en mayusculas.

Datos secundarios: fuente Inter (Regular 400, Medium 500). Se usa en descripciones, sub-labels y texto de la pantalla de ajustes.

---

## 4. Design System - Componentes Reutilizables

### PixelButton
Archivo: `lib/core/widgets/pixel_button.dart`

Forma: esquinas pixel-notch mediante `PixelNotchClipper`. No se usa `borderRadius`.
Sombra: offset duro de 4px sin blur, generando efecto 3D pixelado.
Texto: fuente "Press Start 2P" en mayusculas.
Relleno: acepta `Gradient` (quest o sunset) o un color solido.
Bordes: transparentes en modo oscuro, negros en modo claro. No se usan colores de acento para bordes.
Estado presionado: desplazamiento de 4px hacia abajo-derecha, simulando el "pulsar" de un boton fisico.
Touch target: minimo 56px de alto, cumpliendo las guias de Android e iOS.

### PixelContainer
Archivo: `lib/core/widgets/pixel_container.dart`

Forma: `PixelNotchClipper` en las esquinas. No se usa `BorderRadius.circular`.
Sin bordes de color: la identidad visual la proveen la forma pixel-notch y la sombra offset.
Sombra: 3px offset, negra con alpha (0.4 en modo oscuro, 0.08 en modo claro).
Fondo: `Theme.of(context).colorScheme.surface` por defecto.

### PixelIcon
Archivo: `lib/core/widgets/pixel_icon.dart`

Renderizado con `FilterQuality.none` (Nearest-Neighbor) para preservar los pixeles de los assets PNG.
Muestra un icono de Material Icons como fallback si el asset no existe en el bundle.
Acepta un parametro `color` para tintado.

### PixelBorder
Archivo: `lib/core/widgets/pixel_border.dart`

`PixelNotchClipper`: clipper que genera la muesca pixelada en las 4 esquinas de un widget.
`PixelBorderPainter`: CustomPainter que dibuja el fill y el stroke con la forma pixel-notch.

### PixelHumanSilhouette (Animacion de Llama)
Archivo: `lib/features/activity/presentation/widgets/pixel_human_silhouette.dart`

Widget animado que representa el nivel de actividad del usuario mediante una llama pixel art en una matriz de 9x12 celdas. Cambia de forma y color segun el nivel de pasos:

- Resting (menos de 1000 pasos): llama pequeÃ±a en tonos grises y cyan frio. Representa reposo.
- Active (1000 a 5000 pasos): llama viva en naranja, rojo y amarillo vibrante. Representa actividad moderada.
- OnFire (mas de 5000 pasos): llama epica en morado neon, magenta y dorado. Representa maximo rendimiento.

La animacion incluye particulas que ascienden (efecto chispa) usando entropia aleatoria en la matriz y un `AnimationController` loop de 800ms.

### PixelStepCounter
Archivo: `lib/features/activity/presentation/widgets/pixel_step_counter.dart`

Widget compacto que combina `PixelHumanSilhouette` mas los datos numericos de pasos.

Layout: Row con la llama a la izquierda (48x48px) y una columna con el label del nivel y el conteo de pasos formateado.
Label dinamico: "RESTING", "ACTIVE" o "ON FIRE!" en "Press Start 2P" con el color correspondiente al nivel.
Formato de pasos: separador de miles (NumberFormat). A partir de 10,000 pasos se muestra en formato compacto (ej: 12.5K).
Contenedor: envuelto en `PixelContainer`.

---

## 5. El Mapa

### Proveedores de Tiles

Modo claro: CartoDB Voyager (`rastertiles/voyager`). Mapa limpio y moderno con calles legibles.

Modo oscuro: CartoDB Dark Matter (`dark_all`) con un `ColorFiltered` superpuesto en azul marino (`#0F1923` al 25% de opacidad). Preserva la legibilidad de las calles con un tinte coherente con la paleta de la app.

### Territorio Conquistado (Poligono GPS)

Relleno: Arcade Yellow semitransparente al 35-40%.
Borde: punteado grueso (`isDotted: true`, `strokeWidth: 6`) para look digital y pixelado.
Color del borde: Arcade Yellow solido.

### Ruta (Polyline)

Color: Arcade Yellow.
Ancho: 5px con glow de 10px para efecto gaming.

### Marcador de Usuario

Tres capas: glow exterior, anillo blanco y token interior en Arcade Yellow.
Animacion pulsante mediante `AnimationController` y `Tween`.

---

## 6. Pantallas

### MainScreen (Map-First)
Archivo: `lib/features/home/presentation/pages/main_screen.dart`

El mapa ocupa el 100% de la pantalla.

Header flotante: `PixelContainer` con nombre del usuario, nivel de XP, barra de progreso y un icono dinamico que cambia segun el tipo de actividad seleccionado:
- Runner: asset `run.png` (fallback `Icons.directions_run_rounded`).
- Cyclist: asset `bike.png` (fallback `Icons.directions_bike_rounded`).
- Walker: asset `walk.png` (fallback `Icons.directions_walk_rounded`).

Step Counter: widget `PixelStepCounter` posicionado en la esquina con la llama animada y los pasos del dia.

Bottom Panel: card con el selector de tipo de actividad y el boton INICIAR con `questGradient`.

FABs (columna derecha): Settings, History y Recenter. Todos usan `PixelIcon` con assets PNG. La forma es `BeveledRectangleBorder`, no `CircleBorder`.

### RunScreen (Carrera Activa)
Archivo: `lib/features/run_tracking/presentation/pages/run_screen.dart`

Mapa en tiempo real con polyline de la ruta actual y marcador pulsante del usuario.

Metrics Bar superpuesta: distancia, ritmo y tiempo en tipografia Inter Black con fondo glass semitransparente.

Controles de sesion (`RunControls`): botones PAUSAR, REANUDAR y FINALIZAR con sonidos retro correspondientes al estado.

### RunSummaryScreen (Resumen Post-Carrera)
Archivo: `lib/features/run_tracking/presentation/pages/run_summary_screen.dart`

Split View: 55% superior con el mapa del territorio conquistado, 45% inferior con los datos de la sesion.

Barra de XP animada con counter numerico incremental durante 1.5 segundos.

Stat cards en `PixelContainer` con distancia, tiempo, velocidad y area conquistada.

Separador dorado (XP Gold) entre la zona del mapa y la zona de datos.

### ActivityHistoryScreen
Archivo: `lib/features/activity/presentation/pages/activity_history_screen.dart`

Vista con tabs WEEK, MONTH y YEAR para el historial de pasos diarios.

Tab Bar en "Press Start 2P" con indicador amarillo.

Hero Total: total de pasos del periodo en "Press Start 2P" a 22px en color XP Gold.

Stats Row (3 tarjetas en `PixelContainer`):
- DIARIO: promedio de pasos diarios considerando solo dias con actividad registrada. Icono `trending_up`. Color Primary.
- BEST: maximo de pasos en un dia del periodo. Icono `emoji_events`. Color Secondary.
- RACHA: dias consecutivos con 4,000 pasos o mas. Icono `local_fire_department`. Color Success.

Grafico de barras pixel:
- Forma: `BeveledRectangleBorder`. Sin borderRadius circular.
- Color por nivel de actividad: gris para reposo (menos de 4K pasos), amarillo para activo (4K a 8K), carmesi para on fire (8K o mas).
- Animacion: `TweenAnimationBuilder` por barra con delay escalonado (300ms mas 30ms por indice, easeOutCubic).
- Dia actual marcado con un punto dorado debajo de la barra y label en XP Gold.
- Agrupacion Year: se muestran totales mensuales con umbrales escalados factor x15.
- Valores de pasos rotados 90 grados sobre la barra en formato compacto (1.2K, 45K).

### QuestLog (Historial de Sesiones)
Archivo: `lib/features/home/presentation/pages/history_screen.dart`

AppBar con titulo "QUEST LOG" en "Press Start 2P" a 13px.

Resumen global en `PixelContainer`: total de sesiones, kilometros, horas y XP acumulado.

Session Cards con entrada animada (FadeTransition + SlideTransition, 400ms easeOutCubic, delay de 60ms por indice).

Layout de cada card: barra de acento vertical de 4px en color de actividad, zona de icono de 56px, datos de la sesion y columna de XP y area territorial.

Personalidad visual por tipo de actividad:
- RUNNER: color Carmesi `#E63946`, badge con texto blanco, stat especial = ritmo (pace /km).
- BIKER: color Violeta `#7B2FBE`, badge con texto blanco, stat especial = velocidad (km/h).
- WALKER: color Amarillo `#FFCA28`, badge con texto negro, stat especial = pasos estimados.

Estado vacio: icono `history` a 48px con el mensaje "NO QUESTS YET" en "Press Start 2P".

Sesiones con distancia menor a 1.0 metro se eliminan automaticamente al construir la lista. Nunca se muestran al usuario.

### Dialogo de Sesion Sin Movimiento

Se muestra cuando el usuario intenta finalizar una sesion sin haberse desplazado ningun metro.

Contenedor con `BeveledRectangleBorder(4)` y fondo surface del tema.
Titulo "ESPERA!" en "Press Start 2P" a 14px, color Primary.
Mensaje principal en "Press Start 2P" explicando que no hubo movimiento.
Submensaje en Inter preguntando si guardar de todas formas.
Dos botones: VOLVER (reanuda el tracking) y GUARDAR (procede con el guardado normal).

La evaluacion ocurre antes de llamar a `stopTracking()`. Si el usuario elige VOLVER, la sesion se reanuda sin perdida de datos.

### SettingsScreen
Archivo: `lib/features/settings/presentation/pages/settings_screen.dart`

Toggle Modo Oscuro/Claro con animacion de rotacion del icono sol/luna.
Secciones organizadas en `PixelContainer`.
Labels en "Press Start 2P".

---

## 7. Animaciones y Microinteracciones

Carga de datos: `CircularProgressIndicator` en Arcade Yellow.

XP ganada: barra animada durante 1.5 segundos con counter numerico incremental.

Level Up: SnackBar con fondo Power Violet y texto en "Press Start 2P".

Pulso de ubicacion: marcador con glow pulsante, AnimationController en loop de 1.5 segundos.

Boton presionado: desplazamiento de 4px con desaparicion de sombra. Efecto "push" fisico.

Toggle de tema: `AnimatedSwitcher` con rotacion del icono sol/luna.

Selector de actividad: `AnimatedContainer` de 200ms, expansion suave del chip seleccionado.

Animacion de llama (PixelHumanSilhouette): loop de 800ms con variacion de opacidad y ascenso de particulas.

Bounce al cambiar nivel: `TweenSequence` (1.0 a 1.15 a 0.95 a 1.0, 350ms) con `Transform.scale`.

Quest Log Cards: FadeTransition + SlideTransition de 400ms con delay escalonado de 60ms por tarjeta.

Barras del grafico de pasos: `TweenAnimationBuilder` por barra, crecen de 0 a su altura final en 300ms mas 30ms por indice.

---

## 8. Reglas de Bordes - Estetica Pixel Art

Regla absoluta: no se usan bordes circulares en ninguna parte de la aplicacion. Esto incluye `BorderRadius.circular`, `BoxShape.circle` y `CircleBorder`.

Regla absoluta: no se usan colores de borde distintos al fondo del contenedor. Los contenedores se identifican por su forma (PixelNotchClipper) y su sombra pixel offset, no por bordes visibles de color.

Shapes a nivel de tema (en `app_theme.dart`):
- `ElevatedButton`: `BeveledRectangleBorder(borderRadius: BorderRadius.circular(4))`.
- `Card`: `BeveledRectangleBorder(borderRadius: BorderRadius.circular(4))`.
- `FloatingActionButton`: `BeveledRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(4)))`.
- `InputDecoration`: `OutlineInputBorder(borderRadius: BorderRadius.zero)`.

Reglas para `BoxDecoration`:
- Usar `borderRadius: BorderRadius.zero` o no declarar borderRadius.
- Nunca usar `shape: BoxShape.circle`.
- Nunca usar `Border.all(color: ...)` con un color distinto al fondo.
- Para contenedores con identidad visual, usar `ClipPath` con `PixelNotchClipper`.

`ClipRRect`: solo se usa con `borderRadius: BorderRadius.zero`. Para clipping con identidad, usar `ClipPath` con `PixelNotchClipper`.

---

## 9. Extensions de BuildContext

Definidas en `lib/core/theme/theme_extensions.dart`.

`context.mapTileUrl` - Devuelve la URL del proveedor de tiles segun el tema activo (CartoDB Voyager para claro, CartoDB Dark Matter con overlay para oscuro).

`context.glassColor` - Devuelve el color de fondo del panel de metricas en modo "glass" (semitransparente, coherente con el tema activo).

`context.glassBorderColor` - Devuelve el color de borde del panel glass (sutil, coherente con el tema).

---

## 10. Accesibilidad

Touch targets: minimo 48x48 dp en Android, 44pt en iOS.

Contraste de texto: ratio minimo de 4.5:1 para texto de cuerpo y 3:1 para texto grande.

Arcade Yellow `#FFCA28` sobre fondo oscuro cumple WCAG AA para botones y texto grande. Sobre fondo claro, usar solo para elementos grandes como botones e iconos. Para labels pequeÃ±os sobre fondo claro, usar una variante oscurecida o el color `textPrimaryLight`.

Color `onPrimary` es negro `#1A1A1A`: el texto sobre cualquier boton amarillo debe ser siempre oscuro para garantizar contraste suficiente.

