# 🏃‍♂️ STAMIN - Fitness RPG

**STAMIN** convierte tus carreras diarias en una aventura RPG. Gana experiencia (XP), sube de nivel y conquista territorios mientras mejoras tu salud.

![STAMIN Banner](assets/images/banner.png) *(Placeholder)*

## 🎮 Características (MVP)

### 📍 GPS Tracking de Precisión
- Rastreo en tiempo real usando `geolocator`.
- Dibuja tu ruta en el mapa con `flutter_map`.
- Métricas en vivo: Distancia, Tiempo, Ritmo, Velocidad.
- **Modo Background:** Sigue rastreando con la pantalla apagada (Android Foreground Service).

### ⚔️ Gamificación
- **Sistema de XP:** Gana puntos por cada kilómetro y minuto de esfuerzo.
- **Niveles:** Sube de nivel y desbloquea (futuros) logros.
- **Dominio:** Calcula el área aproximada de tu territorio conquistado.

### 🎨 Estética Retro
- Interfaz inspirada en videojuegos de 8-bit.
- Fuente pixelada `Press Start 2P`.
- Botones con sombras duras y bordes definidos.
- Mapa limpio estilo "Positron".

---

## 🏗️ Arquitectura Técnica

El proyecto sigue una arquitectura limpia (Clean Architecture) modularizada por features.

```ascii
lib/
├── core/               # Utilidades, Theme, Router, Widgets compartidos
├── features/
│   ├── home/           # Pantalla principal (Mapa)
│   ├── run_tracking/   # Lógica de GPS, DB y Sesiones
│   │   ├── data/       # Repositorios, Modelos (ObjectBox)
│   │   ├── domain/     # Entidades, Interfaces
│   │   └── presentation/ # UI, Controllers, Riverpod Notifiers
│   └── gamification/   # Lógica de XP y Niveles
└── main.dart           # Entry point
```

### Tecnologías Clave
- **Flutter** 3.29.0+
- **Riverpod:** Gestión de estado reactiva.
- **ObjectBox:** Base de datos NoSQL de alto rendimiento para guardar miles de puntos GPS sin lag.
- **Geolocator:** Acceso nativo al hardware GPS.

---

## 🚀 Setup y Compilación

### Requisitos Previos
- Flutter SDK instalado.
- Dispositivo Android (versión mínima SDK 21) o Emulador.
- Clave de API no requerida (Mapas usan OpenStreetMap/CartoDB).

### Pasos
1. **Clonar el repositorio:**
   ```bash
   git clone https://github.com/tu-usuario/stamin.git
   cd stamin
   ```

2. **Instalar dependencias:**
   ```bash
   flutter pub get
   ```

3. **Generar código de ObjectBox (si modificas modelos):**
   ```bash
   flutter pub run build_runner build
   ```

4. **Ejecutar en dispositivo:**
   ```bash
   flutter run --release
   ```

---

## 📝 Notas de Desarrollo
- **Persistencia:** Las sesiones se guardan solo al finalizar. Si la app se cierra bruscamente, el state se pierde (mejora pendiente para v2).
- **Mapa:** Usa tiles de CartoDB (gratis, pero requiere atribución).

© 2026 STAMIN Team. Hecho con ❤️ y código.
