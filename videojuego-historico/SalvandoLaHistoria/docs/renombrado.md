# Renombrado a español (diciembre de 2026)

Las carpetas, los archivos y los nodos del proyecto se pasaron a español para encontrar las cosas por lo que son. Las **clases y los autoloads conservan su nombre** (para no reescribir todo el código).

## Qué hacer después de actualizar `desarollo`

1. Cierra Godot, haz `git pull` y vuelve a abrir el proyecto. Godot reimporta solo; si el editor muestra errores de rutas viejas, cierra y borra la carpeta `videojuego-historico/.godot/` (es caché, se regenera).
2. Si tenías una rama con trabajo sin subir, al traer `desarollo` Git puede marcar conflictos en archivos que se movieron: aplica tus cambios sobre la ruta nueva (usa la tabla de abajo).
3. En tu código nuevo usa las rutas y los nombres de nodo nuevos (por ejemplo `CapaEdificios/Duelo/DuelistaA`, no `BuildingsLayer/Duelo/DuelistA`).

## Clases y autoloads: en qué archivo están

| Clase / autoload | Archivo |
|---|---|
| `BenchZone` | `codigo/objetos/zona_banca.gd` |
| `BotonMenu` | `codigo/interfaz/boton_menu.gd` |
| `Dialogue` | `codigo/dialogos/dialogo.gd` |
| `DialogueBox` | `codigo/interfaz/caja_dialogo.gd` |
| `DialogueChoice` | `codigo/dialogos/opcion_dialogo.gd` |
| `DialogueLine` | `codigo/dialogos/linea_dialogo.gd` |
| `Event1` | `escenas/niveles/nivel_01_plaza_dolores/nivel_01_plaza_dolores.gd` |
| `EventBase` | `codigo/niveles/evento_base.gd` |
| `EventEntry` | `codigo/niveles/entrada_evento.gd` |
| `FloatingJoystick` | `codigo/interfaz/joystick_flotante.gd` |
| `HouseDoor` | `codigo/objetos/puerta_casa.gd` |
| `HUD` | `codigo/interfaz/hud.gd` |
| `InteractTarget` | `codigo/niveles/objetivo_interactivo.gd` |
| `InventoryGrid` | `codigo/maletin/cuadricula_maletin.gd` |
| `Item` | `codigo/objetos/objeto.gd` |
| `LevelBase` | `codigo/niveles/nivel_base.gd` |
| `NPC` | `codigo/personajes/npc.gd` |
| `OptionsMenu` | `codigo/interfaz/menu_opciones.gd` |
| `PauseMenu` | `codigo/interfaz/menu_pausa.gd` |
| `Pickup` | `codigo/objetos/objeto_recogible.gd` |
| `PlaceholderArt` | `codigo/mundo/arte_provisional.gd` |
| `Player` | `codigo/personajes/jugador.gd` |
| `TouchButton` | `codigo/interfaz/boton_tactil.gd` |
| `TouchControls` | `codigo/interfaz/controles_tactiles.gd` |
| `TransitionLayer` | `codigo/interfaz/capa_transicion.gd` |
| `UISkinData` | `codigo/interfaz/datos_estilo_interfaz.gd` |
| `GameManager` (autoload) | `globales/gestor_juego.gd` |
| `UISkin` (autoload) | `globales/estilo_interfaz.gd` |
| `Settings` (autoload) | `globales/configuracion.gd` |
| `DialogueManager` (autoload) | `globales/gestor_dialogos.gd` |
| `Inventory` (autoload) | `globales/inventario_global.gd` |
| `SceneTransition` (autoload) | `globales/transicion_escenas.gd` |

## Nodos renombrados

| Antes | Ahora |
|---|---|
| `Player` | `Jugador` |
| `BuildingsLayer` / `GroundLayer` | `CapaEdificios` / `CapaSuelo` |
| `Spawns` / `SpawnDefault` / `SpawnFromEvent1` | `PuntosDeAparicion` / `AparicionInicial` / `AparicionDesdeNivel1` |
| `DuelistA` / `DuelistB` / `DuelHazardZone` | `DuelistaA` / `DuelistaB` / `ZonaPeligroDuelo` |
| `Prompt` | `Aviso` |
| `PickupBolsa` / `PickupCubeta` / `Pickup` | `RecogibleBolsa` / `RecogibleCubeta` / `ObjetoRecogible` |
| `InteractionArea` | `AreaInteraccion` |
| `PauseMenu` / `MainMenu` / `OptionsMenu` | `MenuPausa` / `MenuPrincipal` / `MenuOpciones` |
| `InventoryUI` / `DialogueBox` / `TouchControls` / `TransitionLayer` | `Maletin` / `CajaDialogo` / `ControlesTactiles` / `CapaTransicion` |
| `Overworld` / `Event1` / `Event1Entry` | `MapaGeneral` / `Nivel01PlazaDolores` / `EntradaNivel1` |
| `CasaS2B` / `CasaS2` / `CasaS1` / `CasaN1` | `Mercado` / `Farmacia` / `CasaAdobeOeste` / `CasaFilaNorte` |
| `BancoNorte1` / `BancoNorte2` / `BancoSur1` / `BancoSur2` | `BancaFuenteOeste` / `BancaFuenteEste` / `BancaFuenteSur1` / `BancaFuenteSur2` |
| `Saloon` / `Vigneta` | `Salon` / `Vineta` |
| `TestXxx` (raíz de cada prueba) | `PruebaXxx`, igual que su archivo |

## Lo que se borró (sigue en el historial de Git)

- Previews y gifs viejos del jugador (`v4/`), el `player_frames.tres` viejo, respaldos del menú y el proyecto de Godot anidado en `resources/menuv0.2/`, `event1_map.tscn`, previews y `__pycache__` de `tools/`, `.apk.idsig`, `native.pkl`, `tamanos.json` y la vista previa de assets.
- Sprites de la escala vieja (hojas `B-J…` y `M-H…`, `Personaje.png`, `Sprites Miguel Hidalgo/Benito Juarez.png`) y el tileset de 64 px (`village_tileset` y `tile_*.png`).
- La demo del inventario con objetos de plantilla (pistola, escopeta, botiquín, radio, munición), la `inventory_ui.tscn` repetida, plantillas vacías (`inventory_item.gd`, `item_ui.gd`, `item_data.gd`), la plaza de prueba y su prueba, y los props viejos sin uso de `assets/sprites/props/`.

## Archivos movidos

| Antes | Ahora |
|---|---|
| `autoload/dialogue_manager.gd` | `videojuego-historico/globales/gestor_dialogos.gd` |
| `autoload/game_manager.gd` | `videojuego-historico/globales/gestor_juego.gd` |
| `autoload/inventory.gd` | `videojuego-historico/globales/inventario_global.gd` |
| `autoload/scene_transition.gd` | `videojuego-historico/globales/transicion_escenas.gd` |
| `autoload/settings.gd` | `videojuego-historico/globales/configuracion.gd` |
| `autoload/ui_skin.gd` | `videojuego-historico/globales/estilo_interfaz.gd` |
| `scenes/events/event1/event1.tscn` | `videojuego-historico/escenas/niveles/nivel_01_plaza_dolores/nivel_01_plaza_dolores.tscn` |
| `scenes/events/event1/event1.gd` | `videojuego-historico/escenas/niveles/nivel_01_plaza_dolores/nivel_01_plaza_dolores.gd` |
| `scenes/overworld/overworld.tscn` | `videojuego-historico/escenas/mapa_general/mapa_general.tscn` |
| `scenes/overworld/overworld.gd` | `videojuego-historico/escenas/mapa_general/mapa_general.gd` |
| `scenes/overworld/overworld_map.tscn` | `videojuego-historico/escenas/mapa_general/mapa_general_terreno.tscn` |
| `scenes/player/player.tscn` | `videojuego-historico/escenas/personajes/jugador/jugador.tscn` |
| `scenes/npc/npc.tscn` | `videojuego-historico/escenas/personajes/npc/npc.tscn` |
| `scenes/items/pickup.tscn` | `videojuego-historico/escenas/objetos/objeto_recogible.tscn` |
| `scenes/ui/dialogue_box.tscn` | `videojuego-historico/escenas/interfaz/dialogo/caja_dialogo.tscn` |
| `scenes/ui/hud.tscn` | `videojuego-historico/escenas/interfaz/hud/hud.tscn` |
| `scenes/ui/inventory_ui.tscn` | `videojuego-historico/escenas/interfaz/maletin/maletin.tscn` |
| `scenes/ui/main_menu.tscn` | `videojuego-historico/escenas/interfaz/menus/menu_principal.tscn` |
| `scenes/ui/options_menu.tscn` | `videojuego-historico/escenas/interfaz/menus/menu_opciones.tscn` |
| `scenes/ui/pause_menu.tscn` | `videojuego-historico/escenas/interfaz/menus/menu_pausa.tscn` |
| `scenes/ui/touch_controls.tscn` | `videojuego-historico/escenas/interfaz/controles_tactiles/controles_tactiles.tscn` |
| `scenes/ui/transition_layer.tscn` | `videojuego-historico/escenas/interfaz/transicion/capa_transicion.tscn` |
| `scripts/level_base.gd` | `videojuego-historico/codigo/niveles/nivel_base.gd` |
| `scripts/events/event_base.gd` | `videojuego-historico/codigo/niveles/evento_base.gd` |
| `scripts/events/event_entry.gd` | `videojuego-historico/codigo/niveles/entrada_evento.gd` |
| `scripts/events/interact_target.gd` | `videojuego-historico/codigo/niveles/objetivo_interactivo.gd` |
| `scripts/items/item.gd` | `videojuego-historico/codigo/objetos/objeto.gd` |
| `scripts/items/pickup.gd` | `videojuego-historico/codigo/objetos/objeto_recogible.gd` |
| `scripts/objects/bench_zone.gd` | `videojuego-historico/codigo/objetos/zona_banca.gd` |
| `scripts/objects/house_door.gd` | `videojuego-historico/codigo/objetos/puerta_casa.gd` |
| `scripts/npc/npc.gd` | `videojuego-historico/codigo/personajes/npc.gd` |
| `scripts/player/player.gd` | `videojuego-historico/codigo/personajes/jugador.gd` |
| `scripts/npc/dialogue.gd` | `videojuego-historico/codigo/dialogos/dialogo.gd` |
| `scripts/npc/dialogue_line.gd` | `videojuego-historico/codigo/dialogos/linea_dialogo.gd` |
| `scripts/npc/dialogue_choice.gd` | `videojuego-historico/codigo/dialogos/opcion_dialogo.gd` |
| `scripts/ui/boton_menu.gd` | `videojuego-historico/codigo/interfaz/boton_menu.gd` |
| `scripts/ui/dialogue_box.gd` | `videojuego-historico/codigo/interfaz/caja_dialogo.gd` |
| `scripts/ui/floating_joystick.gd` | `videojuego-historico/codigo/interfaz/joystick_flotante.gd` |
| `scripts/ui/hud.gd` | `videojuego-historico/codigo/interfaz/hud.gd` |
| `scripts/ui/main_menu.gd` | `videojuego-historico/codigo/interfaz/menu_principal.gd` |
| `scripts/ui/options_menu.gd` | `videojuego-historico/codigo/interfaz/menu_opciones.gd` |
| `scripts/ui/pause_menu.gd` | `videojuego-historico/codigo/interfaz/menu_pausa.gd` |
| `scripts/ui/touch_button.gd` | `videojuego-historico/codigo/interfaz/boton_tactil.gd` |
| `scripts/ui/touch_controls.gd` | `videojuego-historico/codigo/interfaz/controles_tactiles.gd` |
| `scripts/ui/transition_layer.gd` | `videojuego-historico/codigo/interfaz/capa_transicion.gd` |
| `scripts/ui/ui_skin_data.gd` | `videojuego-historico/codigo/interfaz/datos_estilo_interfaz.gd` |
| `scripts/world/placeholder_art.gd` | `videojuego-historico/codigo/mundo/arte_provisional.gd` |
| `inventario/data/inventory_grid.gd` | `videojuego-historico/codigo/maletin/cuadricula_maletin.gd` |
| `inventario/UI/inventory_ui.gd` | `videojuego-historico/codigo/maletin/maletin_interfaz.gd` |
| `resources/dialogues/event1_persuasion_a.tres` | `videojuego-historico/datos/dialogos/nivel1_persuadir_capitan_morales.tres` |
| `resources/dialogues/event1_persuasion_b.tres` | `videojuego-historico/datos/dialogos/nivel1_persuadir_teniente_vargas.tres` |
| `resources/dialogues/event1_resolution.tres` | `videojuego-historico/datos/dialogos/nivel1_desenlace.tres` |
| `resources/dialogues/event1_sorpresa.tres` | `videojuego-historico/datos/dialogos/nivel1_sorpresa.tres` |
| `resources/dialogues/hidalgo_intro.tres` | `videojuego-historico/datos/dialogos/hidalgo_presentacion.tres` |
| `resources/dialogues/hidalgo_nivel1.tres` | `videojuego-historico/datos/dialogos/hidalgo_nivel1_opciones.tres` |
| `resources/dialogues/npc_don_tomas_pre.tres` | `videojuego-historico/datos/dialogos/don_tomas_antes_del_rescate.tres` |
| `resources/dialogues/npc_don_tomas_post.tres` | `videojuego-historico/datos/dialogos/don_tomas_despues_del_rescate.tres` |
| `resources/dialogues/npc_dona_clara_pre.tres` | `videojuego-historico/datos/dialogos/dona_clara_antes_del_rescate.tres` |
| `resources/dialogues/npc_dona_clara_post.tres` | `videojuego-historico/datos/dialogos/dona_clara_despues_del_rescate.tres` |
| `resources/dialogues/npc_hidalgo_plaza_pre.tres` | `videojuego-historico/datos/dialogos/hidalgo_plaza_antes_del_rescate.tres` |
| `resources/dialogues/npc_hidalgo_plaza_post.tres` | `videojuego-historico/datos/dialogos/hidalgo_plaza_despues_del_rescate.tres` |
| `resources/dialogues/npc_mateo_pre.tres` | `videojuego-historico/datos/dialogos/mateo_antes_del_rescate.tres` |
| `resources/dialogues/npc_mateo_post.tres` | `videojuego-historico/datos/dialogos/mateo_despues_del_rescate.tres` |
| `resources/dialogues/npc_mujer_morada_pre.tres` | `videojuego-historico/datos/dialogos/mujer_morada_antes_del_rescate.tres` |
| `resources/dialogues/npc_mujer_morada_post.tres` | `videojuego-historico/datos/dialogos/mujer_morada_despues_del_rescate.tres` |
| `resources/dialogues/npc_sacristan_pre.tres` | `videojuego-historico/datos/dialogos/sacristan_antes_del_rescate.tres` |
| `resources/dialogues/npc_sacristan_post.tres` | `videojuego-historico/datos/dialogos/sacristan_despues_del_rescate.tres` |
| `resources/dialogues/npc_testigo_pre.tres` | `videojuego-historico/datos/dialogos/testigo_antes_del_rescate.tres` |
| `resources/dialogues/npc_testigo_post.tres` | `videojuego-historico/datos/dialogos/testigo_despues_del_rescate.tres` |
| `resources/dialogues/npc_vecino_pre.tres` | `videojuego-historico/datos/dialogos/vecino_asustado_antes_del_rescate.tres` |
| `resources/dialogues/npc_vecino_post.tres` | `videojuego-historico/datos/dialogos/vecino_asustado_despues_del_rescate.tres` |
| `resources/dialogues/viajero_plaza.tres` | `videojuego-historico/datos/dialogos/viajero_plaza.tres` |
| `resources/items/bolsa_monedas.tres` | `videojuego-historico/datos/objetos/bolsa_monedas.tres` |
| `resources/items/cubeta_agua.tres` | `videojuego-historico/datos/objetos/cubeta_agua.tres` |
| `resources/items/mapa.tres` | `videojuego-historico/datos/objetos/mapa.tres` |
| `resources/player/player_frames_v4.tres` | `videojuego-historico/datos/jugador/animaciones_jugador.tres` |
| `resources/ui/ui_skin.tres` | `videojuego-historico/datos/interfaz/estilo_interfaz.tres` |
| `assets/tilesets/colonial_tileset.tres` | `videojuego-historico/arte/tilesets/tileset_colonial.tres` |
| `assets/tilesets/colonial_ground_tileset.png` | `videojuego-historico/arte/tilesets/tileset_colonial.png` |
| `v4/S.png` | `videojuego-historico/arte/personajes/jugador/jugador_caminar_abajo.png` |
| `v4/N.png` | `videojuego-historico/arte/personajes/jugador/jugador_caminar_arriba.png` |
| `v4/E.png` | `videojuego-historico/arte/personajes/jugador/jugador_caminar_derecha.png` |
| `v4/W.png` | `videojuego-historico/arte/personajes/jugador/jugador_caminar_izquierda.png` |
| `assets/sprites/player_idle.png` | `videojuego-historico/arte/personajes/jugador/jugador_quieto_respaldo.png` |
| `assets/sprites/player_walk.png` | `videojuego-historico/arte/personajes/jugador/jugador_caminar_respaldo.png` |
| `assets/Accest_Dialago_Prueba1/png/personaje_viajero_64x64.png` | `videojuego-historico/arte/personajes/jugador/viajero_boceto.png` |
| `assets/Accest_Dialago_Prueba1/pxo/personaje_viajero_64x64.pxo` | `videojuego-historico/arte/personajes/jugador/pixelorama/viajero_boceto.pxo` |
| `assets/sprites/NPC'S/npc_hidalgo.png` | `videojuego-historico/arte/personajes/npc/npc_por_defecto_hidalgo.png` |
| `assets/N1salvando_la_historia_plaza/png/personajes/capitan_morales.png` | `videojuego-historico/arte/personajes/npc/capitan_morales.png` |
| `assets/N1salvando_la_historia_plaza/png/personajes/capitan_morales_caminar_8f.png` | `videojuego-historico/arte/personajes/npc/capitan_morales_caminar_8_cuadros.png` |
| `assets/N1salvando_la_historia_plaza/png/personajes/dona_clara.png` | `videojuego-historico/arte/personajes/npc/dona_clara.png` |
| `assets/N1salvando_la_historia_plaza/png/personajes/dona_clara_caminar_8f.png` | `videojuego-historico/arte/personajes/npc/dona_clara_caminar_8_cuadros.png` |
| `assets/N1salvando_la_historia_plaza/png/personajes/hidalgo.png` | `videojuego-historico/arte/personajes/npc/hidalgo.png` |
| `assets/N1salvando_la_historia_plaza/png/personajes/hidalgo_caminar_8f.png` | `videojuego-historico/arte/personajes/npc/hidalgo_caminar_8_cuadros.png` |
| `assets/N1salvando_la_historia_plaza/png/personajes/mateo.png` | `videojuego-historico/arte/personajes/npc/mateo.png` |
| `assets/N1salvando_la_historia_plaza/png/personajes/mateo_caminar_8f.png` | `videojuego-historico/arte/personajes/npc/mateo_caminar_8_cuadros.png` |
| `assets/N1salvando_la_historia_plaza/png/personajes/mujer_morada.png` | `videojuego-historico/arte/personajes/npc/mujer_morada.png` |
| `assets/N1salvando_la_historia_plaza/png/personajes/mujer_morada_caminar_8f.png` | `videojuego-historico/arte/personajes/npc/mujer_morada_caminar_8_cuadros.png` |
| `assets/N1salvando_la_historia_plaza/png/personajes/sacristan.png` | `videojuego-historico/arte/personajes/npc/sacristan.png` |
| `assets/N1salvando_la_historia_plaza/png/personajes/sacristan_caminar_8f.png` | `videojuego-historico/arte/personajes/npc/sacristan_caminar_8_cuadros.png` |
| `assets/N1salvando_la_historia_plaza/png/personajes/teniente_vargas.png` | `videojuego-historico/arte/personajes/npc/teniente_vargas.png` |
| `assets/N1salvando_la_historia_plaza/png/personajes/teniente_vargas_caminar_8f.png` | `videojuego-historico/arte/personajes/npc/teniente_vargas_caminar_8_cuadros.png` |
| `assets/N1salvando_la_historia_plaza/png/personajes/testigo.png` | `videojuego-historico/arte/personajes/npc/testigo.png` |
| `assets/N1salvando_la_historia_plaza/png/personajes/testigo_caminar_8f.png` | `videojuego-historico/arte/personajes/npc/testigo_caminar_8_cuadros.png` |
| `assets/N1salvando_la_historia_plaza/png/personajes/vecino_asustado.png` | `videojuego-historico/arte/personajes/npc/vecino_asustado.png` |
| `assets/N1salvando_la_historia_plaza/png/personajes/vecino_asustado_caminar_8f.png` | `videojuego-historico/arte/personajes/npc/vecino_asustado_caminar_8_cuadros.png` |
| `assets/N1salvando_la_historia_plaza/pixelorama/personajes/capitan_morales_caminar_8f.pxo` | `videojuego-historico/arte/personajes/npc/pixelorama/capitan_morales_caminar_8_cuadros.pxo` |
| `assets/N1salvando_la_historia_plaza/pixelorama/personajes/dona_clara_caminar_8f.pxo` | `videojuego-historico/arte/personajes/npc/pixelorama/dona_clara_caminar_8_cuadros.pxo` |
| `assets/N1salvando_la_historia_plaza/pixelorama/personajes/hidalgo_caminar_8f.pxo` | `videojuego-historico/arte/personajes/npc/pixelorama/hidalgo_caminar_8_cuadros.pxo` |
| `assets/N1salvando_la_historia_plaza/pixelorama/personajes/mateo_caminar_8f.pxo` | `videojuego-historico/arte/personajes/npc/pixelorama/mateo_caminar_8_cuadros.pxo` |
| `assets/N1salvando_la_historia_plaza/pixelorama/personajes/mujer_morada_caminar_8f.pxo` | `videojuego-historico/arte/personajes/npc/pixelorama/mujer_morada_caminar_8_cuadros.pxo` |
| `assets/N1salvando_la_historia_plaza/pixelorama/personajes/sacristan_caminar_8f.pxo` | `videojuego-historico/arte/personajes/npc/pixelorama/sacristan_caminar_8_cuadros.pxo` |
| `assets/N1salvando_la_historia_plaza/pixelorama/personajes/teniente_vargas_caminar_8f.pxo` | `videojuego-historico/arte/personajes/npc/pixelorama/teniente_vargas_caminar_8_cuadros.pxo` |
| `assets/N1salvando_la_historia_plaza/pixelorama/personajes/testigo_caminar_8f.pxo` | `videojuego-historico/arte/personajes/npc/pixelorama/testigo_caminar_8_cuadros.pxo` |
| `assets/N1salvando_la_historia_plaza/pixelorama/personajes/vecino_asustado_caminar_8f.pxo` | `videojuego-historico/arte/personajes/npc/pixelorama/vecino_asustado_caminar_8_cuadros.pxo` |
| `assets/portraits/don_tomas.png` | `videojuego-historico/arte/personajes/retratos/retrato_don_tomas.png` |
| `assets/portraits/dona_clara.png` | `videojuego-historico/arte/personajes/retratos/retrato_dona_clara.png` |
| `assets/portraits/hidalgo.png` | `videojuego-historico/arte/personajes/retratos/retrato_hidalgo.png` |
| `assets/portraits/mateo.png` | `videojuego-historico/arte/personajes/retratos/retrato_mateo.png` |
| `assets/portraits/morales.png` | `videojuego-historico/arte/personajes/retratos/retrato_capitan_morales.png` |
| `assets/portraits/mujer_morada.png` | `videojuego-historico/arte/personajes/retratos/retrato_mujer_morada.png` |
| `assets/portraits/sacristan.png` | `videojuego-historico/arte/personajes/retratos/retrato_sacristan.png` |
| `assets/portraits/vargas.png` | `videojuego-historico/arte/personajes/retratos/retrato_teniente_vargas.png` |
| `assets/portraits/vecino.png` | `videojuego-historico/arte/personajes/retratos/retrato_vecino_asustado.png` |
| `assets/portraits/viajero.png` | `videojuego-historico/arte/personajes/retratos/retrato_viajero.png` |
| `assets/N1salvando_la_historia_plaza/png/casas/casa_este_baja.png` | `videojuego-historico/arte/edificios/casa_este_baja.png` |
| `assets/N1salvando_la_historia_plaza/png/casas/casa_este_L.png` | `videojuego-historico/arte/edificios/casa_este_en_l.png` |
| `assets/N1salvando_la_historia_plaza/png/casas/casa_norte_izq.png` | `videojuego-historico/arte/edificios/casa_norte_izquierda.png` |
| `assets/N1salvando_la_historia_plaza/png/casas/casa_oeste_baja.png` | `videojuego-historico/arte/edificios/casa_oeste_baja.png` |
| `assets/N1salvando_la_historia_plaza/png/casas/casa_oeste_media.png` | `videojuego-historico/arte/edificios/casa_oeste_media.png` |
| `assets/N1salvando_la_historia_plaza/png/casas/edificio_dos_pisos.png` | `videojuego-historico/arte/edificios/edificio_dos_pisos.png` |
| `assets/N1salvando_la_historia_plaza/png/casas/iglesia.png` | `videojuego-historico/arte/edificios/iglesia.png` |
| `assets/N1salvando_la_historia_plaza/png/casas/taller.png` | `videojuego-historico/arte/edificios/taller.png` |
| `assets/N1salvando_la_historia_plaza/pixelorama/casas/casa_este_baja.pxo` | `videojuego-historico/arte/edificios/pixelorama/casa_este_baja.pxo` |
| `assets/N1salvando_la_historia_plaza/pixelorama/casas/casa_este_L.pxo` | `videojuego-historico/arte/edificios/pixelorama/casa_este_en_l.pxo` |
| `assets/N1salvando_la_historia_plaza/pixelorama/casas/casa_norte_izq.pxo` | `videojuego-historico/arte/edificios/pixelorama/casa_norte_izquierda.pxo` |
| `assets/N1salvando_la_historia_plaza/pixelorama/casas/casa_oeste_baja.pxo` | `videojuego-historico/arte/edificios/pixelorama/casa_oeste_baja.pxo` |
| `assets/N1salvando_la_historia_plaza/pixelorama/casas/casa_oeste_media.pxo` | `videojuego-historico/arte/edificios/pixelorama/casa_oeste_media.pxo` |
| `assets/N1salvando_la_historia_plaza/pixelorama/casas/edificio_dos_pisos.pxo` | `videojuego-historico/arte/edificios/pixelorama/edificio_dos_pisos.pxo` |
| `assets/N1salvando_la_historia_plaza/pixelorama/casas/iglesia.pxo` | `videojuego-historico/arte/edificios/pixelorama/iglesia.pxo` |
| `assets/N1salvando_la_historia_plaza/pixelorama/casas/taller.pxo` | `videojuego-historico/arte/edificios/pixelorama/taller.pxo` |
| `assets/Accest_Dialago_Prueba1/png/casa_adobe_128x128.png` | `videojuego-historico/arte/edificios/casa_adobe.png` |
| `assets/Accest_Dialago_Prueba1/png/casa_blanca_128x128.png` | `videojuego-historico/arte/edificios/casa_blanca.png` |
| `assets/Accest_Dialago_Prueba1/pxo/casa_adobe_128x128.pxo` | `videojuego-historico/arte/edificios/pixelorama/casa_adobe.pxo` |
| `assets/Accest_Dialago_Prueba1/pxo/casa_blanca_128x128.pxo` | `videojuego-historico/arte/edificios/pixelorama/casa_blanca.pxo` |
| `assets/props/arco_entrada_mision.png` | `videojuego-historico/arte/edificios/arco_entrada_mision.png` |
| `assets/props/brillo_arco.png` | `videojuego-historico/arte/edificios/arco_entrada_mision_brillo.png` |
| `assets/Accest_Dialago_Prueba1/png/arbol_128x128.png` | `videojuego-historico/arte/decoracion/arbol.png` |
| `assets/Accest_Dialago_Prueba1/png/arbusto_64x64.png` | `videojuego-historico/arte/decoracion/arbusto.png` |
| `assets/Accest_Dialago_Prueba1/png/barril_a_64x64.png` | `videojuego-historico/arte/decoracion/barril_a.png` |
| `assets/Accest_Dialago_Prueba1/png/barril_b_64x64.png` | `videojuego-historico/arte/decoracion/barril_b.png` |
| `assets/Accest_Dialago_Prueba1/png/helecho_a_64x64.png` | `videojuego-historico/arte/decoracion/helecho.png` |
| `assets/Accest_Dialago_Prueba1/png/pila_de_madera_64x64.png` | `videojuego-historico/arte/decoracion/pila_de_madera.png` |
| `assets/Accest_Dialago_Prueba1/png/rocas_64x64.png` | `videojuego-historico/arte/decoracion/rocas.png` |
| `assets/Accest_Dialago_Prueba1/pxo/arbol_128x128.pxo` | `videojuego-historico/arte/decoracion/pixelorama/arbol.pxo` |
| `assets/Accest_Dialago_Prueba1/pxo/arbusto_64x64.pxo` | `videojuego-historico/arte/decoracion/pixelorama/arbusto.pxo` |
| `assets/Accest_Dialago_Prueba1/pxo/barril_a_64x64.pxo` | `videojuego-historico/arte/decoracion/pixelorama/barril_a.pxo` |
| `assets/Accest_Dialago_Prueba1/pxo/barril_b_64x64.pxo` | `videojuego-historico/arte/decoracion/pixelorama/barril_b.pxo` |
| `assets/Accest_Dialago_Prueba1/pxo/helecho_a_64x64.pxo` | `videojuego-historico/arte/decoracion/pixelorama/helecho.pxo` |
| `assets/Accest_Dialago_Prueba1/pxo/pila_de_madera_64x64.pxo` | `videojuego-historico/arte/decoracion/pixelorama/pila_de_madera.pxo` |
| `assets/Accest_Dialago_Prueba1/pxo/rocas_64x64.pxo` | `videojuego-historico/arte/decoracion/pixelorama/rocas.pxo` |
| `assets/N1salvando_la_historia_plaza/png/decoraciones/cactus_grande.png` | `videojuego-historico/arte/decoracion/cactus_grande.png` |
| `assets/N1salvando_la_historia_plaza/png/decoraciones/cajas_barriles.png` | `videojuego-historico/arte/decoracion/cajas_y_barriles.png` |
| `assets/N1salvando_la_historia_plaza/png/decoraciones/fuente.png` | `videojuego-historico/arte/decoracion/fuente.png` |
| `assets/N1salvando_la_historia_plaza/pixelorama/decoraciones/cactus_grande.pxo` | `videojuego-historico/arte/decoracion/pixelorama/cactus_grande.pxo` |
| `assets/N1salvando_la_historia_plaza/pixelorama/decoraciones/cajas_barriles.pxo` | `videojuego-historico/arte/decoracion/pixelorama/cajas_y_barriles.pxo` |
| `assets/N1salvando_la_historia_plaza/pixelorama/decoraciones/fuente.pxo` | `videojuego-historico/arte/decoracion/pixelorama/fuente.pxo` |
| `assets/N1salvando_la_historia_plaza/png/objetos/banca.png` | `videojuego-historico/arte/objetos/banca.png` |
| `assets/N1salvando_la_historia_plaza/png/objetos/barril.png` | `videojuego-historico/arte/objetos/barril.png` |
| `assets/N1salvando_la_historia_plaza/png/objetos/costal.png` | `videojuego-historico/arte/objetos/costal.png` |
| `assets/N1salvando_la_historia_plaza/png/objetos/cubeta.png` | `videojuego-historico/arte/objetos/cubeta.png` |
| `assets/N1salvando_la_historia_plaza/png/objetos/farola.png` | `videojuego-historico/arte/objetos/farola.png` |
| `assets/N1salvando_la_historia_plaza/png/objetos/maceta_chica.png` | `videojuego-historico/arte/objetos/maceta_chica.png` |
| `assets/N1salvando_la_historia_plaza/png/objetos/maceta_grande.png` | `videojuego-historico/arte/objetos/maceta_grande.png` |
| `assets/N1salvando_la_historia_plaza/pixelorama/objetos/banca.pxo` | `videojuego-historico/arte/objetos/pixelorama/banca.pxo` |
| `assets/N1salvando_la_historia_plaza/pixelorama/objetos/barril.pxo` | `videojuego-historico/arte/objetos/pixelorama/barril.pxo` |
| `assets/N1salvando_la_historia_plaza/pixelorama/objetos/costal.pxo` | `videojuego-historico/arte/objetos/pixelorama/costal.pxo` |
| `assets/N1salvando_la_historia_plaza/pixelorama/objetos/cubeta.pxo` | `videojuego-historico/arte/objetos/pixelorama/cubeta.pxo` |
| `assets/N1salvando_la_historia_plaza/pixelorama/objetos/farola.pxo` | `videojuego-historico/arte/objetos/pixelorama/farola.pxo` |
| `assets/N1salvando_la_historia_plaza/pixelorama/objetos/maceta_chica.pxo` | `videojuego-historico/arte/objetos/pixelorama/maceta_chica.pxo` |
| `assets/N1salvando_la_historia_plaza/pixelorama/objetos/maceta_grande.pxo` | `videojuego-historico/arte/objetos/pixelorama/maceta_grande.pxo` |
| `assets/props/campana_cuerda.png` | `videojuego-historico/arte/objetos/campana_con_cuerda.png` |
| `inventario/art/icons/bolsa_monedas.png` | `videojuego-historico/arte/objetos/iconos/icono_bolsa_monedas.png` |
| `inventario/art/icons/mapa.png` | `videojuego-historico/arte/objetos/iconos/icono_mapa.png` |
| `assets/props/destello_espadas.png` | `videojuego-historico/arte/efectos/destello_espadas.png` |
| `assets/props/flecha_abajo.png` | `videojuego-historico/arte/efectos/flecha_abajo.png` |
| `assets/props/globo_alerta.png` | `videojuego-historico/arte/efectos/globo_alerta.png` |
| `assets/Accest_Dialago_Prueba1/png/caja_dialogo_512x139.png` | `videojuego-historico/arte/interfaz/dialogo/caja_dialogo.png` |
| `assets/Accest_Dialago_Prueba1/pxo/caja_dialogo_512x139.pxo` | `videojuego-historico/arte/interfaz/dialogo/pixelorama/caja_dialogo.pxo` |
| `inventario/art/suitcase_closed_cover.png` | `videojuego-historico/arte/interfaz/maletin/maletin_tapa_cerrada.png` |
| `inventario/art/suitcase_open_lid.png` | `videojuego-historico/arte/interfaz/maletin/maletin_tapa_abierta.png` |
| `inventario/art/suitcase_tray.png` | `videojuego-historico/arte/interfaz/maletin/maletin_bandeja.png` |
| `resources/menuv0.2/png/fondo.png` | `videojuego-historico/arte/interfaz/menu/fondo.png` |
| `resources/menuv0.2/png/titulo.png` | `videojuego-historico/arte/interfaz/menu/titulo.png` |
| `resources/menuv0.2/png/texto_continuar_amarillo.png` | `videojuego-historico/arte/interfaz/menu/texto_continuar_amarillo.png` |
| `resources/menuv0.2/png/texto_continuar_gris.png` | `videojuego-historico/arte/interfaz/menu/texto_continuar_gris.png` |
| `resources/menuv0.2/png/texto_nuevo_juego_amarillo.png` | `videojuego-historico/arte/interfaz/menu/texto_nuevo_juego_amarillo.png` |
| `resources/menuv0.2/png/texto_nuevo_juego_gris.png` | `videojuego-historico/arte/interfaz/menu/texto_nuevo_juego_gris.png` |
| `resources/menuv0.2/png/texto_opciones_amarillo.png` | `videojuego-historico/arte/interfaz/menu/texto_opciones_amarillo.png` |
| `resources/menuv0.2/png/texto_opciones_gris.png` | `videojuego-historico/arte/interfaz/menu/texto_opciones_gris.png` |
| `resources/menuv0.2/png/texto_salir_amarillo.png` | `videojuego-historico/arte/interfaz/menu/texto_salir_amarillo.png` |
| `resources/menuv0.2/png/texto_salir_gris.png` | `videojuego-historico/arte/interfaz/menu/texto_salir_gris.png` |
| `resources/menuv0.2/png/vineta_amarilla_der.png` | `videojuego-historico/arte/interfaz/menu/vineta_amarilla_der.png` |
| `resources/menuv0.2/png/vineta_amarilla_izq.png` | `videojuego-historico/arte/interfaz/menu/vineta_amarilla_izq.png` |
| `resources/menuv0.2/png/vineta_gris_der.png` | `videojuego-historico/arte/interfaz/menu/vineta_gris_der.png` |
| `resources/menuv0.2/png/vineta_gris_izq.png` | `videojuego-historico/arte/interfaz/menu/vineta_gris_izq.png` |
| `resources/menuv0.2/pxo/boton_continuar_amarillo.pxo` | `videojuego-historico/arte/interfaz/menu/pixelorama/boton_continuar_amarillo.pxo` |
| `resources/menuv0.2/pxo/boton_continuar_gris_click.pxo` | `videojuego-historico/arte/interfaz/menu/pixelorama/boton_continuar_gris_click.pxo` |
| `resources/menuv0.2/pxo/boton_nuevo_juego_amarillo.pxo` | `videojuego-historico/arte/interfaz/menu/pixelorama/boton_nuevo_juego_amarillo.pxo` |
| `resources/menuv0.2/pxo/boton_nuevo_juego_gris_click.pxo` | `videojuego-historico/arte/interfaz/menu/pixelorama/boton_nuevo_juego_gris_click.pxo` |
| `resources/menuv0.2/pxo/boton_opciones_amarillo.pxo` | `videojuego-historico/arte/interfaz/menu/pixelorama/boton_opciones_amarillo.pxo` |
| `resources/menuv0.2/pxo/boton_opciones_gris_click.pxo` | `videojuego-historico/arte/interfaz/menu/pixelorama/boton_opciones_gris_click.pxo` |
| `resources/menuv0.2/pxo/boton_salir_amarillo.pxo` | `videojuego-historico/arte/interfaz/menu/pixelorama/boton_salir_amarillo.pxo` |
| `resources/menuv0.2/pxo/boton_salir_gris_click.pxo` | `videojuego-historico/arte/interfaz/menu/pixelorama/boton_salir_gris_click.pxo` |
| `resources/menuv0.2/pxo/fondo_512x512.pxo` | `videojuego-historico/arte/interfaz/menu/pixelorama/fondo.pxo` |
| `resources/menuv0.2/pxo/titulo_128x41.pxo` | `videojuego-historico/arte/interfaz/menu/pixelorama/titulo.pxo` |
| `resources/menuv0.2/LEEME.txt` | `videojuego-historico/arte/interfaz/menu/LEEME.txt` |
| `assets/Accest_Dialago_Prueba1/LEEME.txt` | `videojuego-historico/arte/LEEME.txt` |
| `resources/menuv0.2/musicamenu/menu.mp3` | `videojuego-historico/sonido/musica/musica_menu.mp3` |
| `assets/audio/coin.wav` | `videojuego-historico/sonido/efectos/moneda.wav` |
| `assets/audio/door.wav` | `videojuego-historico/sonido/efectos/puerta.wav` |
| `assets/audio/hit.wav` | `videojuego-historico/sonido/efectos/golpe.wav` |
| `assets/audio/jump.wav` | `videojuego-historico/sonido/efectos/salto.wav` |
| `assets/audio/select.wav` | `videojuego-historico/sonido/efectos/seleccionar.wav` |
| `assets/audio/water.wav` | `videojuego-historico/sonido/efectos/agua.wav` |
| `tools/construir_nivel1.gd` | `videojuego-historico/herramientas/construir_nivel1.gd` |
| `tools/build_colonial_maps.py` | `videojuego-historico/herramientas/construir_mapas_coloniales.py` |
| `tools/generate_colonial_assets.py` | `videojuego-historico/herramientas/generar_arte_colonial.py` |
| `tools/render_scene_preview.py` | `videojuego-historico/herramientas/vista_previa_escena.py` |
| `tests/test_assets.gd` | `videojuego-historico/pruebas/prueba_arte.gd` |
| `tests/test_assets.tscn` | `videojuego-historico/pruebas/prueba_arte.tscn` |
| `tests/test_cierre_dialogo.gd` | `videojuego-historico/pruebas/prueba_cierre_dialogo.gd` |
| `tests/test_cierre_dialogo.tscn` | `videojuego-historico/pruebas/prueba_cierre_dialogo.tscn` |
| `tests/test_dialogue_choices.gd` | `videojuego-historico/pruebas/prueba_opciones_dialogo.gd` |
| `tests/test_dialogue_choices.tscn` | `videojuego-historico/pruebas/prueba_opciones_dialogo.tscn` |
| `tests/test_event1_rutas.gd` | `videojuego-historico/pruebas/prueba_nivel1_rutas.gd` |
| `tests/test_event1_rutas.tscn` | `videojuego-historico/pruebas/prueba_nivel1_rutas.tscn` |
| `tests/test_inventory_improvements.gd` | `videojuego-historico/pruebas/prueba_maletin_mejoras.gd` |
| `tests/test_inventory_improvements.tscn` | `videojuego-historico/pruebas/prueba_maletin_mejoras.tscn` |
| `tests/test_nivel_limpio.gd` | `videojuego-historico/pruebas/prueba_nivel_limpio.gd` |
| `tests/test_nivel_limpio.tscn` | `videojuego-historico/pruebas/prueba_nivel_limpio.tscn` |
| `tests/test_nivel1_accesible.gd` | `videojuego-historico/pruebas/prueba_nivel1_accesible.gd` |
| `tests/test_nivel1_accesible.tscn` | `videojuego-historico/pruebas/prueba_nivel1_accesible.tscn` |
| `tests/test_phase1.gd` | `videojuego-historico/pruebas/prueba_fase1_jugador.gd` |
| `tests/test_phase1.tscn` | `videojuego-historico/pruebas/prueba_fase1_jugador.tscn` |
| `tests/test_phase2.gd` | `videojuego-historico/pruebas/prueba_fase2_dialogos.gd` |
| `tests/test_phase2.tscn` | `videojuego-historico/pruebas/prueba_fase2_dialogos.tscn` |
| `tests/test_phase3.gd` | `videojuego-historico/pruebas/prueba_fase3_cambio_escena.gd` |
| `tests/test_phase3.tscn` | `videojuego-historico/pruebas/prueba_fase3_cambio_escena.tscn` |
| `tests/test_phase4.gd` | `videojuego-historico/pruebas/prueba_fase4_evento.gd` |
| `tests/test_phase4.tscn` | `videojuego-historico/pruebas/prueba_fase4_evento.tscn` |
| `tests/test_phase5.gd` | `videojuego-historico/pruebas/prueba_fase5_objetos.gd` |
| `tests/test_phase5.tscn` | `videojuego-historico/pruebas/prueba_fase5_objetos.tscn` |
| `tests/test_sit_bench.gd` | `videojuego-historico/pruebas/prueba_sentarse_banca.gd` |
| `tests/test_sit_bench.tscn` | `videojuego-historico/pruebas/prueba_sentarse_banca.tscn` |
| `tests/test_spatial_inventory.gd` | `videojuego-historico/pruebas/prueba_maletin_cuadricula.gd` |
| `tests/test_spatial_inventory.tscn` | `videojuego-historico/pruebas/prueba_maletin_cuadricula.tscn` |
| `tests/test_suitcase_ui.gd` | `videojuego-historico/pruebas/prueba_maletin_interfaz.gd` |
| `tests/test_suitcase_ui.tscn` | `videojuego-historico/pruebas/prueba_maletin_interfaz.tscn` |
| `tests/test_touch.gd` | `videojuego-historico/pruebas/prueba_controles_tactiles.gd` |
| `tests/test_touch.tscn` | `videojuego-historico/pruebas/prueba_controles_tactiles.tscn` |
| `tests/test_ui.gd` | `videojuego-historico/pruebas/prueba_menus.gd` |
| `tests/test_ui.tscn` | `videojuego-historico/pruebas/prueba_menus.tscn` |
| `INTEGRACION_INVENTARIO.md` | `docs/maletin_integracion.md` |
| `INVENTARIO_MEJORAS.md` | `docs/maletin_mejoras.md` |
| `MALETA_VISUAL.md` | `docs/maletin_visual.md` |
