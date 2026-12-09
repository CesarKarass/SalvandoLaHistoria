# Plan Maestro de Diseño e Implementación de Niveles — «Salvando la Historia»

Videojuego educativo 2D cenital (pixel art estilo «16 bits») sobre la historia de México, para estudiantes de secundaria (12 a 15 años).
Motor: Godot 4.7 + GDScript con tipado estático. Plataformas: PC y Android.
Versión 1 — 3 de diciembre de 2026. Basado en el prompt del equipo («Lead Game Designer y Arquitecto Técnico Senior en Godot 4») y en el estado real del proyecto en la rama `desarollo` (`b206ca6`).

> **Cómo leer este plan**
> - El prompt pedía algunas cosas que chocan con las reglas que el equipo ya fusionó (`docs/reglas_de_desarrollo.md` y `AGENTS.md`). En esos casos **mandan las reglas del equipo**, y aquí se explica la equivalencia. Escala: tiles de 16 px, personajes de unos 40 px en lienzo de 64×64 y cámara con zoom 2. Rutas en español. Datos en recursos `.tres`, no JSON.
> - Todo lo marcado **(existe)** ya está en el repositorio. Lo marcado **(a crear)** es trabajo pendiente.
> - Cada dato histórico tiene su fuente en la sección 2 y en `docs/fuentes_historicas.md`. Lo que es leyenda o anomalía a propósito se dice explícitamente.
> - El **Nivel 2 (Nacozari, Sonora, 1907)** lo desarrolla otro integrante (primera versión en `9ffe4bf`, `docs/nivel_02_nacozari.md`): aquí sólo va su contrato con el resto del juego.

## Índice
0. [Estado del trabajo (leer primero)](#0-estado-del-trabajo-leer-primero)
1. [Ficha pedagógica y narrativa](#1-ficha-pedagógica-y-narrativa)
2. [Investigación histórica comparada (niveles 1, 2 y 3)](#2-investigación-histórica-comparada-niveles-1-2-y-3)
3. [Atlas de localizaciones y mapas únicos](#3-atlas-de-localizaciones-y-mapas-únicos)
4. [Catálogo de assets gratuitos para placeholders](#4-catálogo-de-assets-gratuitos-para-placeholders)
5. [Matriz de herramientas persistentes: respaldo y unicidad](#5-matriz-de-herramientas-persistentes-respaldo-y-unicidad)
6. [Diseño detallado de niveles (1, 2, 3 y 5)](#6-diseño-detallado-de-niveles-1-2-3-y-5)
7. [Arquitectura técnica en Godot 4](#7-arquitectura-técnica-en-godot-4)
- [Anexo A. Equivalencias entre el prompt y las reglas del equipo](#anexo-a-equivalencias-entre-el-prompt-y-las-reglas-del-equipo)
- [Anexo B. Orden de trabajo sugerido](#anexo-b-orden-de-trabajo-sugerido)

---

## 0. Estado del trabajo (leer primero)

> **Reordenamiento del recorrido (8-dic-2026):** el juego se juega ahora
> **N1 Plaza de Dolores → N2 Nacozari (la locomotora en llamas) → N3 Congreso
> de 1857 → N4 Alhóndiga de Granaditas → N5 Convergencia**. La cadena vive en
> `codigo/mapa/desbloqueos.gd`; las carpetas y los `nivel_id`
> (`nivel_02_nacozari`, `nivel_03_congreso_1857`, …) conservan su numeración
> histórica para no romper escenas, pruebas ni guardados.

> **Para cualquier agente (Claude, DSH, Codex…):** lee `AGENTS.md` y esta sección, y continúa con el **siguiente paso**. Al terminar un paso, actualiza esta sección en el mismo PR: márcalo como hecho, anota su PR y lo que quedó pendiente, y deja escrito cuál es el siguiente.

Última actualización: 9-dic-2026 (Nivel 4 rediseñado como persecución a caballo; pruebas en verde y pendiente de commit). Antes: 5-dic-2026 (guion aplicado a los niveles 2 y 3) y 4-dic-2026 (PR #9 y #10 fusionados).

| Paso (Anexo B) | Estado | Rama / PR |
|---|---|---|
| Plan maestro (este documento) | Hecho | `docs/plan-maestro-niveles`, PR #6 |
| 1. Base común | Hecho | `feature/base-comun-y-mapas`, PR #7 |
| 2. Nivel 1 rediseñado | Hecho, con pendientes (abajo) | `feature/nivel1-villa`, PR #8 |
| 3. Mapa general de México | Hecho | `feature/mapa-general-mexico`, PR #9 |
| 4a. Nivel 3 (Congreso de 1857) | Hecho | `feature/mapa-general-mexico`, PR #9 |
| 4b. Nivel 4 (Alhóndiga) | Hecho | `feature/mapa-general-mexico`, PR #9 |
| 5. Nivel 2 (conectar) | Hecho con el paso 3 (ficha en el mapa + desbloqueo por `is_pipila_saved`) | `feature/mapa-general-mexico`, PR #9 |
| 6. Nivel 5 y créditos | Hecho | `feature/nivel5-creditos`, PR #10 |
| **Cierre y pulido** | **En curso** (ver 0.3.4 y 0.3.5) | `fix/partida-nueva-y-salida-nivel1` |

**Cadena de PR:** #6 → #7 → #8 (fusionados el 3-dic) → #9 → #10 (fusionados el 4-dic). Las ramas nuevas salen de `desarollo`.

### 0.1 Lo que ya existe (reutilizar, no rehacer)

- **Paso 1:**
  - **Maletín y guardado:** `Item.es_unica` / `persistente`; `GameManager.collected_unique_tools`, `guardar()` / `cargar()` (`user://partida.save`; autoguardado al ganar).
  - **Escenas y componentes:** `SpawnHerramientaUnica`, `MesaFabricacion` + `RecetaFabricacion`, `ZonaAnomalia` + `IntrusoTemporal` (con `acompanantes`).
- **Paso 2:**
  - **Misiones y debates:** `Mision` + `NPCMision` (encargo, recordatorio, entrega y recompensa), `DebateHistorico` + `RondaDebate` + `DebateEnCurso` (rondas, retroceso en ronda clave, reinicio tras 2 fallos).
  - **Diálogos:** `DialogueManager.choice_selected`.
  - **Datos:** en `datos/{misiones,debates,intrusos}/`. El Nivel 1 (`Event1`) es el ejemplo de cómo se conectan.
- **Mapas de los niveles 2, 3 y 5:** los genera `herramientas/construir_mapas_niveles.gd` (con `constructor_mapas_base.gd`). Cada escena trae `PuntosClave` con los lugares del diseño (sección 6) y un script de nivel mínimo (`EventBase` con su bandera de victoria).
- **Mapa general (paso 3):** pergamino de México de 960×544 (`arte/mapa/mapa_mexico.png`, generado por `herramientas/construir_mapa_mexico.gd`), `FichaLugar`, `Desbloqueos` y fichas en `datos/mapa/fichas/`. El recuadro del Bajío es `escenas/mapa_general/mapa_bajio.tscn` (N1 y N3). Las entradas provisionales `EntradaNivel2/3/5` se eliminaron con la plaza vieja.

### 0.2 Pendientes del paso 2 (se pueden hacer en cualquier paso)

- **Sprites de Villa, Allende, Aldama y el opositor: hechos (9-dic).** `herramientas/generar_personajes_nivel1.py` los genera en `arte/personajes/nivel1/` a partir de los NPC (paleta + accesorios: sombrero de ala ancha y cananas en Villa, vivos rojos en Allende, verde en Aldama, banda roja en el opositor). La escena del Nivel 1 ya los usa.
- **Iconos del maletín:** el gallo y el recado ya tienen icono en `arte/generado/iconos/` (pendiente tachado; el plan estaba desactualizado).
- **Opcional:** la parroquia del mapa tiene una torre; la real tiene dos.

### 0.3 Paso 3 hecho: mapa general de México

Lo que quedó (en `feature/mapa-general-mexico`, PR #9):
- **Mapa caminable:** `escenas/mapa_general/mapa_general.tscn` con `mapa_mexico.gd` (`MapaMexico extends LevelBase`), fondo `arte/mapa/mapa_mexico.png` (960×544) y el jugador caminando por el pergamino; la cámara se limita a mano a 0..960 × 0..544.
- **Recuadro del Bajío:** `escenas/mapa_general/mapa_bajio.tscn` (misma clase, `es_inset = true`) con Dolores, Guanajuato y CDMX a ×4, y un `Volver` que regresa al mapa grande en `AparicionDesdeBajio`.
- **Ficha del lugar:** `FichaLugar` (`codigo/interfaz/mapa/ficha_lugar.gd` + `escenas/interfaz/mapa/ficha_lugar.tscn`) con lugar, fecha, ilustración, contexto y botón «Viajar»; si el destino está cerrado, explica qué falta.
- **Desbloqueos:** `codigo/mapa/desbloqueos.gd` aplica la cadena `is_hidalgo_saved` → N2, `is_juarez_constitution_done` → N3, `is_pipila_saved` → N4, `is_nacozari_saved` → N5.
- **Datos:** seis `FichaMapa` en `datos/mapa/fichas/` (N1..N5 y el Bajío); `MarcadorNivel` dibuja el sello (abierto/cerrado) y su etiqueta.
- **Pruebas:** `pruebas/prueba_mapa_desbloqueos.gd` (cadena de banderas, escenas y spawns reales) y `pruebas/prueba_mapa_accesible.gd` (cámara, sellos, ficha que abre y bloquea, spawns y regreso del Bajío); `prueba_arte` y `prueba_nivel2_nacozari_accesible` actualizadas.
- **Desvíos respecto a §3.3:** el mapa se juega con **zoom 2** (regla del equipo) en vez de zoom 1, así que la vista es desplazable y no se ve México entero de una vez; el arte es un PNG generado (más simple que un tilemap) y las «postales» de cada ficha son siluetas provisorias del mismo generador. Pendiente de arte real si el equipo lo pide.

### 0.3.1 Paso 4a hecho: Nivel 3 (Congreso de 1857)

- **Contenido en runtime:** `escenas/niveles/nivel_03_congreso_1857/nivel_03_congreso_1857.gd` construye el nivel sobre los `PuntosClave` del mapa generado (no se edita la escena a mano).
- **Ruta 1 (barricada):** cuatro bloques cierran el paso central; se retiran con `martillo` o `palanca` (`codigo/niveles/barricada_nivel2.gd`). Si no hay herramienta, la mesa del carpintero (`MesaFabricacion` + `datos/recetas/martillo.tres`) arma el martillo con `cabeza_de_hierro` + `mango_de_madera`. Al caer los cuatro, Gómez Farías llega a la mesa.
- **Ruta 2 (documentos y debate):** 8 documentos en el mapa (5 de la Constitución, 3 anacrónicos) se clasifican en dos columnas (`codigo/niveles/columna_documentos.gd`); el que va mal no se consume. Con los 8 bien clasificados se abre el debate de 3 rondas con el oidor (`DebateEnCurso`: retroceso en la ronda clave y reinicio tras 2 fallos).
- **Recursos generados:** `herramientas/generar_contenido_nivel2.gd` crea `datos/objetos/nivel2/doc_*.tres`, `datos/dialogos/nivel2/*.tres` y `datos/debates/nivel2_oidor.tres` (reproducible).
- **Cierre:** hablar con Gómez Farías cuando hay ruta abierta dispara la jura → `win()` → bandera `is_juarez_constitution_done` → regreso al mapa en `AparicionDesdeNivel2`.
- **Pruebas:** `pruebas/prueba_nivel3_congreso_rutas.gd` (estructura, barricada con y sin herramienta, clasificación correcta/incorrecta, cierre y bandera) y `pruebas/prueba_nivel3_congreso_accesible.gd` (contenido dentro del mapa y fuera de muros).
- **Pendiente de probar a mano:** el debate usa la caja de diálogo real, que no corre en headless; la prueba lo simula con `simular_debate_ganado()`. Conviene jugarlo una vez en el teléfono.


### 0.3.2 Paso 4b hecho: Nivel 4 (Alhóndiga de Granaditas)

- **Contenido en runtime:** `escenas/niveles/nivel_04_alhondiga_granaditas/nivel_04_alhondiga_granaditas.gd` (`NivelAlhondiga1810 extends EventBase`) arma el nivel sobre los `PuntosClave` del mapa generado. Usa el temporizador del evento (`time_limit = 240`), que sólo se detiene al ganar.
- **Materiales:** `losa_piedra` (cantera con `palanca`; si no hay, el barretero la entrega), `brea` (tienda) y `tea` que se vuelve `tea_encendida` al usarla en el fogón (hay que seleccionarla en el maletín). Generados por `herramientas/generar_contenido_nivel3.gd` en `datos/objetos/nivel3/` y `datos/dialogos/nivel3/`.
- **Escolta:** `codigo/niveles/pipila_escolta.gd` recorre una `Curve2D` con `hp = 100`; `codigo/niveles/zona_fuego.gd` le hace daño periódico si no está cubierta. La trinchera (con `pala`) cubre la zona oeste y la `cubeta_agua` frena al `saboteador` (`codigo/niveles/saboteador.gd`) y cubre la este.
- **Cierre:** al llegar a la puerta, `win()` deja `is_pipila_saved` y regresa en `AparicionDesdeNivel3`.
- **Derrotas:** darle un objeto incorrecto (`cubeta_agua`, `pala` o `palanca`), dejar que el Pípila caiga o agotar el tiempo; el HUD explica el motivo y a los 3 s vuelve al mapa.
- **Pruebas:** `pruebas/prueba_nivel4_alhondiga_rutas.gd` (cantera, respaldo del barretero, fogón, entrega incompleta, trinchera, derrotas y victoria con bandera) y `pruebas/prueba_nivel4_alhondiga_accesible.gd` (contenido dentro del mapa, fuera de muros, ruta y cámara).
- **Pendientes de arte/ajuste:** el saboteador es un bloque con aviso «Frenar» (sin animación), no camina por un `Path2D`; probar a mano la escolta en el teléfono (el daño de las zonas en 20 s de juego real) y decidir si el Pípila debe esperar o caminar más lento.

### 0.3.2.1 Revisión de textos (4-dic, PR #9)

- Se corrigieron textos sin fuente o equivocados: el preámbulo de 1857, la cita de Juárez (de sus *Apuntes*, escrita después), el artículo 7.º, la Alhóndiga como «fortín», la losa «para el pecho» y una opinión de Allende inventada. Las fuentes están en `docs/fuentes_historicas.md`.
- **Regla para lo que sigue:** toda cita entre comillas «…» de un personaje real o de un documento debe ser textual y tener fuente; si no, se cuenta sin comillas.
- Los documentos anacrónicos del Nivel 3 (cédula de 1760, título de nobleza, sello real) son textos inventados del intruso, a propósito: el juego los presenta como «fuera de época».

### 0.3.3 Paso 6 hecho: Nivel 5 (Convergencia) y créditos

En `feature/nivel5-creditos` (PR #10; sale de `feature/mapa-general-mexico`, PR #9).

- **Contenido en runtime:** `escenas/niveles/nivel_05_convergencia/nivel_05_convergencia.gd` (`NivelConvergencia extends EventBase`) arma el nivel en `CapaObjetos/ContenidoConvergencia` sobre los `PuntosClave` del mapa generado. Sin temporizador: el reloj es la salud de la plaza.
- **Supervivencia:** cada 9 s aparece un fuego (`codigo/niveles/convergencia/fuego_convergencia.gd`) en uno de 5 focos de un cuadrante.
  - El fuego daña primero la barricada de su cuadrante (`barricada_convergencia.gd`, empieza en 30 %) y luego la plaza (100).
  - A los 12 s se propaga.
  - La **cubeta** lo apaga y gasta 1 de 3 cargas; la **fuente** la vuelve a llenar.
  - La **pala** lo contiene: ya no se propaga y hace la mitad de daño.
  - El **martillo** repara la barricada (+50).
  - La simulación se detiene mientras hay un diálogo abierto.
- **Estación de respaldo** (`estacion_respaldo.gd`): presta, una por vez, la cubeta, el martillo o la pala que falte; nunca duplica.
- **Aliados** (`aliado.gd`): sólo los salvados, cada uno con la bonificación de la tabla 6.5.
  - **Hidalgo:** el fuego se propaga 25 % más lento en Dolores.
  - **Juárez:** +10 a todas las barricadas cada 15 s.
  - **Jesús García:** +2 s entre fuegos.
  - **Pípila:** el primer fuego no hace daño. **Desvío:** la tabla decía «no daña al Viajero», pero el Viajero no tiene salud; el escudo protege a la plaza.
- **Reliquias:** son tres repasos de 4 rondas con `DebateHistorico` / `DebateEnCurso` (ronda clave con retroceso y reinicio tras 2 fallos): ordenar 1810-1811, artículos de 1857 y devolver anomalías a su época. Datos en `datos/debates/nivel5_reliquia_*.tres` y objetos en `datos/objetos/nivel5/`.
- **Cierre:** con las 3 reliquias, la fuente-portal cierra el aura, apaga los fuegos y lanza el gran cierre. Pone `juego_terminado` y lleva a la **pantalla de créditos**.
- **Derrota:** si la plaza llega a 0, sale un diálogo de repaso y a los 4 s se reintenta el nivel. Las reliquias del maletín se conservan.
- **Créditos:** `escenas/interfaz/menus/creditos.tscn` (`PantallaCreditos`): texto que sube solo y botón «Volver al menú». El texto está en `datos/interfaz/creditos.tres` (`DatosCreditos`).
- **Recursos generados:** `herramientas/generar_contenido_nivel5.gd` crea diálogos, reliquias, debates y créditos (no editar los `.tres` a mano).
- **Objetivos por código:** `ObjetivoMundo.preparar()` (`codigo/niveles/convergencia/objetivo_mundo.gd`) arma cualquier `InteractTarget` creado por código y lo pone en la capa 3. Sin eso el jugador no lo detecta (error que tuvieron los niveles 2 y 3; corregido en el PR #9).
- **Pruebas:**
  - `prueba_nivel5_rutas`: fuegos, herramientas, reliquias con la caja de diálogo real, derrota, reintento y victoria.
  - `prueba_nivel5_aliados`: cada bandera, su bonificación.
  - `prueba_nivel5_respaldo`: unicidad de la estación.
  - `prueba_nivel5_accesible`: todo, incluidos los 20 focos, se alcanza a pie y está en la capa 3.
  - `prueba_creditos`: cada pack de `docs/creditos_assets.md` aparece en pantalla.

### 0.3.4 En curso: cierre y pulido (el plan maestro ya está completo)

**Hecho (4-dic):**
- **Mapa** (PR #10): la ficha del lugar va en una CanvasLayer (antes no se veía y el juego parecía trabado); apariciones fuera del mar y de los sellos; el jugador no camina sobre el mar (`datos/mapa/contorno_tierra.tres`, de `herramientas/generar_costas_mapa.gd`).
- **Partida nueva:** `GameManager.nueva_partida()` borra el guardado anterior y `continuar_partida()` sigue la partida en memoria (`partida_en_curso`); antes «Continuar» podía revivir una partida vieja.
- **Nivel 1:** salida al mapa general al final del camino del este (`construir_nivel1.gd` → `_salida_al_mapa()`).
- **Arte provisional dibujado** (rama `feature/arte-provisional-generado`): `herramientas/generar_arte_provisional.gd` crea en `arte/generado/` 10 personajes (recoloreados de los NPC del Nivel 1, con accesorios), 17 objetos (fuegos, barricadas, cantera, fogón, trinchera, reliquias, portal, fuente, estación, mesa, cajas de documentos) y 17 iconos del maletín (documentos, materiales del N3, reliquias, gallo y recado). `ArteGenerado` los carga; si falta un PNG, vuelve al cuadro de color. Se corre, se importa y se corre otra vez (la segunda vuelta pone los iconos en los `.tres`). Hidalgo reutiliza `arte/personajes/npc/hidalgo.png`.
- **Prueba de todo el juego:** `pruebas/prueba_recorrido_juego.gd` (viajes, capa 3, muros, alcance a pie, salidas, apariciones en tierra y fuera de sellos). Correrla después de cambiar cualquier mapa.

**Falta:**
- **Probar a mano en el teléfono:** el equilibrio del Nivel 5 (intervalos, daño, cargas), el debate del Nivel 3 y la escolta del Nivel 4.
- **Nacozari (9-dic):** sonido propio al palear (`fuego_encender`) y galope en bucle mientras el jinete se mueve; la caldera se marca en rojo a partir de 88 y por encima de ahí palear no sube la presión (aviso en el objetivo). Falta variar el decorado del camino.
- **Créditos:**
  - Poner los **nombres reales del equipo** (hoy salen los usuarios de GitHub) en `herramientas/generar_contenido_nivel5.gd` y volver a correrlo.
  - Un botón «Créditos» en el menú principal necesita el arte de botón de su responsable: no se tocó.
- **Arte definitivo:** el arte de `arte/generado/` es provisional (sin animación de caminar; los fuegos no parpadean). Si el equipo dibuja el suyo, basta con poner el PNG con el mismo nombre. También faltan los pendientes del paso 2 (0.2).
- **Opcional:** mensaje del mapa general cuando `juego_terminado` ya está puesto.

### 0.3.5 Guion del juego aplicado a los niveles (5-dic)

Fuente única de «lo que pasa y qué dice cada personaje»: **`docs/guion_del_juego.md`**. Revisión completa guion ↔ código de los cinco niveles:

- **Niveles 4 y 5:** ya coincidían literalmente con el guion; no se tocó nada.
- **Nivel 1:** textos, rutas y banderas alineados. Quedan 3 líneas cuyo `speaker` difiere de la cabecera de su sección (el guion nombra al personaje que *dispara* el diálogo, no el de cada línea): «Dicen que la campana llamó…» (guion: Hidalgo / juego: Sacristán), «Viajero: pregunta en el pueblo…» (Villa / Hidalgo) y «Mi general, esta plaza no es nuestra…» (Villa / Opositor revolucionario). **Decisión del equipo (5-dic): no cambiarlos**: el hablante por línea del juego es el correcto (la tercera es del opositor, que le habla «al general»).
- **Nivel 3 (Congreso):**
  - El oidor **presenta en la primera charla** (`oidor_intro`) antes de `oidor_sin_documentos`: antes el primer contacto sólo enseñaba «ordenen los documentos».
  - Conectados los dos diálogos que el guion marcaba como pendientes: `gomez_listo` al caer los cuatro bloques de la barricada y `objeto_incorrecto` al intentar quitar un bloque sin martillo ni palanca.
- **Nivel 4 (Alhóndiga, crítico):**
  - `_on_pipila()` existía pero **no estaba conectado a nada**: el nivel no se podía ganar jugando. Ahora el Pípila es interactuable (`PipilaEscolta.interact()` + señal `hablado`, capa 3 y aviso «Hablar»), lo que además lo cubre `_interactuables_fuera_de_capa`.
  - Primera charla → `pipila_intro`; sin los tres materiales → `pipila_sin_materiales`; con ellos → `pipila_listo` y el Pípila sube la cuesta.
  - Las tres derrotas cuentan ya con su narración antes del mensaje del HUD y del regreso a los 3 s: `derrota_agua`, `derrota_losa` y `derrota_tiempo` (los dos últimos estaban generados y sin usar).
  - La victoria espera a que el narrador cierre (`victoria`) antes de cambiar de escena; antes el diálogo se cerraba solo con la transición.
- **Pruebas:** las 34 de `pruebas/` en verde, sin errores ni advertencias. Comprobación nueva en `prueba_nivel4_alhondiga_accesible`: el Pípila empieza **fuera de un muro** (si no, el jugador no llega a hablarle y el nivel sigue sin poderse ganar); su posición es `PuntosClave/LugarPipila`, que `prueba_niveles_nuevos_accesibles` ya alcanza a pie. `gdlint` limpio en los archivos tocados; `gdformat` no se aplica a los existentes (regla de 0.4).
- **Sin datos históricos nuevos:** los textos conectados ya estaban escritos y revisados, así que `docs/fuentes_historicas.md` no cambia.
- **Siguiente paso:** sigue el de 0.3.4 — probar a mano en el teléfono el debate del Nivel 2, la escolta del Nivel 3 y el equilibrio del Nivel 5.

### 0.4 Notas prácticas (aprendidas en los pasos 1 y 2)

- **Pruebas:** antes del PR, toda la suite de `pruebas/` en verde, sin errores ni advertencias. La copia anidada `videojuego-historico/SalvandoLaHistoria/` que subió `9ffe4bf` ya se eliminó (`41314ba`), así que no debe quedar ninguna advertencia.
- **gdtoolkit:**
  - Instalar con `pip install "gdtoolkit==4.*"`.
  - La base de `desarollo` **no** pasa `gdformat` (la mayoría de los archivos se reformatearían): formatear **sólo los archivos nuevos**.
  - En los existentes, corregir los avisos de `gdlint` sin reformatear el archivo entero, para no crear conflictos.
  - `gdlint` no detecta identificadores sin declarar; correr también `godot --headless --path . --check-only -s res://<archivo>.gd`.
- **Fin de línea:**
  - El repo usa LF (`.gitattributes`), pero la copia local en Windows puede traer `.gd` con CRLF.
  - Los reemplazos de texto que buscan `"\n"` fallan **en silencio**: quitar los `\r` antes, y usar reemplazos que avisen si no encuentran el texto.
- **Escenas generadas:**
  - Los mapas de los niveles 2, 3 y 5 y el suelo, las construcciones y los edificios de época del Nivel 1 salen de los scripts de `herramientas/`. Se cambia el script y se vuelve a correr; no se edita la escena a mano.
  - Volver a correrlos cambia los `unique_id` (es normal).
  - Arte de los edificios del Nivel 1: `herramientas/generar_edificios_nivel1.gd`.
- **Datos históricos:** todo dato nuevo va con su fuente en `docs/fuentes_historicas.md`. Si las fuentes no coinciden (por ejemplo, la hora de llegada de Aldama), el juego no lo afirma.

---

## 1. Ficha pedagógica y narrativa

### 1.1 Premisa
El tejido del tiempo se fracturó. Un estudiante actual, «el Viajero», cae en momentos clave de la historia de México donde **la historia está mezclada**:
- Hay personajes de otras épocas que no deberían estar ahí (*intrusos temporales*).
- Hay objetos anacrónicos.

El Viajero debe:
1. **Detectar** quién y qué está fuera de lugar, por su ropa, lo que dice y lo que trae.
2. **Resolver** el enredo con exploración, diálogos y su **maletín** de 8×6 celdas, que lo acompaña toda la campaña.
3. **Cerrar la grieta**: el intruso regresa intacto a su época y el héroe local cumple lo que de verdad hizo.

Cada héroe que cumple su destino llega como **aliado** al Nivel 5, la Convergencia Temporal.

### 1.2 Aprendizajes por nivel
Pensados para Historia de 2.º y 3.º de secundaria.

| Nivel | Hecho real | Aprendizaje clave | Habilidad que practica | La anomalía también enseña… |
|---|---|---|---|---|
| 1. Dolores, 1810 | Inicio del movimiento insurgente (Grito de Dolores) | Por qué se adelantó el levantamiento (se descubrió la conspiración de Querétaro) y quiénes participaron (Hidalgo, Allende, Aldama, Josefa Ortiz) | Ubicar un hecho en el tiempo y el espacio; distinguir fuente de leyenda | Pancho Villa es de la Revolución (nace en 1878): dos movimientos armados distintos, separados por 100 años |
| 2. CDMX, 1857 | Jura de la Constitución de 1857 | Qué son los «derechos del hombre» (arts. 1 a 29); república federal; Reforma contra privilegios y fueros; reacción conservadora | Comparar documentos: ley republicana frente a cédula virreinal | El virreinato ya había terminado en 1821: un oidor del siglo XVIII no tiene autoridad en 1857 |
| 3. Guanajuato, 1810 | Toma de la Alhóndiga de Granaditas | Primera gran victoria insurgente y su lado oscuro (violencia y saqueo); el papel de los mineros | Reconocer qué es tradición (el Pípila) y qué está documentado | Un saboteador con equipo de otra guerra: la tecnología cambia con el tiempo |
| 4. Nacozari, 1907 | *(módulo externo)* | *(lo define su autor)* | — | — |
| 5. Convergencia | Repaso integrador | Línea de tiempo: Independencia → Reforma → Porfiriato → Revolución | Ordenar hechos y relacionar personajes con su época | Los héroes ayudan desde su propia época |

### 1.3 Reglas narrativas de las anomalías
Aplican en todos los niveles.
1. **Choque histórico visible.** El intruso se reconoce por su ropa (sombrero y cananas de la Revolución, peluca y toga virreinal…), su forma de hablar y su utilería anacrónica. Su globo de diálogo lleva un tono distinto, marcado con el componente `ZonaAnomalia` (sección 7).
2. **Estabilización y retorno.** Al resolver el conflicto:
   - Se dispara el efecto de cierre de grieta: aura y destello.
   - El intruso desaparece «hacia su siglo», con un texto como «Pancho Villa regresa a 1910».
   - El héroe local ejecuta el hecho real.
3. **Consecuencia en el Nivel 5.** Cada bandera `is_*_saved` habilita a su héroe como aliado con una bonificación pasiva.
4. **Nada de enseñar errores.** Las anomalías se presentan *como anomalías* dentro del juego y quedan registradas en `docs/fuentes_historicas.md` («Anomalías a propósito»).

---

## 2. Investigación histórica comparada (niveles 1, 2 y 3)

Fuentes consultadas el 3-dic-2026 (las URL están al final de cada nivel). Los datos en debate se marcan con ⚠️.

### 2.1 Nivel 1 — El Grito de Dolores (16 de septiembre de 1810)

**Lo que pasó de verdad**
- **Cuándo:** madrugada del domingo 16 de septiembre de 1810, día de la fiesta de la Virgen de los Dolores.
  - ⚠️ La hora varía según la fuente (de las 2:30 a las 8:00). En el juego se dice «la madrugada del 16», sin hora.
- **Dónde:** Pueblo de Dolores, intendencia de Guanajuato (hoy Dolores Hidalgo, Guanajuato). Atrio de la Parroquia de Nuestra Señora de los Dolores, frente a la plaza principal. Cerca está la Casa del Curato, donde vivía Hidalgo desde 1803 (hoy Museo Casa de Hidalgo, INAH).
- **Quiénes:**
  - Miguel Hidalgo y Costilla, cura de Dolores.
  - Ignacio Allende y Juan Aldama, capitanes de milicias de San Miguel el Grande.
  - Mariano Abasolo.
  - En Querétaro, el corregidor Miguel Domínguez y Josefa Ortiz de Domínguez.
- **Del otro lado:** las autoridades virreinales (virrey Francisco Javier Venegas; en Querétaro, el alcalde Juan Ochoa y el comandante García Rebolledo) y los españoles peninsulares de Dolores.
- **Paso a paso:**
  1. **9 y 10 de septiembre:** denuncian la conspiración de Querétaro.
  2. **13 de septiembre:** cateo y detención de los hermanos González, a quienes les encuentran armas.
  3. **14 y 15 de septiembre:** Josefa Ortiz, encerrada, logra avisar (⚠️ el «taconazo» y el mensajero exacto son tradición). Aldama sale a Dolores.
  4. **Noche del 15 al 16:** Hidalgo, Allende y Aldama deciden adelantar el levantamiento, que estaba planeado para octubre.
  5. **Madrugada del 16:** liberan unos 80 presos, arrestan a los españoles del pueblo y se llama a la gente (⚠️ que se tocó la campana es tradición sin documento). Hidalgo arenga en el atrio contra el «mal gobierno».
- **Las palabras:** ⚠️ no hay texto exacto. Versiones de la época:
  - Juan Aldama, 1811: «¡Viva América!, ¡viva la religión y muera el mal gobierno!»
  - Obispo Abad y Queipo, 1810: «¡Viva nuestra madre santísima de Guadalupe!, ¡viva Fernando VII y muera el mal gobierno!»
  - «¡Viva México!» es un añadido posterior.
- **Arquitectura para el mapa:**
  - Parroquia barroca churrigueresca: fachada terminada en 1778, dos torres de tres cuerpos, estípites, concha sobre el arco.
  - ⚠️ Cantera rosa, según fuentes turísticas.
  - **Sin reloj** en la fachada: se puso en 1815.
  - Atrio con barda, plaza de tierra, casas de adobe encalado de un piso con techo plano y vigas, la cárcel, talleres de alfarería.
- **Objetos de la época:** campana, faroles de aceite, velas, machetes, hondas, palos y lanzas (casi no había armas de fuego), caballos de los capitanes.
- **No va en Dolores:** el estandarte de la Virgen de Guadalupe se tomó después, en Atotonilco.

**Lo que mete el juego (anomalía)**

| Real | En el juego | Cómo regresa |
|---|---|---|
| Hidalgo convoca al pueblo en el atrio | **Pancho Villa** (Revolución, 1910) y dos opositores con utilería anacrónica (carabinas y cananas de 1910) irrumpen confundidos y retienen a Hidalgo en la plaza | Con cualquiera de las 3 rutas (sección 6.1) se cierra la grieta: «Pancho Villa regresa a 1910» y Hidalgo sube al atrio a convocar al pueblo |

**Datos clave para el jugador**
1. La conspiración de Querétaro fue descubierta y por eso se adelantó el levantamiento.
2. Josefa Ortiz de Domínguez avisó aunque estaba encerrada.
3. Hidalgo liberó presos, arrestó a los españoles del pueblo y convocó en el atrio.
4. No se conocen las palabras exactas, y todavía se vitoreaba a Fernando VII.
5. Se conmemora la noche del 15 por tradición; el hecho fue la madrugada del 16.
6. La campana original está en Palacio Nacional desde 1896; la de Dolores es una réplica.

**Fuentes:**
- INAH, *Dolores Hidalgo*: <https://lugares.inah.gob.mx/en/node/4795>
- SEDENA, «La conspiración de Querétaro (1810)»: <https://www.gob.mx/cms/uploads/attachment/file/834/fasciculo_1.pdf>
- Milenio (cronología del Museo Casa de Allende): <https://www.milenio.com/cultura/paso-a-paso-asi-empezo-la-independencia-de-mexico>
- México Desconocido, la campana: <https://www.mexicodesconocido.com.mx/campana-dolores-independencia-mexico.html>
- México Desconocido, la parroquia: <https://www.mexicodesconocido.com.mx/la-parroquia-de-nuestra-senora-de-los-dolores-guanajuato.html>
- INEHRM, «16 de septiembre de 1810» (ya registrada): <http://www.inehrm.gob.mx/es/inehrm/16_de_septiembre_1810_FC>
- Apoyo: Wikipedia, *Grito de Dolores*.

### 2.2 Nivel 3 — La jura de la Constitución de 1857 (5 de febrero de 1857)

> **Corrección importante al prompt.** El prompt decía que «Benito Juárez jura y promulga la Constitución de 1857». **Es falso:**
> - El 5 de febrero de 1857 la juraron, en el salón de sesiones del Congreso en Palacio Nacional, el **Congreso Constituyente**, presidido por **Valentín Gómez Farías**, y el **presidente sustituto Ignacio Comonfort**, que la expidió.
> - **Juárez era gobernador de Oaxaca.** La aplicó ahí en 1857 y la **defendió como presidente** desde el 19 de enero de 1858, durante la Guerra de Reforma.
>
> **Decisión del equipo (3-dic):** el nivel ocurre en la Ciudad de México, en la jura. Después de resolverlo, el Viajero **lleva la Constitución jurada a Juárez en Oaxaca**, en un cierre corto, y Juárez la aplica. Así Juárez sigue siendo el héroe del nivel y aliado del Nivel 5 sin enseñar un dato falso.

**Lo que pasó de verdad**
- **Cuándo:** 5 de febrero de 1857. Entró en vigor el 16 de septiembre de 1857.
- **Dónde:** el texto dice «Dada en el salón de sesiones del Congreso, en México». Ese salón estaba dentro de Palacio Nacional, en la Ciudad de México. Lo usaron los diputados de 1829 a 1872; se quemó en 1872, se reconstruyó en 1972 y hoy es el Recinto Parlamentario.
- **Quiénes:**
  - Valentín Gómez Farías, presidente del Congreso, de más de 75 años; ⚠️ juró de rodillas, según la tradición.
  - León Guzmán, vicepresidente.
  - Los diputados constituyentes.
  - El presidente sustituto Ignacio Comonfort. El texto abre con «IGNACIO COMONFORT, Presidente sustituto…».
- **Del otro lado:**
  - La jerarquía católica: en marzo de 1857 el arzobispo Lázaro de la Garza declaró que no se podía jurar, y se amenazó con excomulgar.
  - Los conservadores.
  - En diciembre de 1857, Félix Zuloaga proclama el Plan de Tacubaya; Comonfort se adhiere. Empieza la Guerra de Reforma (1858–1860).
- **Contenido clave:**
  - Título I, «De los derechos del hombre» (arts. 1 a 29): libertad de enseñanza, de trabajo, de expresión, de imprenta, de petición y de asociación; abolición de la esclavitud; sin títulos de nobleza ni fueros.
  - República federal, división de poderes y Congreso de una sola cámara.
  - No declaró una religión oficial única.
- **Contexto:** Ley Juárez (23-nov-1855, fueros), Ley Lerdo (1856, desamortización), Ley Iglesias (11-abr-1857).
- **Juárez, fecha por fecha:**
  - En febrero de 1857 es gobernador de Oaxaca; en sus *Apuntes para mis hijos* dice que se apresuró a poner la Constitución en práctica.
  - ⚠️ En noviembre de 1857, ministro de Gobernación (fecha periodística).
  - 1 de diciembre de 1857: presidente de la Suprema Corte.
  - 19 de enero de 1858: asume la presidencia en Guanajuato.
- **Arquitectura para el mapa:**
  - Salón neoclásico en semicírculo, con dosel.
  - Escudo nacional y gorro frigio. Acta de Independencia y Virgen de Guadalupe con los nombres de los héroes en oro.
  - Mesa de la presidencia con la Constitución, Evangelios, un Cristo, dos cirios, plumas y tinteros.
  - Dos tribunas, curules de madera y galerías. En ese tiempo las mujeres no entraban a las sesiones.

**Lo que mete el juego (anomalía)**

| Real | En el juego | Cómo regresa |
|---|---|---|
| El Congreso y Comonfort juran la Constitución | Un **oidor de la Real Audiencia** (siglo XVIII, virreinal), con opositores y **cédulas reales anacrónicas**, bloquea la mesa de la presidencia y exige «obedecer a la Corona» | Con cualquiera de las 2 rutas (sección 6.2) se cierra la grieta: «El oidor regresa a 1760», Gómez Farías y el Congreso juran, y el Viajero lleva la Constitución a Juárez en Oaxaca |

**Datos clave para el jugador**
1. El 5 de febrero de 1857 la juraron el Congreso (Gómez Farías) y el presidente Comonfort.
2. Reconoció los «derechos del hombre», antecedente de los derechos humanos.
3. La Iglesia y los conservadores la rechazaron.
4. El Plan de Tacubaya desconoció la Constitución y desató la Guerra de Reforma.
5. Juárez la defendió como presidente desde 1858 y ganó la guerra (1860–1861).
6. Las Leyes de Reforma separaron a la Iglesia del Estado.

**Fuentes:**
- Texto de la Constitución (Wikisource): <https://es.wikisource.org/wiki/Constituci%C3%B3n_Mexicana_de_1857>
- S. Villegas Revueltas (UNAM), «La Constitución de 1857 y el golpe de Estado de Comonfort»: <https://moderna.historicas.unam.mx/index.php/ehm/article/download/3050/2606/3002>
- Benito Juárez, *Apuntes para mis hijos* (INPI): <https://www.gob.mx/cms/uploads/attachment/file/903885/Libro-Apuntes-para-mis-hijos-Benito-Juarez-espanol-INPI.pdf>
- Infografía SHCP sobre Juárez: <https://www.gob.mx/cms/uploads/attachment/file/605045/Infografi_aBenitoJua_rez.pdf>
- Folleto del Recinto Parlamentario: <https://www.gob.mx/cms/uploads/attachment/file/796670/3_Recinto_Parlamentario_QR__3__compressed.pdf>
- Acta de instalación de la Suprema Corte (1-dic-1857): <https://es.wikisource.org/wiki/Acta_que_refiere_la_instalaci%C3%B3n_de_la_Suprema_Corte_por_el_presidente_don_Benito_Ju%C3%A1rez>
- CNDH, efeméride del 5 de febrero: <https://www.cndh.org.mx/sites/default/files/documentos/2025-01/FRN_FEB_05-1.pdf> (ojo: trae dos errores, ver 2.4)

### 2.3 Nivel 4 — La toma de la Alhóndiga de Granaditas (28 de septiembre de 1810)

**Lo que pasó de verdad**
- **Cuándo:** 28 de septiembre de 1810. El combate empieza hacia las 8 de la mañana.
- **Dónde:** ciudad de Guanajuato, capital de la intendencia.
  - La Alhóndiga era un **granero civil** («palacio del maíz»): se construyó de 1798 a 1809 por iniciativa del intendente Riaño. **No era un fuerte.**
  - Hoy es el Museo Regional de Guanajuato (INAH).
- **Quiénes:**
  - Hidalgo y Allende, con unos 50,000 insurgentes, la mayoría mineros y campesinos mal armados.
  - José Mariano Jiménez, que llevó la intimación de rendición.
  - ⚠️ «El Pípila», Juan José de los Reyes Martínez, barretero.
- **Del otro lado:** el intendente Juan Antonio de Riaño, amigo de Hidalgo, que muere en la puerta; el mayor Diego Berzábal; soldados y españoles peninsulares con sus familias y su plata, atrincherados.
- **Paso a paso:**
  1. Riaño se atrinchera en Granaditas, aunque los cerros dominaban el edificio.
  2. Hidalgo le envía una intimación oficial y una carta personal. Riaño responde: «Mi deber es pelear como soldado».
  3. Ataque desde los cerros y las calles. Riaño muere en la puerta.
  4. Una bandera blanca confusa mientras disparaban desde la azotea.
  5. **Se incendia la puerta**: ⚠️ según la tradición, el Pípila avanzó con una losa en la espalda y una tea con brea u ocote.
  6. Asalto, muerte de Berzábal, **matanza y saqueo** de varios días.
  7. En noviembre, represalias realistas.
  8. De 1811 a 1821 se exhibieron las cabezas de Hidalgo, Allende, Aldama y Jiménez en las esquinas del edificio.
- **⚠️ El Pípila es tradición en debate:**
  - La primera versión publicada se atribuye a Carlos María de Bustamante.
  - Lucas Alamán la niega: dice que Hidalgo estaba lejos y no pudo dar la orden.
  - Historiadores guanajuatenses la defienden.
  - En el juego se presenta siempre como «según la tradición».
- **Arquitectura para el mapa:**
  - Gran cuadro con aire de «casa fuerte», sin ventanas bajas: sólo en lo alto de cada troje. Cornisa dórica.
  - **Cantera bicolor, verdosa y rojiza** (Alamán citado por F. Vargas): es clave para la paleta.
  - Puerta de madera con placas de hierro. Por dentro, patio con pórtico de dos pisos.
  - Alrededor: la **Cuesta de Mendizábal**, los cerros del Cuarto y de San Miguel, calles empinadas y estrechas de ciudad minera en cañada, casas apretadas de colores, una tienda de enfrente de donde, según una placa, sacaron los materiales para quemar la puerta, y el río (hoy entubado).

**Lo que mete el juego (anomalía)**

| Real | En el juego | Cómo regresa |
|---|---|---|
| Se quema la puerta (según la tradición, el Pípila) | Un **saboteador anacrónico** con equipo de otra guerra (casco y extintor de otra época) intenta apagar o robar los materiales y frena al Pípila | Con la ruta única (sección 6.3): escoltar al Pípila con los materiales correctos hasta la puerta cierra la grieta: «El saboteador regresa a su guerra», y la puerta arde |

**Datos clave para el jugador**
1. Riaño era amigo de Hidalgo, pero defendió la Alhóndiga por lealtad al rey.
2. Fue la primera gran victoria insurgente y también una matanza que alejó a muchos criollos.
3. La puerta se quemó; el Pípila es símbolo popular y su existencia se debate.
4. Los realistas se vengaron en noviembre de 1810.
5. Las cabezas de los cuatro caudillos colgaron en el edificio de 1811 a 1821.
6. Hoy es el Museo Regional de Guanajuato.

**Fuentes:**
- Fulgencio Vargas, *Granaditas y su proceso histórico* (Archivo General del Gobierno de Guanajuato): <https://archivogeneralgto.guanajuato.gob.mx/bibliotecadigital/libros/25_Granaditas_y_su_proceso_historico.pdf>
- INAH, Museo Regional Alhóndiga de Granaditas: <https://lugares.inah.gob.mx/en/node/4245>
- México Desconocido, sobre el Pípila: <https://www.mexicodesconocido.com.mx/pipila-un-simbolo-de-patriotismo-mexicano.html>
- Apoyo: Wikipedia, *Toma de la Alhóndiga de Granaditas* y *El Pípila*.

### 2.4 Errores que el juego **no** debe enseñar
Las opciones equivocadas de los diálogos pueden usarlos a propósito, para que el jugador los descarte.
1. «Juárez juró y promulgó la Constitución de 1857» o «Juárez era presidente en 1857».
2. «Gómez Farías juró primero» como hecho seguro, o «se promulgó el 11 de marzo». Lo seguro es: «expedida y jurada el 5 de febrero de 1857, en vigor el 16 de septiembre».
3. Copiar de la efeméride de la CNDH «16 de junio de 1857» (es 1856) o «120 artículos» (son 128).
4. «Hidalgo gritó ¡Viva México! o ¡Viva la Independencia!».
5. «El Grito fue la noche del 15», o dar una hora exacta.
6. Poner el reloj en la fachada de la parroquia en 1810 (es de 1815).
7. Mostrar el estandarte guadalupano en Dolores (se tomó en Atotonilco).
8. «La campana que está en Dolores es la original» (está en Palacio Nacional); el toque de campana es tradición.
9. Presentar al Pípila como hecho comprobado, o decir que Hidalgo le dio la orden en persona.
10. Mostrar la Alhóndiga como una victoria limpia, o como fuerte o cuartel. Era un granero, y hubo matanza (se menciona sin escenas gráficas).
11. El «taconazo» de Josefa Ortiz como hecho; el mensajero exacto también es incierto.

> Antes de fijar fechas en diálogos, contrastar con los libros de texto de Conaliteg vigentes: el nombramiento de Juárez en Gobernación, el año de la primera mención del Pípila y el color de la cantera de Dolores.

---

## 3. Atlas de localizaciones y mapas únicos

### 3.1 Regla: un mapa exclusivo por localización real
- Cada nivel tiene **su propia escena** `.tscn`, con su `TileMapLayer`, paleta ambiental y utilería fieles al estado, la ciudad y el recinto. Ningún nivel reutiliza el mapa base de otro.
- **Mismo año no significa mismo mapa.** Dolores (N1) y Guanajuato capital (N3) son de septiembre de 1810, pero son ciudades distintas:
  - Dolores es un pueblo llano: plaza de tierra, adobe encalado, parroquia barroca.
  - Guanajuato es una ciudad minera en cañada: calles empinadas, casas de colores y la Alhóndiga de cantera verdosa y rojiza.
- Lo único que se reutiliza son **piezas genéricas** (jugador, NPC base, objeto recogible, interfaz) y herramientas de construcción, nunca el mapa.

### 3.2 Tabla de localizaciones

Las rutas `res://` siguen la estructura en español del proyecto (`AGENTS.md`). Las coordenadas en el mapa general se dan en px sobre el **mapa de México a crear** (960×544, la vista completa a zoom 1; tile de 16).

| Nivel | Estado | Ciudad / recinto | Fecha | Escena (ruta del proyecto) | Estilo del `TileMapLayer` | Tamaño sugerido (tiles de 16) | Coord. en mapa general (px / tile) |
|---|---|---|---|---|---|---|---|
| 1 | Guanajuato | Dolores (hoy Dolores Hidalgo): atrio de la parroquia y plaza | 16-sep-1810 | `res://escenas/niveles/nivel_01_plaza_dolores/nivel_01_plaza_dolores.tscn` **(existe)** | Pueblo llano: plaza de tierra y empedrado, adobe encalado, parroquia de cantera rosa, desierto con cactus | 172×96 **(existe)** | (503, 336) / (31, 21) |
| 2 | Ciudad de México | Salón de sesiones del Congreso, Palacio Nacional | 5-feb-1857 | `res://escenas/niveles/nivel_03_congreso_1857/nivel_03_congreso_1857.tscn` **(a crear)** | Interior neoclásico: duela, alfombra roja, curules de madera, columnas, galerías, dosel | 64×40 (salón) + 30×20 (pasillos y archivo) | (547, 381) / (34, 23) |
| 2b | Oaxaca | Palacio de Gobierno de Oaxaca (cierre corto) | 1857 | `res://escenas/niveles/nivel_03_congreso_1857/cierre_oaxaca.tscn` **(a crear)**, escena corta | Interior sencillo, despacho del gobernador | 24×14 | (605, 444) / (37, 27) |
| 3 | Guanajuato | Guanajuato capital: Alhóndiga de Granaditas, Cuesta de Mendizábal | 28-sep-1810 | `res://escenas/niveles/nivel_04_alhondiga_granaditas/nivel_04_alhondiga_granaditas.tscn` **(a crear)** | Ciudad en cañada: calles empinadas en diagonal, cantera verdosa y rojiza, casas de colores, cerros, río | 120×72 | (495, 340) / (30, 21) |
| 4 | Sonora | Nacozari (hoy Nacozari de García) | 7-nov-1907 | `res://escenas/niveles/nivel_02_nacozari/nivel_02_nacozari_n2.tscn` **(existe, módulo externo)** | Desierto con vía de tren y camino de tierra; tramo lateral (ver `docs/nivel_02_nacozari.md`) | Lo define su autor | (290, 93) / (18, 5) |
| 5 | Ciudad de México *(inventado)* | Plaza de la Convergencia: zócalo fracturado, de noche | Convergencia | `res://escenas/niveles/nivel_05_convergencia/nivel_05_convergencia.tscn` **(a crear)** | Mosaico de fragmentos de cada época alrededor de una fuente-portal, de noche | 96×64 | Centro del mapa, sobre la CDMX, con aura propia |

**Notas del mapa general (a crear):**
- **Hoy** `escenas/mapa_general/` es una plaza de pueblo con la entrada al Nivel 1 (`EntradaNivel1`, `codigo/niveles/entrada_evento.gd`). **Se propone** convertirlo en un **mapa de la República de 960×544**, en estilo pergamino. Las coordenadas de la tabla salen de proyectar latitud y longitud reales con 26.4 px por grado.
- **Dolores y Guanajuato** quedan a sólo unos 8 px. Hay que agregar un **recuadro ampliado del Bajío** (×4) que se abre al acercarse, con las dos anomalías separadas.
- **Ficha previa:** antes de viajar, cada anomalía muestra una **ficha del lugar** con el nombre, el estado, la fecha, una imagen y una frase de contexto, y el botón «Viajar». Ver `FichaLugar` en la sección 7.
- **Desbloqueo:**
  - N1 → N3 → N2 → N4 → N5 (orden cronológico con N3 justo después de N1), **o**
  - N1 → N2 → N3 (orden del prompt).

  Recomendación: **orden del prompt** (N1, N2, N3, N4, N5), porque así la herramienta del N2 (martillo) sirve en el N3.

### 3.3 Equivalencias de escala (prompt → proyecto)

| El prompt dice | En el proyecto significa | Por qué |
|---|---|---|
| Sprites de personajes y objetos de 64×64 | **Lienzo** de 64×64 por cuadro; el personaje mide unos **40 px** de alto. Los objetos se dibujan a su tamaño real (8 a 24 px) | Así ya está el arte (reglas, sección 2.1) |
| Escenarios de 128×128 px, o múltiplos de tile de 64 | Los mapas se miden en **tiles de 16**. Una «sala» de 128×128 px son 8×8 tiles; los niveles miden de 64×40 a 172×96 tiles | Un escenario de 128×128 px con tiles de 64 sólo tendría 2×2 tiles |
| Overworld de México de 512×512 px | Mapa general de **960×544** (una pantalla a zoom 1) con recuadro del Bajío | 512×512 no es 16:9 y se vería deformado o con bordes |

---

## 4. Catálogo de assets gratuitos para placeholders

Verificado el 3-dic-2026 abriendo la página de cada pack. Las licencias van **como las declara cada página**. «¿Encaja con 16?» significa que entra en la rejilla de 16 sin escalar.

**Reglas de uso** (se suman a `docs/reglas_de_desarrollo.md`):
1. Todo asset externo va a `arte/terceros/<nombre_del_pack>/` con su archivo de licencia. **Nunca** se mezcla con el arte propio ni en el mismo atlas.
2. Lo que pide crédito (CC-BY, OGA-BY) se registra en **`docs/creditos_assets.md`**: autor, enlace y licencia. Se muestra en una **pantalla de créditos** del juego.
3. Lo **CC-BY-SA** va aparte, en `arte/terceros/cc-by-sa/`. Cualquier derivado (un sprite editado o un atlas) se publica con la misma licencia.
4. **Escala:** se usan tiles de 16 y personajes LPC (unos 40 px en lienzo de 64), que es la regla del equipo. Las puertas y los muebles de los packs de 16 se combinan en bloques de 2×2 o 2×3 tiles. **Nunca** se escala 0.5× ni 1.5×. Los personajes de 16 px de los packs no se usan para el elenco principal (sólo como figurantes lejanos, si acaso).
5. Son **placeholders**: cuando llegue el arte propio, se cambia la textura sin cambiar el nombre de los nodos.

### 4.1 Pueblo, plaza colonial, adobe e iglesia (N1, N5)
| Pack | Enlace | Autor | Licencia | Base | ¿Encaja con 16? | Uso |
|---|---|---|---|---|---|---|
| Tiny Town | <https://kenney.nl/assets/tiny-town> | Kenney | CC0 | 16×16 | Sí | Caminos, casas y cercas rápidas |
| Roguelike/RPG pack | <https://kenney.nl/assets/roguelike-rpg-pack> | Kenney | CC0 | 16×16 (1700) | Sí | Pueblo, muebles y paneles |
| Ninja Adventure – Asset Pack | <https://pixel-boy.itch.io/ninja-adventure-asset-pack> | Pixel-Boy y AAA | CC0 (crédito opcional), «name your own price» | 16×16 | Sí | Tiles exteriores e interiores, objetos, efectos e interfaz; trae proyecto de Godot 4 |
| Serene Village – revamped | <https://limezu.itch.io/serenevillagerevamped> | LimeZu | CC BY 4.0 (**crédito**) | 16×16 | Sí | 24 casas, terreno, fogata animada |
| Zelda-like tilesets and sprites | <https://opengameart.org/content/zelda-like-tilesets-and-sprites> | ArMM1998 | CC0 | 16×16 | Sí | Exterior e interior. ⚠️ **Evitar sus árboles**: se parecen al arte de Nintendo |

### 4.2 Interiores: recinto legislativo del siglo XIX (N2)
| Pack | Enlace | Autor | Licencia | Base | ¿Encaja? | Uso |
|---|---|---|---|---|---|---|
| RPG Indoor Tileset: Expansion 1 | <https://opengameart.org/content/rpg-indoor-tileset-expansion-1> | Redshrike | CC-BY 3.0 / OGA-BY (**crédito**) | 16×16 | Sí | Muros altos, tapices, alfombras y mesas: el salón solemne |
| 16x16 indoor rpg tileset: the baseline | <https://opengameart.org/content/16x16-indoor-rpg-tileset-the-baseline> | Redshrike | CC-BY 3.0 / OGA-BY (**crédito**) | 16×16 | Sí | Duela, muros y muebles básicos |
| Roguelike Indoors | <https://kenney.nl/assets/roguelike-indoors> | Kenney | CC0 | Serie de 16 px (comprobar al descargar) | Sí | Mobiliario |
| [16x16] Indoor RPG Tileset | <https://opengameart.org/content/16x16-indoor-rpg-tileset> | armisius | CC-BY 3.0 (**crédito**) | 16×16, vista 3/4 | Sí | Interiores sencillos (cierre en Oaxaca) |

### 4.3 Cantera, empedrado, desierto y ferrocarril (N3, N4)
| Pack | Enlace | Autor | Licencia | Base | ¿Encaja? | Uso |
|---|---|---|---|---|---|---|
| Tiny Dungeon | <https://kenney.nl/assets/tiny-dungeon> | Kenney | CC0 | 16×16 | Sí | Muros y pisos de piedra (Alhóndiga) |
| 16x16 dungeon wall and cobblestone floor tiles | <https://opengameart.org/content/16x16-pixel-art-dungeon-wall-and-cobblestone-floor-tiles> | Daniel Siegmund | Elegir CC-BY 3.0 (**crédito**) | 16×16 | Sí | Muro de cantera y empedrado de Guanajuato |
| PixelWorlds Desert tileset | <https://graycatgames.itch.io/desert-tileset> | GrayCatGames | Licencia propia para todos, crédito opcional | 16×16 | Sí | Desierto de Sonora (para el módulo del N4) |
| Desert Tileset | <https://opengameart.org/content/desert-tileset-0> | Beast (encargo de OGA) | CC-BY 3.0 (**crédito**) | Probablemente 16 | Probable | Desierto complementario |
| Train Tracks Tiles 16x16 | <https://opengameart.org/content/train-tracks-tiles-also-broken-ones-16x16-2d-pixel-art> | Techspired Minds | ⚠️ **CC-BY-SA 4.0** | 16×16 | Sí | Vías (N4 y mapa del N1); van a `arte/terceros/cc-by-sa/` |
| Minery Icons! | <https://opengameart.org/content/minery-icons> | thekingphoenix | CC0 | (sin tamaño indicado) | Revisar | Carros mineros, pico, pala y antorcha (Guanajuato minero) |

### 4.4 Personajes con caminata en 4 direcciones
| Pack | Enlace | Autor | Licencia | Base | ¿Encaja? | Uso |
|---|---|---|---|---|---|---|
| Universal LPC Spritesheet Character Generator | <https://liberatedpixelcup.github.io/Universal-LPC-Spritesheet-Character-Generator/> (código: <https://github.com/LiberatedPixelCup/Universal-LPC-Spritesheet-Character-Generator>) | Comunidad LPC | Mezcla de CC0, CC-BY, OGA-BY, ⚠️ **CC-BY-SA** y GPL. **Crédito por cada autor usado** (exportar su `CREDITS.csv`) | 64×64 por cuadro | **Sí: es la regla del equipo** (unos 40 px en 64) | Insurgentes, cura, soldados, diputados, oidor e intrusos, con ropa configurable |
| Ninja Adventure (personajes) | ver 4.1 | Pixel-Boy y AAA | CC0 | Unos 16 px | Tiles sí; personajes demasiado chicos | Sólo figurantes lejanos |
| Free 16x16 Puny Characters | <https://merchant-shade.itch.io/16x16-puny-characters> | merchant-shade | CC0 | 16 en lienzo de 32 | Chicos | Sólo figurantes |

### 4.5 Iconos del maletín (herramientas y objetos)
| Pack | Enlace | Autor | Licencia | Base | ¿Encaja? | Contiene |
|---|---|---|---|---|---|---|
| 496 pixel art icons for medieval/fantasy RPG | <https://opengameart.org/content/496-pixel-art-icons-for-medievalfantasy-rpg> | Henrique Lazarini (7Soul1) | CC0 | Unos 32 px | Sí para el maletín (32 = 2 celdas de arte) | Bolsas, pergaminos y herramientas |
| CC0 Tool Icons | <https://opengameart.org/content/cc0-tool-icons> | AntumDeluge (recopilación) | CC0 | Mixto | Revisar cada uno | Herramientas, antorchas, cuerda |
| 16x16 Beginner Pixel Art Item Pack | <https://benjaminkford.itch.io/16x16-beginner-pixel-art-item-pack> | benjaminkford | CC0 | 16×16 | Sí | Pala, pico, hacha, antorcha, moneda (no trae martillo, cubeta, bolsa ni pergamino) |
| Kyrise's Free 16x16 RPG Icon Pack | <https://kyrise.itch.io/kyrises-free-16x16-rpg-icon-pack> | Kyrise | CC BY 4.0 (**crédito**) | 16, 32 y 48 | Sí | Monedas, pergaminos, velas y llaves |

> Ningún pack gratuito verificado trae juntos el martillo, la cubeta, la bolsa, el pergamino, la palanca y la tea. Combinar los dos primeros y, para lo que falte, **dibujarlo** (son iconos sencillos de 16×16 por celda; reglas, sección 2.1).

### 4.6 Efectos: fuego, humo, agua y portal
| Pack | Enlace | Autor | Licencia | Base | ¿Encaja? | Contiene |
|---|---|---|---|---|---|---|
| Free Pixel Loops | <https://store.godotengine.org/asset/cs5475/free-pixel-loops/> | cs5475 | CC0 | 32, 48 y 64 | Sí (múltiplos de 16) | 7 fuegos, 6 humos y 7 auras (portal y cierre de grieta) |
| Animated Fires | <https://stealthix.itch.io/animated-fires> | Stealthix | CC0 | (sin tamaño indicado) | Revisar | Fuegos de 3 colores |
| Ninja Adventure (efectos) | ver 4.1 | Pixel-Boy y AAA | CC0 | 16 | Sí | Más de 30 efectos |
| Splash Effect [32x32] | <https://opengameart.org/content/splash-effect-32x32> | Jesse McCarthy | CC-BY 3.0 (**crédito**) | 32×32 | Sí | Salpicadura (cubeta de agua) |
| Sparkles | <https://opengameart.org/content/sparkles> | Julien | ⚠️ **CC-BY-SA 3.0** | (sin tamaño indicado) | Revisar | Destellos |

### 4.7 Interfaz de pergamino, cuero o madera
| Pack | Enlace | Autor | Licencia | Base | ¿Encaja? | Uso |
|---|---|---|---|---|---|---|
| Parchment GUI | <https://opengameart.org/content/parchment-gui> | zwonky | CC0 | 16×16, 9-patch | Sí (`NinePatchRect`) | Fichas de lugar, paneles y botones |
| Pixel UI Pack | <https://kenney.nl/assets/pixel-ui-pack> | Kenney | CC0 | Pixel (750) | Sí | Botones y paneles genéricos |
| Pixel Parchment UI Kit | <https://opengameart.org/content/pixel-parchment-ui-kit> | Sasquatchii | CC-BY 4.0 (**crédito**) | Hecho para Ren'Py | Revisar | Menús estilo pergamino |
| Fantasy UI Borders | <https://kenney.nl/assets/fantasy-ui-borders> | Kenney | CC0 | (la página no dice si es pixel) | Revisar | Marcos decorativos |

### 4.8 Para empezar (los 5 recomendados)
1. **Ninja Adventure** (CC0): tiles, objetos, efectos e interfaz, con proyecto de Godot 4 de referencia.
2. **Kenney Roguelike/RPG pack + Roguelike Indoors** (CC0): pueblo, mobiliario e interiores.
3. **Universal LPC Character Generator**: todo el elenco a unos 40 px en lienzo de 64, con crédito por autor.
4. **Redshrike, RPG Indoor Expansion 1** (CC-BY): el salón del Congreso (N2).
5. **Free Pixel Loops + Parchment GUI** (CC0): fuego, humo, auras de portal e interfaz de pergamino.

**Descartados:**
- *Sprout Lands*: no comercial y **prohíbe redistribuir**. El repo puede ser público.
- *Modern Interiors* gratis: licencia poco clara.
- Packs western de pago.
- Packs isométricos.
- *Kenney Particle Pack*: no es pixel art.
- *Free Pixel Effects Pack*: 100×100, no encaja en la rejilla de 16.

---

## 5. Matriz de herramientas persistentes: respaldo y unicidad

### 5.1 Reglas del maletín
1. **Persistencia entre épocas.** El maletín de 8×6 es un autoload (`Inventory`, `globales/inventario_global.gd`, **existe**) y ya sobrevive a los cambios de escena. **Falta:** guardarlo en disco (`user://partida.save`), para que tampoco se pierda al cerrar el juego.
2. **Anti-bloqueo.** Si el jugador superó un nivel por otra ruta y nunca obtuvo una herramienta, en los niveles donde hace falta existe **un respaldo**:
   - una **mesa de fabricación** que combina materiales del escenario, o
   - un **artesano** que la hace a cambio de un favor.
3. **Unicidad estricta.** Cada herramienta tiene un `id` global. Al obtenerla se registra en `GameManager.collected_unique_tools`. Desde ese momento, **cualquier** punto de aparición o mesa de esa herramienta, en cualquier nivel, **se desactiva solo** (se oculta y deja de responder). No puede haber dos martillos en el maletín.
   - Si el jugador *gasta* una herramienta consumible, su `id` sigue registrado como «obtenida»; la regla de cada herramienta dice si se puede volver a fabricar.

### 5.2 Matriz

| Herramienta (`id`) | Tipo | Dónde se obtiene | Dónde sirve | Respaldo si se omitió | Cómo se evita duplicarla |
|---|---|---|---|---|---|
| `bolsa_monedas` **(existe el recurso)** | Consumible | N1, en el lugar indicado de la imagen de referencia (junto al fuerte) | N1, ruta 1 (se entrega a Villa y se gasta) | No aplica: sólo sirve en N1 y hay otras 2 rutas | `SpawnHerramientaUnica` del N1 desactivado si `bolsa_monedas` ∈ `collected_unique_tools` |
| `cubeta_agua` **(existe el recurso)** | Persistente | N1: la entrega el NPC con objeto (Vecino) al cumplir 2 favores (ruta 3) | N1 ruta 3, N3 (apagar las chispas del saboteador) y N5 (incendios) | N3: **pozo + cubeta vacía** del puesto del aguador (mesa: `cubeta_vacia` + `pozo` → `cubeta_agua`). N5: estación de respaldo | Spawn y mesas desactivados si ya está registrada. La cubeta no se gasta: se «vacía» y se rellena en pozos |
| `martillo` *(a crear)* | Persistente | N2, en el taller del carpintero del Palacio (ruta 1) | N2 ruta 1 (desmontar barricadas) y N5 (reparar barricadas) | N2: **mesa de carpintero** con `cabeza_de_hierro` (pasillo) + `mango_de_madera` (curul rota) → `martillo` | Si ya lo tiene (por ejemplo, de un nivel futuro), la caja del taller aparece vacía y la mesa se apaga |
| `palanca` *(a crear)* | Persistente | N2, en el archivo (alternativa al martillo) | N2 ruta 1 (puertas atrancadas) y N3 (levantar la losa) | N3: el **barretero** (minero) presta su barreta si el jugador le ayuda | Se registra al obtenerla; un barretero que ya «prestó» no vuelve a dar |
| `pala` *(a crear)* | Persistente | N3, en la mina o el taller (opcional) | N3 (abrir la trinchera de cobertura) y N5 (echar tierra al fuego) | N5: estación de respaldo | Unicidad estándar |
| `constitucion_1857` *(a crear)* | Misión (no se tira) | N2, al resolverse | Cierre del N2 (entregarla a Juárez) | — (se otorga al ganar) | Se quita del maletín al entregarla y se registra `is_juarez_constitution_done` |
| `losa_piedra` *(a crear)* | Misión N3 | N3: cantera junto a la Cuesta | N3: escudo dorsal del Pípila | Se recoge en el mismo nivel (hay 2 sitios) | Se quita al entregarla. Si se pierde el nivel, se reinicia |
| `brea` *(a crear)* | Misión N3 | N3: la tienda de enfrente (según la placa) | N3 | Igual que la losa | Igual |
| `tea_encendida` *(a crear)* | Misión N3 | N3: `tea` (sin encender) + fogón → `tea_encendida` | N3 | Igual | Igual |
| `reliquia_*` (3) *(a crear)* | Misión N5 | N5 | Portal final | — | Se quitan al insertarlas en el portal |

**Datos del recurso** (`codigo/objetos/objeto.gd`, `Item`, **existe**). Para la unicidad hacen falta dos campos nuevos:
- `es_unica: bool` (true para las herramientas).
- `persistente: bool` (se conserva entre niveles).

`valid_for` ya existe y sirve para decir dónde se puede usar cada herramienta.

---

## 6. Diseño detallado de niveles (1, 2, 3 y 5)

Convención de los diagramas: `[ ]` acción del jugador, `( )` estado, `◆` decisión, `⇒` cierre de grieta (retorno del intruso).

### 6.1 Nivel 1 — Dolores, 16 de septiembre de 1810 (rediseño)

**Ubicación y mapa.** `escenas/niveles/nivel_01_plaza_dolores/nivel_01_plaza_dolores.tscn` **(existe)**, de 172×96 tiles, construido con `herramientas/construir_nivel1.gd`. Siguiendo el plano de la imagen de referencia, ya tiene:
- Entrada por el camino del este.
- Plaza con fuente.
- Parroquia y campana.
- Fuerte.
- Vía, río y desierto.

**Ajustes de época** que salen de la investigación:
- Parroquia **sin reloj** (reemplazar o cubrir si el sprite lo trae).
- Ningún estandarte guadalupano.
- Agregar la **cárcel** junto al fuerte (los presos liberados).
- Agregar la **Casa del Curato**.
- La vía del tren y el tren son **anomalía**: se describen como «fragmento de 1910 que se coló por la grieta».

**Anomalía.**
- **Pancho Villa** y dos opositores revolucionarios (reemplazan a Morales y Vargas) retienen a **Hidalgo** en la plaza, frente a la cantina.
- Villa está confundido: viene de la Revolución, de 1910, y no entiende dónde está.
- Su utilería es de 1910: carabina, cananas y sombrero de ala ancha.

**Personajes:**

| NPC | Papel | Nodo actual que se reutiliza |
|---|---|---|
| Miguel Hidalgo | Héroe; retenido | `CapaEdificios/Duelo/Hidalgo` |
| Pancho Villa | Intruso (1910) | `DuelistaA` (cambia sprite y diálogo) |
| Opositor revolucionario | Intruso acompañante | `DuelistaB` |
| Ignacio Allende / Juan Aldama | Aliados de época; pistas de fecha y lugar (ruta 2) | Nuevos *(a crear)* |
| Sacristán | Campana (llamar al pueblo); pista: «la campana San José…» | `Ciudadanos/Sacristan` |
| Vecino Asustado | **Personaje de la mini-misión** (ruta 3): da la cubeta | `Ciudadanos/VecinoAsustado` |
| Doña Clara, Don Tomás, Mateo, Mujer Morada | Pistas, favores y ambiente | Existen |

**Las 3 rutas:**

**Ruta 1 — Objeto rápido (bolsa de monedas).**
1. Recoger `bolsa_monedas` en el lugar del objeto, junto al fuerte (**existe** `RecogibleBolsa`).
2. Seleccionarla en el maletín y usarla sobre Villa.
3. Villa la acepta, desconcertado («¿Pesos de plata del rey?»), y se aparta.
4. ⇒ cierre de grieta.

Es la ruta más corta y enseña poco. El diálogo de cierre de Hidalgo compensa con un dato: por qué Villa no puede estar aquí.

**Ruta 2 — Diálogo (la más larga y difícil).**
1. Juntar **3 pistas** en el pueblo: hablar con Allende (fecha), con Aldama (la conspiración fue descubierta) y con el Sacristán (es domingo y el pueblo vendrá a misa).
2. Con las 3 pistas, el debate con Villa tiene **4 rondas**. En cada una hay 3 opciones: una correcta (dato verificado) y dos falsas, tomadas de la lista de errores (2.4).
3. Si falla una ronda **clave** (la 2 o la 4), se **retrocede una ronda** y Villa «se enoja» (sube la tensión de la zona). Dos fallos seguidos reinician el debate.
4. Al ganar las 4 rondas, Villa acepta que es de otro siglo. ⇒ cierre de grieta.

**Ruta 3 — Mini-misión (cubeta de agua).**
1. Hablar con el **Vecino Asustado**. Pide 2 favores:
   1. **Recuperar su gallo perdido** en el rincón secreto del oeste, que es el «Secreto» de la imagen (**existe** el marcador `Secreto`).
   2. **Despejar el puesto** del alfarero frente al taller: mover 3 cajas o entregar un recado a Doña Clara.
2. Al cumplir los dos, entrega la **`cubeta_agua`**, que es persistente.
3. Usarla sobre Villa y el opositor: «se enfrían los ánimos», la disputa se detiene. ⇒ cierre de grieta.

**Diagrama de rutas:**
```
                    (Entrada este: el Viajero llega)
                                 │
                     [Explora / habla con Hidalgo]
                                 │
                 ┌───────────────◆ ¿Cómo resolver? ◆───────────────┐
                 │                         │                        │
       RUTA 1: Monedas           RUTA 2: Debate           RUTA 3: Mini-misión
 [Recoge bolsa_monedas]    [3 pistas: Allende,       [Vecino pide 2 favores]
 [Usa bolsa sobre Villa]    Aldama, Sacristán]       [Gallo del Secreto]
                 │         [4 rondas de argumentos]  [Despejar puesto / recado]
                 │                  │◆ ¿falla ronda clave?  [Recibe cubeta_agua]
                 │                  ├─sí→ (retrocede 1; 2 fallos = reinicia)
                 │                  │no                  [Usa cubeta en la disputa]
                 └──────────┬───────┴────────────────────────┘
                            ⇒ CIERRE DE GRIETA: «Pancho Villa regresa a 1910»
                            │
                 [Hidalgo sube al atrio · el pueblo acude · campana (tradición)]
                            │
       (is_hidalgo_saved = true) → regreso al mapa general (AparicionDesdeNivel1)

 DERROTA (opcional, sin temporizador por defecto): sólo si el «Modo reto» está
 activado y el reloj llega a 0 → retroalimentación histórica y reintento.
 Pisar la zona del enfrentamiento (ZonaPeligroDuelo) sólo empuja y avisa.
```

**Diálogos de muestra:**
- **Hidalgo:** «Viajero, esta madrugada del 16 de septiembre debía llamar al pueblo… y estos hombres armados no son de aquí.»
- **Villa:** «¿Cómo que 1810? ¡Si estamos en plena revolución, en 1910! ¿Quién es este padrecito?»
- **Ronda 2 del debate:**
  - Correcta: «Usted nació en 1878; en 1810 faltan más de 60 años para que exista.»
  - Falsa A: «Hidalgo gritará "¡Viva México!", eso prueba la fecha.» → el juego explica después por qué es falsa.
  - Falsa B: «Es la noche del 15, ya casi es la fiesta.»
- **Cierre del Sacristán:** «Dicen que la campana llamó a todos… así lo cuenta la tradición.»

**Objetos del nivel:** `bolsa_monedas` (consumible), `cubeta_agua` (persistente), `gallo` (misión), `recado` (misión).

**Lógica en Godot:**
- Se reutiliza `nivel_01_plaza_dolores.gd` (`Event1`): ya tiene el duelo, la zona de peligro, `interrupt_duel()` y `win()`.
- Se reemplazan sus 3 rutas actuales (persuadir a Morales y Vargas, objeto, campana) por las 3 nuevas:
  - Ruta 1 = la ruta de objeto actual, restringida a `bolsa_monedas`.
  - Ruta 2 = un `DebateHistorico` nuevo (recurso con rondas, opción correcta y retroceso).
  - Ruta 3 = un recurso `Mision` con 2 objetivos que, al cumplirse, da la cubeta.
- La campana queda como ambientación del cierre.
- **Pruebas:** `prueba_nivel1_rutas.gd` se reescribe para las 3 rutas nuevas, y `prueba_nivel1_accesible.gd` agrega a Allende, Aldama y el gallo.

### 6.2 Nivel 3 — Ciudad de México, 5 de febrero de 1857 (jura de la Constitución)

**Ubicación y mapa.** `escenas/niveles/nivel_03_congreso_1857/nivel_03_congreso_1857.tscn` **(a crear)**. Interior del salón de sesiones del Congreso en Palacio Nacional: 64×40 tiles para el salón y 30×20 para los pasillos y el archivo. Zonas:
```
 ┌─────────────── GALERÍA (público, de pie) ───────────────┐
 │  curules en semicírculo   ▒▒ BARRICADA ▒▒   curules     │
 │   ▒  ▒  ▒  ▒  ▒  ▒        ▒▒ (mobiliario) ▒▒   ▒  ▒  ▒  │
 │                     ┌──── MESA DE LA PRESIDENCIA ────┐  │
 │  TRIBUNA OESTE      │ Constitución · Evangelios · Cristo│ TRIBUNA ESTE
 │                     │ cirios · tinteros   [DOSEL/ESCUDO]│  │
 │                     └────── OIDOR (intruso) ────────────┘ │
 └──── puerta ── PASILLO ── ARCHIVO (borradores) ── TALLER ──┘
                    (entrada del Viajero)          (carpintero)
```

**Anomalía.**
- Un **oidor de la Real Audiencia** (peluca, toga y vara de justicia del siglo XVIII) y opositores con **cédulas reales anacrónicas**.
- Levantaron una **barricada de mobiliario** frente a la mesa de la presidencia y exigen «obedecer a Su Majestad».
- **Gómez Farías** y los diputados no pueden llegar a jurar.

**Personajes:**
- Valentín Gómez Farías (héroe del momento): anciano y firme.
- Ignacio Comonfort: dudoso, prefigura Tacubaya. Da una pista de contexto.
- León Guzmán: secretario; ayuda en la ruta 2.
- Diputados.
- El oidor (intruso).
- El carpintero del Palacio (respaldo del martillo).
- **Benito Juárez**, sólo en el cierre en Oaxaca.

**Las 2 rutas:**

**Ruta 1 — Despeje físico (herramienta).**
1. Con `martillo` o `palanca` en el maletín, desmontar los **4 bloques** de la barricada, que son celdas de la cuadrícula. Cada bloque destruido cambia el mapa de colisiones.
2. Abrir el paso para que Gómez Farías llegue a la mesa.
3. **Regla de inventario:**
   - Si `martillo` ya está en `collected_unique_tools`, se usa directo: la caja del taller aparece vacía y la mesa de fabricación se apaga.
   - Si no, se fabrica: `cabeza_de_hierro` (pasillo) + `mango_de_madera` (una curul rota) en la **mesa del carpintero** → `martillo`.
   - La `palanca` está en el archivo como alternativa (abre puertas atrancadas).

**Ruta 2 — Investigación documental y debate.**
1. En el archivo y las curules hay **8 documentos**:
   - **5 son de la Constitución** (artículos de los derechos del hombre, la república federal, sin fueros ni nobleza, la libertad de imprenta).
   - **3 son cédulas virreinales falsas** o anacrónicas (por ejemplo, «Real Cédula de 1760: toda ley requiere sanción del Rey»).
2. El jugador los arrastra a 2 columnas: **«Ley de 1857»** y **«Fuera de época»**. Se usa la mecánica del maletín.
3. Con los 5 artículos correctos, el **duelo argumentativo** con el oidor tiene **3 rondas**: el virreinato terminó en 1821, ya no hay rey en México, y lo que dicen los derechos del hombre.
4. Si falla, el oidor «recupera» un documento y hay que volver a buscarlo.

**Diagrama de rutas:**
```
                    (Entrada: pasillo de Palacio Nacional)
                                   │
                  [Habla con Gómez Farías · ve la barricada]
                                   │
                ┌──────────────────◆ ¿Cómo resolver? ◆─────────────┐
                │                                                   │
      RUTA 1: Despeje físico                       RUTA 2: Documentos y debate
      ◆ ¿martillo/palanca registrados?             [Busca 8 documentos]
       ├─sí→ [Usa la herramienta]                  [Clasifica: Ley 1857 / Fuera de época]
       └─no→ [Cabeza de hierro + mango]            [Debate de 3 rondas con el oidor]
              [Mesa del carpintero → martillo]      ◆ ¿falla? → pierde un documento
       [Desmonta 4 bloques de barricada]                         │
                └───────────────────┬──────────────────────────────┘
                     ⇒ CIERRE: «El oidor regresa a 1760» · las cédulas se desvanecen
                                    │
            [Gómez Farías jura · el Congreso jura · Comonfort la expide]
                                    │
            [Cinemática corta: el Viajero lleva la Constitución a Oaxaca]
            [Juárez, gobernador, la recibe: «La pondré en práctica de inmediato»]
                                    │
        (is_juarez_constitution_done = true) → mapa general (AparicionDesdeNivel2)

 DERROTA: no hay derrota dura. Si el jugador se rinde, «Salir» lo regresa al
 mapa general y puede reintentar.
```

**Diálogos de muestra:**
- **Gómez Farías:** «Joven, esta Constitución reconoce los derechos del hombre. No permitiremos que nadie nos impida jurarla.»
- **Oidor:** «¡Insolentes! Ninguna ley vale sin la sanción de Su Majestad Católica.»
- **Opción correcta en el debate:** «El virreinato terminó en 1821. En 1857 México es una república: no hay rey que sancione.»
- **Cierre de Juárez en Oaxaca:** «En 1857 se publicó la Constitución… me apresuraré a ponerla en práctica.» (Paráfrasis de sus *Apuntes para mis hijos*. En el juego se marca como cita adaptada.)

**Objetos del nivel:** `martillo` o `palanca` (persistentes), `cabeza_de_hierro` y `mango_de_madera` (materiales), 8 `documento_*` (misión) y `constitucion_1857` (misión, se entrega a Juárez).

**Lógica en Godot:**
- Escena nueva que hereda de `EventBase`.
- `BarricadaDestructible`: un `StaticBody2D` con `herramienta_requerida`.
- `ClasificadorDocumentos`: interfaz que reutiliza el maletín.
- `DebateHistorico`, el mismo componente del N1.
- `MesaFabricacion` con su `RecetaFabricacion`.
- Escena corta `cierre_oaxaca.tscn`.
- **Pruebas:** `prueba_nivel3_congreso_rutas`, `prueba_nivel3_congreso_accesible` y `prueba_herramientas_unicas` (martillo ya obtenido → caja vacía y mesa apagada).

### 6.3 Nivel 4 — Guanajuato, 28 de septiembre de 1810 (la Alhóndiga)

**Ubicación y mapa.** `escenas/niveles/nivel_04_alhondiga_granaditas/nivel_04_alhondiga_granaditas.tscn` **(a crear)**, de 120×72 tiles, **completamente distinto** del N1. Ciudad en cañada:
- Calles empedradas que suben en diagonal (la **Cuesta de Mendizábal**).
- Casas de colores apretadas.
- La **Alhóndiga** arriba: un gran cuadro de **cantera verdosa y rojiza**, con ventanas sólo en lo alto y la **puerta de madera con placas de hierro**.
- Los cerros del Cuarto y de San Miguel.
- El río en el fondo de la cañada.
- La **tienda de enfrente**, de donde salen los materiales.

```
   CERRO DEL CUARTO          CERRO DE SAN MIGUEL
        ╲  (fuego enemigo desde la azotea: zonas de daño) ╱
   ┌──────────────── ALHÓNDIGA (cantera verdosa/rojiza) ────────────────┐
   │      ventanas altas ·  ·  ·              ·  ·  ·  ventanas altas     │
   └────────────────────────[ PUERTA ]───────────────────────────────────┘
         ▲ zona de fuego  ▲ trinchera (pala)  ▲ zona de fuego
         ╲ CUESTA DE MENDIZÁBAL (sube en diagonal) ╲
   TIENDA DE ENFRENTE (brea) · CANTERA (losa) · FOGÓN (encender la tea)
         ╲ calles empinadas · casas de colores · río al fondo ╲
                        (Entrada del Viajero, abajo)
```

**Anomalía.** Un **saboteador anacrónico**, con casco y extintor de otra guerra, apaga los fuegos de los insurgentes, roba materiales y bloquea al Pípila. Es la anomalía que hay que cerrar.

**Personajes:**
- El Pípila (héroe, «según la tradición»), barretero.
- Hidalgo y Allende: al fondo; dan la intimación inicial y el contexto.
- El tendero de la tienda de enfrente.
- El barretero amigo (respaldo de la palanca).
- El aguador (respaldo de la cubeta).
- El saboteador (intruso).
- Riaño: sólo en el diálogo de contexto («Mi deber es pelear como soldado»). No se muestra su muerte.

**Ruta única (crítica, con derrota directa).** Reunir los materiales **correctos** según la tradición y escoltar al Pípila:
1. **`losa_piedra`** (escudo dorsal), en la cantera. Hay 2 sitios. Con `palanca` se levanta al instante; sin ella, el barretero ayuda (respaldo).
2. **`brea`**, en la tienda de enfrente.
3. **`tea`** + fogón → **`tea_encendida`**.
4. Opcionales:
   - `pala`: abrir una **trinchera** que da cobertura en el camino.
   - `cubeta_agua`: apagar las chispas que lanza el saboteador. Si no la tiene, el aguador da una cubeta vacía y se llena en el pozo.
5. Entregar los 3 materiales al Pípila (estado *Cubierto* → *Avanzando*).
6. **Escoltarlo**: el jugador se adelanta a las zonas de fuego y las cubre (trinchera, agua o bloquear al saboteador) mientras el Pípila sube por la cuesta.

**Derrota directa** (game over con retroalimentación educativa) si:
- Se entrega un **objeto incorrecto**. Por ejemplo, la «cubeta» como escudo: «El agua no protege de las balas…».
- El Pípila se queda **sin protección** en una zona de fuego. Su vida (`hp`) llega a 0: «La tradición cuenta que usó una losa sobre la espalda…».
- Se acaba el **tiempo** del asalto. El reloj se activa sólo aquí. En el *Modo historia* es más largo, por accesibilidad.

```
                         (Entrada: calle baja de la cañada)
                                     │
                  [Contexto: Hidalgo intima a Riaño · llega el saboteador]
                                     │
       [Reúne: losa_piedra ─ brea ─ tea → fogón → tea_encendida]
            │◆ ¿tiene palanca?  sí→ levanta la losa / no→ el barretero ayuda
            │◆ ¿tiene cubeta?   sí→ apaga chispas / no→ aguador + pozo
            │◆ ¿tiene pala?     sí→ abre trinchera (opcional)
                                     │
                      [Entrega los 3 materiales al Pípila]
                                     │◆ ¿objeto incorrecto? ─sí→ DERROTA (explicación)
                                     │no
                 [ESCOLTA por la Cuesta: cubrir zonas de fuego, frenar al saboteador]
                                     │◆ ¿Pípila sin protección? ─sí→ DERROTA
                                     │◆ ¿se acabó el tiempo?    ─sí→ DERROTA
                                     │no
                          [El Pípila llega a la puerta]
                                     ⇒ CIERRE: «El saboteador regresa a su guerra»
                       [La puerta arde · los insurgentes entran]
          [Epílogo en texto: victoria, saqueo y represalias, sin escenas gráficas]
                                     │
             (is_pipila_saved = true) → mapa general (AparicionDesdeNivel3)
```

**Diálogos de muestra:**
- **El Pípila:** «Dicen que soy barretero y que la puerta no aguantará… si me cubren la espalda.»
- **Tendero:** «¿Brea? Llévesela, muchacho; aquí todos queremos que se acabe esto.»
- **Derrota por objeto incorrecto:** «Eso no detiene una bala. Según la tradición, el Pípila se cubrió con una losa de piedra. ¡Inténtalo de nuevo!»
- **Epílogo:** «La toma fue una victoria insurgente… y también una tragedia: hubo muertos y saqueo, y muchos criollos se alejaron del movimiento.»

**Lógica en Godot:**
- Escena nueva que hereda de `EventBase`, con `use_timer = true`.
- `PipilaEscolta`: máquina de estados `enum` + `match`, con los estados `CUBIERTO`, `AVANZANDO`, `EXPUESTO`, `LLEGO` y `CAIDO`.
- `ZonaFuego`: un `Area2D` con un `Timer` de daño periódico.
- `Saboteador`: patrulla con `Path2D`/`PathFollow2D`.
- Recetas en `MesaFabricacion` (la tea).
- **Pruebas:** `prueba_nivel4_alhondiga_rutas` (victoria y las 3 derrotas) y `prueba_nivel4_alhondiga_accesible`.

### 6.4 Nivel 2 — Nacozari, Sonora, 1907
`[Módulo en desarrollo externo]` — lo diseña y programa otro integrante. **Ya existe una primera versión** (commit `9ffe4bf`, 3-dic-2026). **Rediseño implementado (9-dic-2026):** pasa de corredor con temporizador a una **persecución a caballo** (12000 px, ~57 s, tren ×1.5, jinete 240 px/s frente a 200 del tren, cajas cada 500 px). La presión de vapor ya **no es un peligro**: baja sola y el jinete **aviva el fogón** para que el tren cruce El Seís; si llega a 0, el fuego alcanza la dinamita. Sin válvulas ni palanca (se quitaron para no contradecir la historia). HUD nuevo (barra de avance al centro, presión fina, objetivo de 3 s) y jinete/caballo reescalados (75/56 px). **Fidelidad histórica revisada el 9-dic-2026:** quién conduce y muere es Jesús García (epílogo), no el jugador. El diseño completo está en `docs/nivel_02_nacozari.md`. El contrato con el resto del juego **ya se cumple**:
- **Escena:** `res://escenas/niveles/nivel_02_nacozari/nivel_02_nacozari_n2.tscn` **(existe)**, clase `NacozariLevel`, que hereda de `EventBase`.
- **Entrada:** hoy, `EntradaNivel4` en el mapa general, un arco de prototipo con acceso directo. En el mapa de México irá sobre Sonora, en (290, 93) px, y se desbloqueará con `is_pipila_saved`.
- **Salida al ganar** (existe):
  - `GameManager.set_flag("is_nacozari_saved", true)`.
  - Regreso con `SceneTransition.change_scene(…, "AparicionDesdeNivel4")`.
- **Pruebas:** `prueba_nivel2_nacozari` y `prueba_nivel2_nacozari_accesible` **(existen y pasan)**.
- **Maletín:** si el nivel llega a usar o crear herramientas persistentes, las registra en `collected_unique_tools` y las agrega a la matriz de la sección 5.
- **Aliado en el N5:** Jesús García, con la bonificación «ralentiza la propagación de anomalías».
- **Pendiente de su autor:** verificar los datos históricos con fuentes institucionales (su documento lo indica) y reemplazar el arte provisional.

### 6.5 Nivel 5 — La Convergencia Temporal (nivel final)

**Ubicación y mapa.** `escenas/niveles/nivel_05_convergencia/nivel_05_convergencia.tscn` **(a crear)**, de 96×64 tiles. Es una plaza nocturna inventada sobre la Ciudad de México: el **zócalo fracturado**. Alrededor de una **fuente-portal** central hay 4 cuadrantes, cada uno un fragmento de una época:
- **NO:** el atrio de Dolores.
- **NE:** las curules del Congreso.
- **SO:** la cantera de Granaditas.
- **SE:** la estación de Nacozari.

Las calles entre cuadrantes son «costuras» del tiempo.

**Premisa.** El núcleo de la fractura colapsa: aparecen **fuegos**, **intrusos menores** y **barricadas** de todas las épocas. El Viajero tiene que aguantar mientras reúne **3 reliquias temporales**, que abren el portal de regreso al presente.

**Mecánica:**
- **Supervivencia táctica:**
  - Cada cierto tiempo aparecen fuegos (`SpawnFuego`) sobre los edificios.
  - La **salud de la plaza** (`Plaza.salud`) baja con cada fuego activo.
  - Si llega a 0, se pierde, con retroalimentación y reintento.
- **Herramientas:**
  - `cubeta_agua`: apaga fuegos; se recarga en las fuentes.
  - `martillo`: repara barricadas, que dan cobertura.
  - `pala`: echa tierra para cortar la propagación.
  - La **estación de respaldo** sólo ofrece las herramientas que el jugador **no** tenga (regla de unicidad).
- **3 reliquias**, cada una un mini-puzle de repaso:
  1. **Reliquia de la Independencia:** ordenar 4 sucesos de 1810 (la conspiración, el Grito, Granaditas, la captura).
  2. **Reliquia de la Reforma:** emparejar artículos de la Constitución con su significado.
  3. **Reliquia de la Revolución y el Porfiriato:** devolver objetos anacrónicos a su época correcta (repaso de las anomalías).
- **Aliados con bonificación pasiva:** sólo aparecen los que el jugador salvó.

| Aliado | Condición | Lugar | Bonificación |
|---|---|---|---|
| Miguel Hidalgo | `is_hidalgo_saved` | Cuadrante NO | Convoca vecinos: **−25 %** de propagación del fuego en su cuadrante |
| Benito Juárez | `is_juarez_constitution_done` | Cuadrante NE | «Orden y ley»: las barricadas se reparan solas (+10 de resistencia cada 15 s) |
| El Pípila | `is_pipila_saved` | Cuadrante SO | Escudo de losa: la primera zona de fuego no hace daño al Viajero |
| Jesús García | `is_nacozari_saved` | Cuadrante SE | Ralentiza las anomalías: **+2 s** entre apariciones |

```
                    (Llegada a la plaza fracturada)
                               │
          [Aliados disponibles se colocan en sus cuadrantes]
                               │
     ┌───────── bucle de supervivencia ─────────┐
     │ fuegos aparecen → [apagar · reparar · cubrir]
     │ ◆ ¿Plaza.salud = 0? ─sí→ DERROTA (repaso y reintento)
     └──────────────┬───────────────────────────┘
                    │ en paralelo
     [Reliquia 1: ordenar 1810] [Reliquia 2: Constitución] [Reliquia 3: devolver objetos]
                    │◆ ¿3 reliquias?
                    │sí
          [Insertarlas en la fuente-portal]
                    ⇒ GRAN CIERRE: los héroes regresan a sus épocas
                    │
          (juego_terminado = true) → créditos (con créditos de assets)
```

**Lógica en Godot:**
- `ControladorConvergencia`, que hereda de `EventBase`.
- `SpawnFuego` (corrutina con `Timer`).
- `Aliado`: componente que lee su bandera y aplica la bonificación por señal.
- `EstacionRespaldo`: una `MesaFabricacion` que filtra por unicidad.
- Puzles de las reliquias como recursos `.tres`.
- **Pruebas:** `prueba_nivel5_aliados` (cada bandera activa su bonificación), `prueba_nivel5_respaldo` (no ofrece lo que ya se tiene) y `prueba_nivel5_accesible`.

---

## 7. Arquitectura técnica en Godot 4

Sigue la estructura del proyecto (`AGENTS.md`, `docs/renombrado.md`).

### 7.1 Carpetas
```
videojuego-historico/
├── escenas/niveles/
│   ├── nivel_01_plaza_dolores/           (existe)
│   ├── nivel_03_congreso_1857/           (a crear) + cierre_oaxaca.tscn
│   ├── nivel_04_alhondiga_granaditas/    (a crear)
│   ├── nivel_02_nacozari/                (módulo externo)
│   └── nivel_05_convergencia/            (a crear)
├── escenas/mapa_general/                  (existe; se convierte en mapa de México + recuadro del Bajío)
├── escenas/interfaz/ficha_lugar/          (a crear) ficha previa al viaje
├── codigo/niveles/                        evento_base.gd (existe) · zona_anomalia.gd · debate_historico.gd (a crear)
├── codigo/objetos/                        objeto.gd (existe) · spawn_herramienta_unica.gd · mesa_fabricacion.gd ·
│                                          barricada_destructible.gd (a crear)
├── codigo/misiones/                       mision.gd · objetivo_mision.gd · intruso_temporal.gd ·
│                                          receta_fabricacion.gd (a crear)
├── datos/misiones/                        nivel1_favores_vecino.tres … (a crear)
├── datos/intrusos/                        pancho_villa.tres · oidor_real_audiencia.tres · saboteador.tres (a crear)
├── datos/recetas/                         martillo.tres · tea_encendida.tres · cubeta_agua.tres (a crear)
├── datos/debates/                         nivel1_villa.tres · nivel2_oidor.tres (a crear)
├── datos/lugares/                         dolores_1810.tres · congreso_1857.tres … (fichas del mapa; a crear)
├── arte/terceros/<pack>/ y arte/terceros/cc-by-sa/   placeholders con su LICENSE
└── pruebas/                               prueba_nivelN_rutas · prueba_nivelN_accesible · prueba_herramientas_unicas
```

### 7.2 Datos guiados por recursos (en lugar del JSON del prompt)
El prompt pedía JSON. El proyecto usa **recursos `.tres` con `class_name`**: se editan en el inspector de Godot, tienen tipos y no necesitan un cargador. El mismo esquema, como recursos:

```gdscript
# codigo/misiones/intruso_temporal.gd
class_name IntrusoTemporal
extends Resource
@export var id: StringName                 # &"pancho_villa"
@export var nombre: String                 # "Francisco 'Pancho' Villa"
@export var epoca_origen: String           # "Revolución Mexicana, 1910"
@export var anio_origen: int = 1910
@export var pistas_visuales: Array[String] # ["sombrero de ala ancha", "cananas", "carabina"]
@export var objetos_anacronicos: Array[StringName]
@export var mensaje_retorno: String        # "Pancho Villa regresa a 1910"

# codigo/misiones/mision.gd
class_name Mision
extends Resource
@export var id: StringName                 # &"nivel1_favores_vecino"
@export var objetivos: Array[ObjetivoMision]
@export var recompensa: Item               # datos/objetos/cubeta_agua.tres
@export var bandera_al_completar: String   # "n1_favores_hechos"

# codigo/misiones/receta_fabricacion.gd
class_name RecetaFabricacion
extends Resource
@export var resultado: Item                # martillo
@export var materiales: Array[StringName]  # [&"cabeza_de_hierro", &"mango_de_madera"]
@export var consume_materiales: bool = true

# codigo/niveles/debate_historico.gd (datos de cada ronda)
class_name RondaDebate
extends Resource
@export_multiline var planteamiento: String
@export var opciones: Array[String]        # 3 opciones
@export var correcta: int                  # índice
@export var es_clave: bool                 # si falla, retrocede
@export_multiline var explicacion: String  # por qué las otras son falsas (fuente en docs/fuentes_historicas.md)
```

Los diálogos siguen con `Dialogue`, `DialogueLine` y `DialogueChoice` (`codigo/dialogos/`, **existen**), que ya manejan banderas por línea y saltos (`next_line`).

### 7.3 Estado global y unicidad: `GameManager` (`globales/gestor_juego.gd`, existe)
Hoy guarda `flags` y `pending_spawn`, con `set_flag`, `get_flag`, `has_flag` y `reset_progress`. Se agrega:

```gdscript
## Herramientas únicas que el jugador ya obtuvo alguna vez (regla de unicidad).
var collected_unique_tools: Array[StringName] = []
signal herramienta_registrada(id: StringName)

func herramienta_obtenida(id: StringName) -> bool:
	return id in collected_unique_tools

func registrar_herramienta(id: StringName) -> void:
	if id in collected_unique_tools:
		return
	collected_unique_tools.append(id)
	herramienta_registrada.emit(id)

## Guardado de la campaña: banderas, herramientas y maletín.
func guardar() -> void: ...      # ConfigFile o JSON en user://partida.save
func cargar() -> void: ...
```

Banderas de progreso (contrato entre niveles):
- `is_hidalgo_saved` **(existe)**
- `is_juarez_constitution_done`
- `is_pipila_saved`
- `is_nacozari_saved`
- `juego_terminado`

### 7.4 Maletín y unicidad (`Inventory`, `globales/inventario_global.gd`, existe)
- `add_item` (existe) llama a `GameManager.registrar_herramienta(item.id)` cuando `item.es_unica`.
- Antes de agregar, si `item.es_unica and Inventory.has_item(item.id)`, se rechaza: **nunca hay dos iguales**.
- **`SpawnHerramientaUnica`** *(a crear)*: hereda del `Pickup` (`codigo/objetos/objeto_recogible.gd`, existe). En `_ready()` y al recibir la señal `herramienta_registrada`, se desactiva si `GameManager.herramienta_obtenida(item.id)`.
- **`MesaFabricacion`** *(a crear)*: un `Area2D` con `receta: RecetaFabricacion`. Sólo se activa si **no** se obtuvo el resultado y hay materiales en el maletín. Con eso implementa el anti-bloqueo y la unicidad a la vez.

### 7.5 Componentes reutilizables nuevos
| Componente | Tipo | Qué hace | Usado en |
|---|---|---|---|
| `ZonaAnomalia` | `Area2D` + efecto | Marca al intruso (aura de Free Pixel Loops). Al llamar `cerrar_grieta()`, reproduce el cierre, muestra `mensaje_retorno` y hace `queue_free()` del intruso | N1, N2, N3 y N5 |
| `DebateHistorico` | Nodo + `RondaDebate` | Rondas de 3 opciones con retroceso en las rondas clave; avisa con `debate_ganado` o `debate_perdido` | N1 ruta 2, N2 ruta 2 |
| `BarricadaDestructible` | `StaticBody2D` | `herramienta_requerida`; al usarla, `queue_free()` y actualiza la navegación | N2, N5 |
| `ZonaFuego` | `Area2D` + `Timer` | Daño periódico; se apaga con `cubeta_agua` o `pala` | N3, N5 |
| `FichaLugar` | `Control` (pergamino) | Ficha previa: lugar, estado, fecha, imagen y contexto, con el botón «Viajar» | Mapa general |
| `Aliado` | Nodo | Lee su bandera y aplica la bonificación del N5 | N5 |

### 7.6 Pruebas (regla del equipo: ningún nivel sin su prueba)
- `prueba_nivelN_rutas.gd`: cada ruta de victoria y cada derrota.
- `prueba_nivelN_accesible.gd`: todo se alcanza desde la entrada. Ya existe para el N1 (`prueba_nivel1_accesible.gd`) y sirve de plantilla.
- `prueba_herramientas_unicas.gd`:
  - Una herramienta obtenida desactiva sus spawns y mesas en todos los niveles.
  - El maletín rechaza duplicados.
  - El respaldo aparece sólo si falta la herramienta.
- `prueba_guardado.gd`: guardar y cargar conserva banderas, herramientas y maletín.

---

## Anexo A. Equivalencias entre el prompt y las reglas del equipo
| El prompt pide | El plan hace | Motivo |
|---|---|---|
| Sprites de 64×64, escenarios de 128×128, Overworld de 512×512 | Lienzo de 64 con personaje de unos 40 px; tiles de 16; mapas medidos en tiles; mapa general de 960×544 | Reglas, secciones 1 a 3; así está construido el N1 |
| Rutas `res://scenes/levels/Level1_Dolores_1810.tscn` | `res://escenas/niveles/nivel_01_plaza_dolores/…` | Renombrado a español (PR #5) |
| Datos en JSON | Recursos `.tres` con `class_name` | Ya hay tipos y editor; no hace falta un cargador |
| `GameState.gd` / `InventoryGrid.gd` | `GameManager` (`globales/gestor_juego.gd`), `Inventory` (`globales/inventario_global.gd`), `InventoryGrid` (`codigo/maletin/cuadricula_maletin.gd`) | Las clases ya existen con esos nombres |
| «Juárez jura y promulga» | Jura del Congreso y Comonfort, y cierre con Juárez en Oaxaca | Es lo históricamente correcto (sección 2.2) |
| Pípila como hecho | «Según la tradición» | Su existencia está en debate (sección 2.3) |

## Anexo B. Orden de trabajo sugerido
1. **Base común:**
   - `collected_unique_tools` y el guardado en disco.
   - Unicidad en `Inventory`.
   - `SpawnHerramientaUnica` y `MesaFabricacion`.
   - `ZonaAnomalia`.
   - `prueba_herramientas_unicas`.
2. **Nivel 1 rediseñado:** Villa, las 3 rutas, ajustes de época y pruebas actualizadas.
3. **Mapa general de México:** recuadro del Bajío, `FichaLugar` y desbloqueos.
4. **Nivel 2:** salón y cierre en Oaxaca. **Nivel 3:** Guanajuato en cañada.
5. **Nivel 4:** ya está integrado (`9ffe4bf`); falta conectarlo al mapa de México y al desbloqueo por `is_pipila_saved`.
6. **Nivel 5** y pantalla de créditos, con `docs/creditos_assets.md`.

Cada paso va en su propia rama y PR a `desarollo`, con pruebas en verde y las fuentes nuevas registradas en `docs/fuentes_historicas.md`.
