# Salvando la Historia («Ecos del Tiempo»)

Juego 2D cenital educativo sobre la historia de México, en pixel art estilo «16 bits», para PC y Android. El estudiante viaja en el tiempo y usa objetos de la época para que los personajes históricos cumplan su destino.

| | |
|---|---|
| **Motor** | Godot **4.7** (probado con 4.7.2; todo el equipo usa la misma versión) |
| **Lenguaje** | GDScript, tipado estático |
| **Renderer** | Mobile |
| **Plataformas** | PC (Windows y Linux) y Android |
| **Proyecto** | la carpeta `videojuego-historico/` (ahí está `project.godot`) |
| **Escena principal** | `res://escenas/interfaz/menus/menu_principal.tscn` |

## Reglas del equipo

Antes de tocar nada, leer:

- [`docs/reglas_de_desarrollo.md`](docs/reglas_de_desarrollo.md) — reglas completas (arte, código, pruebas, Git).
- [`AGENTS.md`](AGENTS.md) — resumen para la IA que programe en el repo.
- [`docs/renombrado.md`](docs/renombrado.md) — dónde quedó cada archivo y clase después del renombrado de diciembre de 2026.
- [`docs/fuentes_historicas.md`](docs/fuentes_historicas.md) — fuentes de cada dato histórico del juego.

## Cómo abrirlo

1. Instalar Godot 4.7 (desde [godotengine.org](https://godotengine.org/download) o el Flatpak `org.godotengine.Godot`).
2. En el administrador de proyectos: **Importar** → elegir `videojuego-historico/project.godot`.
3. F5 corre el juego; F6 corre la escena abierta.

Desde la terminal, con el Flatpak:

```bash
flatpak run org.godotengine.Godot --path videojuego-historico
```

## Nivel 2: Nacozari (persecución a caballo)

El Nivel 2 se puede iniciar desde la ficha **«Nacozari de 1907»** del mapa general. También se puede ejecutar directamente abriendo `res://escenas/niveles/nivel_02_nacozari/nivel_02_nacozari_n2.tscn` en Godot. La mecánica y los controles están descritos en [`docs/nivel_02_nacozari.md`](docs/nivel_02_nacozari.md).

Controles: A/D o flechas para galopar, Espacio para saltar las cajas y E para avivar el fogón (la presión baja sola; si llega a cero, el fuego alcanza la dinamita). En pantalla táctil: joystick, **Salta** y **Palear**.

## Cómo correr las pruebas

Son escenas en `pruebas/` que se ejecutan sin ventana (`--headless`):

```bash
flatpak run org.godotengine.Godot --headless --path videojuego-historico \
	res://pruebas/prueba_nivel1_rutas.tscn
```

Hay pruebas de maletín, diálogos, menús, controles táctiles, fases, Nivel 1 y Nivel 4 (rutas y accesibilidad). La lista y la regla de qué debe traer un nivel nuevo están en la sección 6 de las reglas.

## Estructura

```
videojuego-historico/
├── globales/      autoloads (GameManager, DialogueManager, Inventory…)
├── escenas/       niveles, mapa general, personajes, objetos e interfaz
├── codigo/        scripts que no viven junto a una escena
├── datos/         recursos .tres: diálogos, objetos, animaciones, estilo
├── arte/          PNG por tipo y su fuente .pxo de Pixelorama
├── sonido/        efectos y música
├── pruebas/       prueba_*.tscn
└── herramientas/  scripts para construir nivel y revisar contenido
```

La tabla completa, con qué va en cada carpeta, está en [`AGENTS.md`](AGENTS.md).

## Ramas

- `main`: lo que se entrega; siempre jugable.
- `desarollo`: integración. Las ramas cortas salen de aquí.
