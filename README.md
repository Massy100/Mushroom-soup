# Mushroom Soup - Godot

## 1. Descripción

** Pendiente **

---

## 2. Requisitos Previos
- Godot Engine versión 4.4.1
- Lenguaje de programación: GDScript
- Editor recomendado: Godot Script Editor
- Git instalado para control de versiones
- GitHub Desktop para mejor control

---

## 3. Instalación / Clonación del Proyecto
Para clonar el repositorio, ejecuta:  

- git clone "link SSH obtenido del repositorio"

---

## 4. Estructura del Proyecto

- scenes/ — Contiene todas las escenas del juego (.tscn y .scn).

- scripts/ — Scripts en GDScript que controlan la lógica del juego.

- assets/ — Recursos del juego como imágenes de personajes, sonidos, fuentes, etc.

- audio/ — Pistas de audio utilizadas por las escenas.

- images/ — Imágenes para fondos o elementos visuales del juego.

- .import/ — Archivos generados automáticamente para importación (IGNORADO EN GIT).

- .export/ — Archivos generados para exportación (IGNORADO EN GIT).

- .godot/ — Configuraciones locales de Godot (IGNORADO EN GIT).

---

## 5. Flujo de Trabajo con Git
- Para trabajar en nuevas fucnionalidades o correcciones, crear una rama aparte
    - git checkout -b feature/nombre-funcionalidad

- Realizar commits frecuentes y con mensajes claros y descriptivos:
    - Estructura:
        - tipo: descripción breve y clara

    - ### Tipos recomendados

        - **feat:** Para nuevas funcionalidades o características.  
        Ejemplo: `feat: agregar menú principal`  

        - **fix:** Para corregir errores o bugs.  
        Ejemplo: `fix: corregir colisión del jugador`  

        - **docs:** Para cambios en documentación o comentarios.  
        Ejemplo: `docs: actualizar README con instrucciones`  

        - **style:** Cambios de formato, estilo o espacios (sin modificar lógica).  
        Ejemplo: `style: corregir indentación en scripts`  

        - **refactor:** Cambios en el código que no afectan la funcionalidad.  
        Ejemplo: `refactor: optimizar script de movimiento`  

        - **test:** Agregar o modificar pruebas.  
        Ejemplo: `test: agregar test para sistema de puntuación`  

        - **chore:** Tareas de mantenimiento o configuración que no afectan código.  
        Ejemplo: `chore: actualizar versión de Godot`  

