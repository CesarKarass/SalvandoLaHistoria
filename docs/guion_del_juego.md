# Guion del juego — «Salvando la Historia»

Este documento reúne **lo que pasa en cada nivel, qué dice cada personaje y qué respuestas puede dar el jugador**. Los textos están copiados literalmente de los recursos (`datos/dialogos/**`, `datos/debates/**`) y del código de cada nivel (al 5 de diciembre de 2026). Si un texto se cambia en el juego, hay que cambiarlo también aquí.

Cómo leerlo:

- **L** = línea de diálogo, en orden.
- **OPCIÓN** = respuesta que el jugador elige en la caja de diálogo.
- **(bandera)** = dato que el juego guarda al terminar esa línea; algunas banderas abren rutas o desbloquean niveles.
- **[solo pruebas]** = diálogo que existe en el proyecto pero hoy no se usa en el juego.
- **[no usado]** = recurso que no está conectado a nada.

Las respuestas correctas de todos los debates están resumidas en el **Anexo A**.

---

## Nivel 1 — Plaza de Dolores, madrugada del 16 de septiembre de 1810

**Qué pasa.** El estudiante llega a Dolores y encuentra dos forasteros armados —Pancho Villa y su opositor— que se han puesto a batirse a espada junto a la fuente y no dejan pasar al padre Hidalgo. Villa cree estar en plena Revolución, en 1910, y no entiende dónde está. El jugador tiene tres caminos para detener el duelo:

1. **Ruta de la bolsa:** encontrar la bolsa de monedas de plata y dársela a los forasteros (se gasta).
2. **Ruta del debate:** reunir tres pistas con los vecinos (la fecha, la conspiración y que es domingo) y discutir con Villa hasta que entienda que está en otro tiempo.
3. **Ruta de la cubeta:** hacer el encargo del Vecino Asustado (encontrar su gallo y llevar un recado a Doña Clara) para que le dé la cubeta de agua helada, y usarla con los forasteros (la cubeta no se gasta).

Al resolverse, la grieta morada se cierra, Villa y su compañero vuelven a su época y Hidalgo puede llamar al pueblo. Bandera de victoria: `is_hidalgo_saved`. Este nivel no tiene cuenta atrás (el temporizador está desactivado).

### Personajes y dónde están

| Personaje | Dónde | Papel |
|---|---|---|
| Hidalgo | En el centro del duelo, en la plaza | Rehén; habla antes y después del rescate |
| Pancho Villa (DuelistaA) | Plaza, frente al opositor | Interactuar con él abre el debate, la bolsa o la cubeta |
| El opositor (DuelistaB) | Plaza, frente a Villa | Igual que Villa |
| Mateo | Callejón del suroeste | Pista de la bolsa y de la cubeta/campana |
| Ignacio Allende | Ciudadanos | Pista de la fecha |
| Juan Aldama | Ciudadanos | Pista de la conspiración |
| Sacristán | Ciudadanos | Pista de que es domingo |
| Vecino Asustado | Ciudadanos | Encargo del gallo y el recado → cubeta |
| Doña Clara | Ciudadanos | Recibe el recado; pista de la bolsa |
| Don Tomás | Ciudadanos | Comenta a los forasteros |
| Mujer Morada | Ciudadanos | Comenta el «1910» de Villa |
| Campana | Plaza | Solo ambientación: no resuelve el duelo |

### Llegada y duelo

**Viajero** — [solo pruebas]

- L: «Buenos días, viajero. La plaza de Dolores está en calma... por ahora.»
- L: «El cura Hidalgo espera junto al camino. Ve a hablar con él antes de que anochezca.»

**Miguel Hidalgo** — [solo pruebas, `hidalgo_presentacion`]

- L: «¡Bienvenido, viajero del tiempo! El destino de la patria está en juego.»
- L: «Necesito que evites la tragedia en la plaza antes de que sea demasiado tarde.»
- L: «Busca la bolsa de monedas y entrégala a tiempo... ¡rápido!»

**Hidalgo (durante el duelo)** — antes del rescate

- L: «Viajero, esta madrugada debía llamar al pueblo… y estos hombres armados no son de aquí.»
- L: «No me dejan moverme. Habla con ellos, o busca algo que los haga entrar en razón.»

**Hidalgo** — después del rescate

- L: «¡Gracias por ayudarme! Esos hombres regresaron a su tiempo.»
- L: «Que la paz de esta plaza te acompañe, joven viajero.»

### Los ciudadanos

**Mateo** — antes del rescate

- L: «¡Yo vi todo! En el callejón detrás de la casa del suroeste se cayó una bolsa pesada.»
- L: «Y si no quieres buscarla, ¡también puedes agarrar esta cubeta llena de agua helada del pozo o tocar la campana de la parroquia!»

**Mateo** — después del rescate

- L: «¡Lo lograste! La bolsa, el agua o la campana: tres caminos a la paz.»
- L: «Enséñame cómo lo hiciste cuando yo sea grande.»

**Ignacio Allende** — antes del rescate

- L: «Soy el capitán Ignacio Allende, de San Miguel el Grande.»
- L: «Hoy es domingo 16 de septiembre de 1810, y apenas amanece. No hay tiempo que perder.» **(pista_fecha)**

**Ignacio Allende** — después

- L: «Bien hecho. Ahora el padre puede llamar al pueblo.»

**Juan Aldama** — antes del rescate

- L: «Soy Juan Aldama. Vine de San Miguel el Grande con la noticia: la conspiración de Querétaro fue descubierta.»
- L: «Por eso el padre Hidalgo decidió adelantar el levantamiento. ¡Y ahora estos extraños lo detienen!» **(pista_conspiracion)**

**Juan Aldama** — después

- L: «Ya no hay marcha atrás: la conspiración se volvió levantamiento.»

**Sacristán** — antes del rescate

- L: «Cuido la cuerda de la campana de la parroquia.»
- L: «Hoy es domingo: el pueblo vendrá a misa y la plaza se llenará de gente.» **(pista_domingo)**
- L: «Esos forasteros armados hablan de una "revolución" y de trenes. Nadie aquí ha visto un tren.»

**Sacristán** — después

- L: «Los forasteros se fueron. Ahora la campana puede llamar al pueblo, como cuenta la tradición.»
- L: «Que el tañido te acompañe de vuelta a casa.»

**Vecino Asustado** — encargo inicial

- L: «¡Qué bueno que llegas! Unos forasteros armados tienen detenido al padre Hidalgo en la plaza.»
- L: «Yo tengo una cubeta de agua fría que les bajaría el coraje… pero con este susto se me juntó todo.»
- L: «Mi gallo se escapó hacia el rincón del oeste, y debo un recado a Doña Clara. Llévale esta nota, por favor.»
- L: «Tráeme el gallo y entrégale el recado. Entonces te doy la cubeta.»

**Vecino Asustado** — si falta algo

- L: «¿Ya encontraste mi gallo en el rincón del oeste? ¿Y le diste el recado a Doña Clara?»
- L: «Cuando hayas hecho las dos cosas, la cubeta es tuya.»

**Vecino Asustado** — al completar el encargo

- L: «¡Mi gallo! Y Doña Clara ya recibió el recado. ¡Gracias!»
- L: «Toma la cubeta de agua. Úsala con esos forasteros: a ver si así se enfrían los ánimos.»

**Vecino Asustado** — ya con la cubeta, antes del rescate

- L: «Ya tienes la cubeta: úsala con esos forasteros de la plaza.»
- L: «El padre Miguel Hidalgo sigue en medio de ellos. ¡Tienes que ayudarlo!»

**Vecino Asustado** — después del rescate

- L: «¡Lo lograron! El padre Hidalgo salió ileso y los forasteros se fueron.»
- L: «Que siga así: el pueblo necesita paz, no héroes con vendas.»

**Doña Clara** — al recibir el recado

- L: «¿Un recado del vecino? A ver… dice que el gallo se le escapó otra vez. ¡Ese gallo!»
- L: «Dile que ya lo leí. Y ten cuidado con los forasteros de la plaza.»

**Doña Clara** — antes del rescate

- L: «Ese tal Villa dice que no tiene ni un centavo. Vi una bolsa de monedas de plata tirada junto al fuerte.»
- L: «Si alguien se la diera, o si lograran hacerlo entrar en razón, quizá se iría.»

**Doña Clara** — después

- L: «¡Bendito sea! El orgullo cedió al entendimiento y nadie salió herido.»
- L: «Enseñaste a estos muchachos que se dialoga antes de esgrimir.»

**Don Tomás** — antes del rescate

- L: «Esos dos forasteros hablan raro: dicen "mi general" y preguntan por trenes. Ese que llaman Villa no sabe ni en qué año está.»

**Don Tomás** — después

- L: «Nunca vi a dos oficiales bajar las armas tan rápido. ¡Buen trabajo, joven!»
- L: «La plaza vuelve a respirar; hasta el yunque suena más ligero.»

**Mujer Morada** — antes del rescate

- L: «El de sombrero grande jura que viene de 1910. ¡Faltan cien años para eso!»
- L: «Su compañero lo sigue a todas partes y no suelta la carabina.»
- L: «Con buenas razones, o con algo que los sorprenda, quizá entiendan que no son de aquí.»

**Mujer Morada** — después

- L: «Los forasteros desaparecieron como si nunca hubieran estado. ¡Qué cosa tan rara!»
- L: «Al menos el padre está libre.»

### Interactuar con los forasteros

**Villa, si faltan pistas** — `nivel1_villa_sin_pistas`

- L: «¿Cómo que estamos en otro tiempo? ¡Si estamos en plena revolución, en 1910! ¿Quién es este padrecito?»
- L: «No me vengas con cuentos, muchacho. Si quieres convencerme, primero averigua dónde y cuándo estamos.»
- L: «Viajero: pregunta en el pueblo. El capitán Allende, don Juan Aldama y el Sacristán saben lo que pasa hoy.»

**Villa, si el jugador lleva la bolsa** — `nivel1_sorpresa_bolsa` (la bolsa se consume)

- L: «¿Pesos de plata… con la cara del rey? ¡Esto no es dinero de mi tiempo!»
- L: «Algo anda muy mal aquí. Vámonos, compañero: este no es nuestro pleito.»

**Villa, si el jugador lleva la cubeta** — `nivel1_sorpresa_cubeta` (la cubeta se conserva)

- L: «¡Brrr! ¡Agua helada! Ya, ya… se me bajó el coraje.»
- L: «Mi general, esta plaza no es nuestra. Mejor regresamos por donde vinimos.»

**Villa, con las tres pistas** — debate `nivel1_villa`

ROUND 1 — «¿A poco estamos en otro año? A ver, dime qué día es hoy.»

| Opción | Reacción de Villa | ¿Correcta? |
|---|---|---|
| 1. La madrugada del domingo 16 de septiembre de 1810. | «…Eso mismo dijo el capitán Allende. Mmm.» | **Sí** |
| 2. La noche del 15 de septiembre de 1810. | «¿La noche del 15? No: el levantamiento fue en la madrugada del 16. Lo de "la noche del 15" vino después.» | No (retrocede) |
| 3. 1910, el año de su revolución. | «¡Eso digo yo! …Pero aquí nadie ha oído de mí. Algo no cuadra.» | No (retrocede) |

ROUND 2 (clave) — «¡Pero yo estoy aquí, en carne y hueso! ¿Cómo explicas eso?»

| Opción | Reacción | ¿Correcta? |
|---|---|---|
| 1. Lo dice el reloj de la parroquia. | «¿Cuál reloj? La parroquia de Dolores todavía no tiene reloj: se lo pusieron años después.» | No |
| 2. Usted nació en 1878: en 1810 faltan más de 60 años para que exista. | «…Es cierto: yo nací en 1878. Entonces, ¿qué hago yo aquí?» | **Sí** |
| 3. Hidalgo gritará «¡Viva México!», eso prueba la fecha. | «Nadie sabe las palabras exactas del Grito, y "¡Viva México!" se dijo mucho después.» | No |

ROUND 3 — «¿Y por qué tanto alboroto en este pueblo tan tranquilo?»

| Opción | Reacción | ¿Correcta? |
|---|---|---|
| 1. Porque ya ganaron la Independencia y hoy la celebran. | «¿Ganarla? Si apenas va a empezar: la guerra durará años.» | No |
| 2. Porque doña Josefa dio un taconazo y eso es todo lo que se sabe. | «Lo del taconazo es tradición, no un hecho comprobado. Lo cierto es que la conspiración fue denunciada y descubierta.» | No |
| 3. Descubrieron la conspiración de Querétaro y el cura adelantó el levantamiento. | «Así me lo contó don Juan Aldama… Entonces esto apenas empieza.» | **Sí** |

ROUND 4 (clave) — «Bueno, ¿y qué va a gritar el padrecito?»

| Opción | Reacción | ¿Correcta? |
|---|---|---|
| 1. «¡Viva México!», con esas palabras exactas. | «Nadie anotó las palabras exactas, y "¡Viva México!" es de mucho después.» | No |
| 2. No hay texto exacto; las versiones de la época hablan de «¡Viva América!» y «¡Muera el mal gobierno!». | «…Entonces este no es mi tiempo. Mi lugar es 1910: allá me esperan.» | **Sí** |
| 3. Lo gritará aquí en Dolores, con el estandarte de la Virgen de Guadalupe en la mano. | «El estandarte de la Virgen de Guadalupe lo tomaron después, en Atotonilco, no en Dolores.» | No |

Una respuesta correcta avanza; una incorrecta hace retroceder una ronda; dos fallos seguidos reinician el debate («¡Villa se enoja!»). Al ganar, el duelo se detiene y pasa al desenlace.

### Cierre

**Hidalgo** — `nivel1_desenlace`

- L: «¡Gracias, viajero! Esos hombres armados no eran de aquí… ni de este tiempo.»
- L: «Aquel señor decía venir de 1910. Si nació en 1878, como dice, en 1810 todavía faltaban muchos años para que existiera.»
- L: «Dicen que la campana llamó a todos esta madrugada… así lo cuenta la tradición.»
- L: «Es la madrugada del 16 de septiembre de 1810. Debo ir al atrio a hablar con el pueblo. ¡Ve con bien!»

Después: «¡Victoria! Hidalgo está a salvo.» → mapa general.

---

## Nivel 2 — Congreso Constituyente, Ciudad de México, 1857

**Qué pasa.** El estudiante llega al Congreso el día en que debe jurarse la Constitución de 1857. Un oidor de la Real Audiencia —un juez del virreinato, fuera de su tiempo— ha levantado una barricada de mobiliario frente a la mesa de la presidencia y exige «obedecer a Su Majestad». Hay dos maneras de abrir el paso:

1. **Ruta de la barricada:** retirar los cuatro bloques con un **martillo** o una **palanca** (si no hay martillo, se puede fabricar en la mesa del carpintero con `cabeza_de_hierro` + `mango_de_madera`).
2. **Ruta de los documentos:** recoger los ocho papeles del archivo y clasificarlos en dos columnas, «Ley de 1857» (los cinco auténticos) y «Fuera de época» (las tres cédulas falsas); después debatir con el oidor.

Con el paso libre, Gómez Farías jura la Constitución, Comonfort la expide y el oidor se desvanece hacia 1760. Bandera de victoria: `is_juarez_constitution_done`. No hay derrota dura.

### Personajes

| Personaje | Dónde | Papel |
|---|---|---|
| Valentín Gómez Farías | Mesa de la presidencia | Explica el conflicto y jura al final |
| Ignacio Comonfort | Salón | Explica los documentos y su temor a los desórdenes |
| El oidor | Frente a la barricada | Antagonista; debate de tres rondas |
| Diputados | Salón | Sin diálogo; ambientación |

### Guion

**Valentín Gómez Farías** — al llegar (si la ruta no está abierta)

- L: «Joven, esta Constitución reconoce los derechos del hombre. No permitiremos que nadie nos impida jurarla.»
- L: «Un oidor de la Real Audiencia levantó una barricada frente a la mesa y exige "obedecer a Su Majestad".»
- L: «Necesitamos abrir el paso. Consigue un martillo o una palanca en el taller, o desarma su argumento con los documentos del archivo.»

**Ignacio Comonfort**

- L: «Yo también quiero la Constitución… pero me preocupan los desórdenes que puedan venir.»
- L: «Los documentos del archivo prueban lo que somos: una república. Llévalos a las columnas: "Ley de 1857" y "Fuera de época".»

**El oidor** — presentación

- L: «¡Insolentes! Ninguna ley vale sin la sanción de Su Majestad Católica.»
- L: «Si traen papeles de esa Constitución, los espero. Pero cada cédula real que presenten, la defenderé.»

**El oidor** — si el jugador habla sin clasificar los ocho documentos

- L: «¿Vienen a debatir con las manos vacías? Ordenen los documentos del archivo primero.»

**El oidor** — debate `nivel2_oidor`

ROUND 1 — «¿Con qué derecho juran una Constitución sin la sanción del Rey?»

| Opción | Reacción | ¿Correcta? |
|---|---|---|
| 1. El virreinato terminó en 1821: en 1857 México es una república y no hay rey que sancione. | «Exacto: la independencia se consumó en 1821. Ningún monarca gobierna México desde entonces.» | **Sí** |
| 2. Con el derecho que nos da la fuerza de las armas. | «La fuerza no funda una ley; la Constitución se apoya en la soberanía del pueblo.» | No |
| 3. Esperaremos a que el Rey autorice la Constitución. | «El Rey no tiene autoridad en México desde 1821.» | No |

ROUND 2 (clave) — «Esas cédulas de 1760 todavía rigen: toda ley necesita el sello real.»

| Opción | Reacción | ¿Correcta? |
|---|---|---|
| 1. Las cédulas virreinales caducaron con el imperio; hoy manda la Constitución. | «Correcto: el orden virreinal terminó con la independencia. Las cédulas de 1760 no son ley vigente.» | **Sí** |
| 2. Las cédulas se mantienen hasta que el Rey diga lo contrario. | «No: no hay Rey que diga nada en México desde 1821.» | No |
| 3. Da igual: el Congreso puede legislar sin fundamento. | «No es indiferente: la ley se funda en la soberanía del pueblo, no en la fuerza.» | No |

ROUND 3 — «¿Y si el pueblo se equivoca al darse esa Constitución?»

| Opción | Reacción | ¿Correcta? |
|---|---|---|
| 1. El pueblo es soberano y puede reformar su Constitución por los cauces que ella misma fija. | «Eso dice el artículo 39: la soberanía reside en el pueblo, y el artículo 127 dice cómo reformar la Constitución.» | **Sí** |
| 2. Por eso conviene que un monarca ilustrado decida por él. | «Eso es precisamente lo que la Constitución de 1857 vino a terminar.» | No |
| 3. El pueblo nunca se equivoca: no hace falta reformar nada. | «La Constitución sí prevé reformas; la soberanía no significa infalibilidad.» | No |

Dos fallos seguidos reinician el debate y el oidor «recupera» un documento.

### Cierre

**El Congreso** — jura

- L: «"En el nombre de Dios y con la autoridad del pueblo mexicano…": así empieza la Constitución de 1857, que hoy queda jurada.»
- L: «Gómez Farías firma. Comonfort la expide. El oidor, sin cédulas que lo sostengan, se desvanece hacia 1760.»
- L: «El Viajero lleva un ejemplar a Oaxaca. Años después, Juárez escribirá en sus Apuntes: "me apresuré a ponerla en práctica".»

Mensajes de sistema: «El paso quedó libre: Gómez Farías llega a la mesa», «Documento clasificado (n/total)», «Necesitas un martillo o una palanca», «Ese documento no va en esa columna», «Selecciona un documento en el maletín».

Diálogos que el guion pedía conectar y ya quedaron conectados (5-dic-2026): `gomez_listo` («¡El paso está libre! Diputados, tomemos la mesa: hoy jura la Constitución.») se lanza al caer los cuatro bloques de la barricada, y `objeto_incorrecto` («Eso no abre la barricada, joven. Prueba con un martillo, una palanca o con los documentos del archivo.») al intentar quitar un bloque sin herramienta.

---

## Nivel 3 — Alhóndiga de Granaditas, Guanajuato, 28 de septiembre de 1810

**Qué pasa.** Los insurgentes están a las puertas de la Alhóndiga y el Pípila se ofrece a quemar la puerta con una tea, pero necesita cubrirse la espalda. Un saboteador anacrónico (casco y extintor) apaga los fuegos y bloquea el paso. El jugador debe reunir tres materiales —**losa de piedra**, **brea** y **tea encendida**— y entregárselos al Pípila; después lo escolta por la cuesta cubriendo dos zonas de fuego: con la **trinchera** (pala) la del oeste y frenando al **saboteador** (cubeta) la del este. Si el Pípila sube con las dos zonas cubiertas, gana; si recibe demasiado daño o se le entrega un objeto incorrecto, pierde. Bandera de victoria: `is_pipila_saved`. Aquí sí hay cuenta atrás (240 s).

Cómo se consigue cada cosa:

- **Losa:** en la cantera, si se lleva la **palanca**; sin palanca, el **barretero** la entrega gratis.
- **Brea:** en el barril de la tienda (el tendero lo indica).
- **Tea encendida:** recoger la **tea** y llevarla al **fogón** con la tea seleccionada en el maletín.
- **Cubeta:** la da el **aguador** (sirve para frenar al saboteador).
- **Pala:** sirve para abrir la trinchera y cubrir la zona oeste.

### Personajes

| Personaje | Dónde | Papel |
|---|---|---|
| El Pípila | Al pie de la cuesta | Recibe los materiales y sube |
| Miguel Hidalgo | Cerca del inicio | Contexto histórico |
| El barretero | Cantera | Da la losa si no hay palanca |
| El tendero | Tienda | Indica dónde está la brea y la tea |
| El aguador | Cerca del pozo | Da la cubeta |
| El saboteador | Zona este | Antagonista; se frena con la cubeta |

### Guion

**Miguel Hidalgo** — contexto

- L: «La Alhóndiga es un granero, no un fuerte. Pero Riaño se encerró ahí con los españoles de la ciudad para resistir.»
- L: «Le escribí a Riaño: que los españoles reunidos ahí se rindan como prisioneros o se declaren enemigos. Si no aceptan, habrá que entrar.»

**El Pípila** — presentación

- L: «Dicen que soy barretero y que la puerta no aguantará… si me cubren la espalda.»
- L: «Tráeme una losa para la espalda, brea para la puerta y una tea encendida.»
- L: «Cubre la cuesta mientras subo: la trinchera y el agua sirven; el saboteador, no.»

**El Pípila** — si falta algún material

- L: «Todavía no tengo lo que necesito: losa, brea y tea encendida.»

**El Pípila** — al recibir los tres materiales

- L: «Con esto me cubro. ¡Quédate atrás y cúbreme la espalda!»

**El barretero** — si no hay palanca

- L: «¿Sin palanca? Yo te ayudo con la losa; conozco la cantera mejor que nadie.»

**El tendero**

- L: «La brea está en el barril. Y si buscas la tea, ya sabes: el fuego está en el fogón.»

**El aguador**

- L: «Lleva esta cubeta al pozo y llénala. Con agua se apagan las chispas del saboteador.»

**El saboteador** — al frenarlo con la cubeta

- L: «¡Ni un paso más! Esta puerta no se quema en esta guerra.»
- L: «Con mi extintor apago sus teas y bloqueo al barretero.»

### Derrotas

**El Pípila** — si se le entrega un objeto incorrecto (cubeta, pala o palanca seleccionadas)

- L: «¡El agua no protege de las balas! Necesito una losa en la espalda.»

**El narrador** — si el Pípila cae

- L: «La tradición cuenta que el Pípila usó una losa sobre la espalda para llegar a la puerta… y que no lo logró sin ella.»

**El narrador** — si se acaba el tiempo

- L: «El asalto se prolongó demasiado. La Alhóndiga siguió cerrada y la ciudad pagó el precio.»

Mensajes de sistema: «Necesitas una palanca; o pídele ayuda al barretero», «Selecciona la tea en el maletín y vuelve al fogón», «Enciendes la tea en el fogón», «Sin pala no puedes abrir la trinchera», «Abres la trinchera: el fuego del oeste queda cubierto», «Frenas al saboteador: el fuego del este queda cubierto», «El Pípila sube: cubre la cuesta».

### Cierre

**El narrador** — victoria

- L: «La puerta arde y los insurgentes entran. El saboteador regresa a su guerra.»
- L: «Guanajuato cae ese día; después vendrán el saqueo y las represalias, que la historia no oculta.»

Este nivel no tiene opciones de diálogo: todo se resuelve con objetos y acciones.

---

## Nivel 4 — Nacozari, Sonora, 7 de noviembre de 1907

**Qué pasa.** El jugador llega al patio de Nacozari con el tren de dinamita ya ardiendo. La caldera sube sola; debe accionar la palanca de desvío, romper los obstáculos de la vía alterna y llevar el tren hasta El Seis con la presión por debajo de 100. **No hay temporizador**: la presión de la caldera es el reloj. Bandera de victoria: `is_nacozari_saved`.

**Controles.** WASD/flechas para moverse · E para interactuar (palanca, obstáculos y válvulas) · I maletín · Esc pausa. El HUD muestra la presión (`n / 100`) y los tres tramos: PATIO · ZONA URBANA · EL SEIS.

**Personajes (nuevos en este nivel).**

**Jesús García** — en el patio, junto al tren.

- L: «¡Viajero! El vagón de dinamita se ha incendiado y la caldera sube sola.»
- L: «Si la presión llega a 100, el pueblo vuela. Abre las válvulas con E para soltar vapor.»
- L: «La palanca cambia el tren a la vía alterna; rompe las cajas con E antes de que llegue.»
- L: «Cuando cruce El Seis con la caldera por debajo de 100, Nacozari estará a salvo.»

**Fogonero Romero** — en el patio, al oeste del jugador.

- L: «Soy Romero, el fogonero. La vía principal está bloqueada.»
- L: «Acciona la palanca con E para desviar el tren y despeja la vía alterna.»
- L: «Cada válvula que abras baja la presión. No dejes que llegue a 100.»

**Victoria** — «¡NACOZARI ESTÁ A SALVO!»

- L: «El tren cruzó el límite del pueblo.»
- L: «José Romero pudo saltar antes de la explosión.»

**Derrota en la zona urbana** — «¡LA CALDERA REVENTÓ!»

- L: «La presión llegó al límite dentro de la zona urbana.»

**Derrota antes de El Seis** — «¡NO SE ALCANZÓ EL SEIS!»

- L: «El tren salió del caserío, pero la presión no se estabilizó antes de El Seis.»

Botones de derrota: REINTENTAR / VOLVER AL MAPA.

**Espacio para la animación explicativa.** La escena trae el nodo `ExplicacionNivel` con un `AnimationPlayer` y un `Sprite2D` vacíos para montar ahí la animación de «cómo ganar el nivel» sin tocar la lógica.

## Nivel 5 — La Plaza de la Convergencia (cierre)

**Qué pasa.** En una plaza nocturna fracturada chocan las cuatro épocas que el jugador salvó. Los fuegos dañan la plaza (barra de salud de 100): la **cubeta** apaga un fuego y tiene 3 cargas (se recarga en la fuente), la **pala** contiene la propagación, el **martillo** repara las barricadas, y los **aliados** de cada nivel aparecen sólo si su bandera está puesta. En las esquinas hay tres reliquias con un mini-puzle de repaso; al resolver las tres y llevarlas a la fuente-portal, la plaza se cierra y el juego termina con los créditos. Bandera de victoria: `juego_terminado`.

### Guion

**El narrador** — introducción

- L: «La Plaza de la Convergencia: aquí chocan las cuatro épocas que salvaste.»
- L: «Los fuegos dañan la plaza. La cubeta los apaga, la pala los contiene y el martillo repara las barricadas.»
- L: «Resuelve las tres reliquias de las esquinas y llévalas a la fuente-portal.»

**La fuente-portal** — si faltan reliquias

- L: «La fuente necesita las tres reliquias para abrir el regreso.»

**El narrador** — derrota

- L: «Los fuegos consumieron la plaza.»
- L: «Recuerda: la cubeta apaga (y se llena en la fuente), la pala contiene y el martillo repara. Las reliquias que ya tienes se quedan contigo.»

**El narrador** — gran cierre

- L: «Las tres reliquias encajan en la fuente y la plaza se queda en silencio.»
- L: «Cada héroe regresa a su época, y cada intruso a la suya.»
- L: «La historia vuelve a su lugar. Gracias por salvarla.»

### Aliados (sólo aparecen con su bandera)

**Miguel Hidalgo** — si `is_hidalgo_saved`

- L: «Llamaré a los vecinos: en este cuadrante el fuego se propagará más despacio.»

**Benito Juárez** — si `is_juarez_constitution_done`

- L: «Mientras haya ley habrá orden: las barricadas se irán reparando solas.»

**El Pípila** — si `is_pipila_saved`

- L: «Traigo mi losa: el primer fuego que aparezca no le hará daño a la plaza.»

**Jesús García** — si `is_nacozari_saved`

- L: «Conozco el fuego de cerca: lo voy a retrasar para que tengas más tiempo.»

### Reliquias: mini-puzles de repaso

Cada reliquia hace cuatro preguntas; las respuestas correctas están marcadas. El jugador puede fallar y reintentar.

**Reliquia de la Independencia**

1. «Ordena los sucesos. ¿Qué pasó primero?»
   - **Correcta:** Se descubrió la conspiración de Querétaro. («Sí: la denunciaron el 9 y 10 de septiembre de 1810, y por eso se adelantó el levantamiento.»)
   - El Grito de Dolores. («Todavía no: el Grito se adelantó porque antes descubrieron la conspiración.»)
   - La toma de la Alhóndiga de Granaditas. («Eso fue después, el 28 de septiembre de 1810.»)
2. «¿Y qué siguió?»
   - **Correcta:** El Grito de Dolores, la madrugada del 16 de septiembre de 1810. («Correcto: el levantamiento empezó en Dolores la madrugada del 16 de septiembre.»)
   - La toma de la Alhóndiga de Granaditas. («Falta un paso antes: el Grito.»)
   - La captura de Hidalgo. («Eso fue hasta 1811.»)
3. (clave) «Después del Grito, ¿qué vino?»
   - **Correcta:** La toma de la Alhóndiga de Granaditas, el 28 de septiembre. («Así es: los insurgentes tomaron Guanajuato doce días después del Grito.»)
   - La captura de Hidalgo. («Todavía no: la captura fue hasta marzo de 1811.»)
   - La conspiración de Querétaro. («La conspiración fue antes del Grito.»)
4. «¿Con qué termina esta primera etapa?»
   - **Correcta:** Con la captura de Hidalgo, Allende, Aldama y Jiménez en Acatita de Baján, en marzo de 1811. («Correcto: los aprehendieron en Acatita de Baján, Coahuila, en marzo de 1811.»)
   - Con la Constitución de 1857. («Eso es otra época: la Reforma, más de 40 años después.»)
   - Con el Grito de Dolores. («No: el Grito fue el principio, no el final.»)

**Reliquia de la Reforma**

1. «¿De qué trata el artículo 1.º de la Constitución de 1857?»
   - **Correcta:** De los derechos del hombre, base de las instituciones sociales. («Correcto: los derechos del hombre son la base y el objeto de las instituciones.»)
   - De la libertad de imprenta. («Ése es el artículo 7.º.»)
   - De la forma de gobierno. («Ése es el artículo 40.»)
2. «¿Y el artículo 7.º?»
   - **Correcta:** De la libertad de escribir y publicar. («Correcto: declara inviolable la libertad de escribir y publicar.»)
   - De los tribunales especiales. («Ése es el artículo 13.»)
   - De la soberanía del pueblo. («Ése es el artículo 39.»)
3. (clave) «¿Qué dice el artículo 13?»
   - **Correcta:** Que nadie puede ser juzgado por leyes privativas ni por tribunales especiales. («Correcto: la ley tiene que ser igual para todos.»)
   - Que la soberanía reside en el pueblo. («Ése es el artículo 39.»)
   - Que hay libertad de imprenta. («Ése es el artículo 7.º.»)
4. «¿Y el artículo 39?»
   - **Correcta:** Que la soberanía nacional reside esencial y originariamente en el pueblo. («Correcto: todo poder público viene del pueblo.»)
   - Que México es un imperio. («No: el artículo 40 dice que México es una república.»)
   - Que toda ley necesita el sello del rey. («Ése era el argumento del oidor: en 1857 ya no hay rey.»)

**Reliquia de las anomalías**

1. «Pancho Villa apareció en Dolores en 1810. ¿A qué época pertenece?»
   - **Correcta:** A la Revolución, que empezó en 1910: él nació en 1878. («Correcto: regresa a la Revolución.»)
   - A la Independencia, en 1810. («No: en 1810 Villa todavía no había nacido.»)
   - A la Reforma, en 1857. («No: en 1857 Villa todavía no había nacido.»)
2. «El oidor con cédulas reales llegó al Congreso de 1857. ¿De dónde viene?»
   - **Correcta:** Del virreinato, que terminó con la independencia en 1821. («Correcto: en 1857 ya no había rey que sancionara las leyes.»)
   - De la Revolución. («No: los oidores eran jueces del virreinato.»)
   - De Nacozari. («No: los oidores eran jueces del virreinato.»)
3. (clave) «Jesús García alejó del pueblo un tren cargado de dinamita. ¿Dónde y cuándo?»
   - **Correcta:** En Nacozari, Sonora, en 1907. («Correcto: Nacozari, Sonora, 1907.»)
   - En Guanajuato, en 1810. («No: Guanajuato fue el Nivel 3, en 1810.»)
   - En la Ciudad de México, en 1857. («No: en 1857 fue la jura de la Constitución.»)
4. «El saboteador de Granaditas traía casco y extintor. ¿Eran de 1810?»
   - **Correcta:** No: son de otra época; por eso era una anomalía. («Correcto: regresó a su guerra.»)
   - Sí, eran comunes en 1810. («No: nadie en Guanajuato tenía un extintor en 1810.»)
   - Sí, los usaba el Pípila. («No: la tradición del Pípila habla de una losa y una tea, no de un extintor.»)

Al resolver las tres, la fuente-portal abre el regreso y el juego pasa a la pantalla de créditos.

---

## Anexo A — Respuestas correctas (chuleta)

| Debate | Ronda 1 | Ronda 2 (clave) | Ronda 3 | Ronda 4 (clave) |
|---|---|---|---|---|
| Villa (N1) | La madrugada del domingo 16 de septiembre de 1810 | Nació en 1878: en 1810 faltan más de 60 años | Descubrieron la conspiración de Querétaro y el cura adelantó el levantamiento | No hay texto exacto; «¡Viva América!» y «¡Muera el mal gobierno!» |
| Oidor (N2) | El virreinato terminó en 1821; en 1857 es una república | Las cédulas virreinales caducaron con el imperio | El pueblo es soberano y puede reformar la Constitución | — |
| Reliquia Independencia | La conspiración de Querétaro | El Grito de Dolores | La toma de la Alhóndiga, 28 de septiembre | La captura en Acatita de Baján, marzo de 1811 |
| Reliquia Reforma | Artículo 1.º: derechos del hombre | Artículo 7.º: libertad de escribir y publicar | Artículo 13: nadie juzgado por leyes privativas ni tribunales especiales | Artículo 39: la soberanía reside en el pueblo |
| Reliquia Anomalías | Villa: Revolución, 1910 (nació en 1878) | El oidor: virreinato, hasta 1821 | Jesús García: Nacozari, Sonora, 1907 | El saboteador: casco y extintor no eran de 1810 |

## Anexo B — Banderas y desbloqueos

| Bandera | Se pone en | Desbloquea |
|---|---|---|
| `is_hidalgo_saved` | Victoria del Nivel 1 | Nivel 2 en el mapa; aliado Hidalgo en el N5 |
| `is_juarez_constitution_done` | Victoria del Nivel 2 | Nivel 3 en el mapa; aliado Juárez |
| `is_pipila_saved` | Victoria del Nivel 3 | Nivel 4 en el mapa; aliado Pípila |
| `is_nacozari_saved` | Victoria del Nivel 4 | Nivel 5 en el mapa; aliado Jesús García |
| `juego_terminado` | Victoria del Nivel 5 | Créditos |
| `pista_fecha`, `pista_conspiracion`, `pista_domingo` | Nivel 1 (Allende, Aldama, Sacristán) | Abren el debate con Villa |
| `met_hidalgo`, `consejo_bolsa`, `consejo_mapa`, `consejo_discurso` | Diálogo de consejo (solo pruebas) | — |

## Anexo C — Diálogos sin usar

- `testigo_antes_del_rescate` y `testigo_despues_del_rescate`: el personaje «Testigo» ya no está en la escena del Nivel 1.
- `hidalgo_nivel1_opciones`, `hidalgo_presentacion` y `viajero_plaza`: sólo los usan las pruebas de diálogo; el Nivel 1 actual no los dispara.
