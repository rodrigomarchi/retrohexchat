# RetroHexChat — Spanish Rooms — `es`

Twelve channels, fourteen bots, twenty-five verified feeds. Documentation in
English for the operator; everything a user reads is in Spanish.

Spanish is the only language here that gets twelve rooms instead of ten, and the
reason is geography rather than size: `#noticias` and `#latinoamerica` carry
different newsrooms because a reader in Buenos Aires and a reader in Madrid do
not share a front page. Both feed into `#hispano`, which is the room where the
conversation actually happens.

## Prerequisite

Run [`en.md`](en.md) first. Paste the block below into the Admin Console in one
shot, logged in as an admin who has `/identify`-ed.

## Full script

```
# ══════════════════════════════════════════════════════════
#  RetroHexChat — Instalación es
#  12 canales · 14 bots · feeds verificados uno por uno
# ══════════════════════════════════════════════════════════

# ── 1. Canales ───────────────────────────────────────────

/join #hispano
/cs register
/cs language es
/cs category social
/topic Sala en español — de Madrid a Montevideo. Pasa, siéntate, aquí se charla.
/mode +tn

/join #noticias
/cs register
/cs language es
/cs category news
/topic Noticias de España — 20minutos, elDiario.es y El Mundo, directo del feed. !Elena fuentes para la lista.
/mode +tn

/join #latinoamerica
/cs register
/cs language es
/cs category news
/topic Latinoamérica — Clarín, La Nación e Infobae. La portada de allá, que no es la de aquí.
/mode +tn

/join #internacional
/cs register
/cs language es
/cs category news
/topic Internacional — BBC Mundo, ABC, El Confidencial y La Vanguardia. El mundo, en español.
/mode +tn

/join #tecno
/cs register
/cs language es
/cs category tech
/topic Tecnología — Xataka, Genbeta, Hipertextual, Microsiervos y Applesfera. !Nacho fuentes para la lista.
/mode +tn

/join #videojuegos
/cs register
/cs language es
/cs category news
/topic Videojuegos — Vida Extra en el cable. Para jugar de verdad, abre el menú Games: 18 clásicos en el navegador.
/mode +tn

/join #deportes
/cs register
/cs language es
/cs category sports
/topic Deportes — Marca y Mundo Deportivo. Liga, fichajes y la discusión de siempre.
/mode +tn

/join #cine
/cs register
/cs language es
/cs category culture
/topic Cine y series — Espinof en el cable. Estrenos, temporadas y spoilers avisados.
/mode +tn

/join #divulgacion
/cs register
/cs language es
/cs category science
/topic Divulgación — Muy Interesante. Preguntas tontas no hay; hay preguntas sin hacer.
/mode +tn

/join #cocina
/cs register
/cs language es
/cs category life
/topic Cocina — Directo al Paladar. Recetas, técnica y discusiones sobre la tortilla.
/mode +tn

/join #motor
/cs register
/cs language es
/cs category life
/topic Motor — Motorpasión. Coches, motos y opiniones de quien va en metro.
/mode +tn

/join #mercados
/cs register
/cs language es
/cs category money
/topic Mercados — Expansión en el cable. Un titular no es una recomendación.
/mode +tn

# ══════════════════════════════════════════════════════════
#  2. Cerbero — moderación, todos los canales
# ══════════════════════════════════════════════════════════
# Cada idioma trae su moderador: un aviso que nadie entiende no es un aviso.
# Callado al entrar y al salir — está en las doce salas, y un portero que
# saluda dos veces parece un fallo, no un personaje.
/bot create Cerbero Jefe de seguridad y paz en las salas
/bot set Cerbero language es
/bot set Cerbero prefix !
/bot set Cerbero cooldown 1000
/bot set Cerbero mod_action warn
/bot set Cerbero mod_spam 5
/bot set Cerbero mod_flood 8
/bot set Cerbero mod_warn \c04\b[Cerbero]\o Tranquilo, {nickname}. \c05Con respeto\o se está mejor, y yo tengo tres cabezas para recordarlo.
/bot set Cerbero greeting none
/bot set Cerbero farewell none
/bot set Cerbero mention_response \c04\b[Cerbero]\o Estoy mirando. \c05Siempre mirando\o. Pórtate bien y nos llevaremos de maravilla.

/bot addcmd Cerbero reglas \c04\b[Cerbero]\o Versión corta: \c05no seas idiota\o. Versión larga: no hay versión larga.
/bot addcmd Cerbero denuncia \c04\b[Cerbero]\o ¿Has visto algo raro? \c05Avisa a un admin\o. Yo llevo lo automático, las personas llevan el resto.

/bot join Cerbero #hispano
/bot join Cerbero #noticias
/bot join Cerbero #latinoamerica
/bot join Cerbero #internacional
/bot join Cerbero #tecno
/bot join Cerbero #videojuegos
/bot join Cerbero #deportes
/bot join Cerbero #cine
/bot join Cerbero #divulgacion
/bot join Cerbero #cocina
/bot join Cerbero #motor
/bot join Cerbero #mercados

# ══════════════════════════════════════════════════════════
#  3. Lucia — anfitriona de #hispano
# ══════════════════════════════════════════════════════════
# Bienvenida por notice privado: el recién llegado se orienta dentro de la sala
# sin llenar el historial de los demás.
/bot create Lucia Anfitriona de la sala en espanol
/bot set Lucia language es
/bot set Lucia prefix !
/bot set Lucia cooldown 1000
/bot set Lucia dice_default 1d20
/bot set Lucia greeting \c03\b[Lucia]\o ¡Hola, {nickname}! Soy Lucia. \c02Prueba !salas\o, !buenosdias o !ingles. Estás en tu casa.
/bot set Lucia greeting_delivery private_notice
/bot set Lucia greeter_repeat_window 43200
/bot set Lucia public_greeting \c03\b[Lucia]\o \b{nickname}\o acaba de entrar. Ponte cómodo.
/bot set Lucia onboarding_1 \c14\b[{botname}]\o \c10/join #hispano\o entra en una sala · \c10/msg nick\o habla en privado · \c10/nick nombre\o cambia el tuyo.
/bot set Lucia onboarding_2 \c14\b[{botname}]\o \c10/part\o sale de una sala · \c10/help\o lista todos los comandos.
/bot set Lucia farewell none
/bot set Lucia mention_response \c03\b[Lucia]\o ¿Me llamabas? Aquí estoy. \c02Prueba !salas\o.

/bot addcmd Lucia salas \c03\b[Lucia]\o #hispano #noticias #latinoamerica #internacional #tecno #videojuegos #deportes #cine #divulgacion #cocina #motor #mercados — \c02doce salas en español\o, y en todas pasa algo.
/bot addcmd Lucia buenosdias \c03\b[Lucia]\o \c02Buenos días\o, {nickname}. Café hecho, teclado limpio, el día empieza.
/bot addcmd Lucia ingles \c03\b[Lucia]\o También hay salas en inglés, {nickname}: \c02#lobby, #tech, #news\o y más. El idioma se cambia en la barra de herramientas.
/bot addcmd Lucia acentos \c03\b[Lucia]\o Los nombres de sala van sin acento ni ñ, {nickname} — \c02el cliente solo enlaza los que son ASCII\o. Dentro de la sala escribe como quieras.

/bot join Lucia #hispano

# ══════════════════════════════════════════════════════════
#  4. Bots de feed — uno por canal
# ══════════════════════════════════════════════════════════
# Cada dirección de aquí abajo se descargó con el fetcher de producción y la
# leyó el parser de la aplicación antes de escribirse. El primer sondeo publica
# la página que recibe y la registra; a partir de ahí solo sale lo nuevo.
#
# Una primera lectura llega por lotes, no de golpe: la protección de flood vive
# en la sesión de cada lector y auto-ignora a quien la supera. No se descarta
# nada — un feed con cola vuelve en menos de un minuto a por el resto.

# ── Paco — #hispano ──────────────────────────────────────
# Sin saludo: a los recién llegados los recibe Lucia.
/bot create Paco Reportero de guardia
/bot set Paco language es
/bot set Paco prefix !
/bot set Paco cooldown 1000
/bot set Paco rss_interval 20
/bot set Paco greeting none
/bot set Paco farewell none
/bot set Paco mention_response \c03\b[Paco]\o Leo El País y RTVE. \c02!fuentes\o lista los feeds.
/bot addcmd Paco fuentes \c03\b[Paco]\o El País y RTVE, revisados \c02cada veinte minutos\o.
/bot join Paco #hispano
/bot rss add Paco https://feeds.elpais.com/mrss-s/pages/ep/site/elpais.com/portada #hispano
/bot rss add Paco https://api2.rtve.es/rss/temas_noticias.xml #hispano

# ── Elena — #noticias ────────────────────────────────────
/bot create Elena Editora de la mesa nacional
/bot set Elena language es
/bot set Elena prefix !
/bot set Elena cooldown 1000
/bot set Elena rss_interval 20
/bot set Elena greeting \c02\b[Elena]\o Bienvenido a #noticias, {nickname}. \c14Los titulares llegan solos\o — !fuentes dice de dónde.
/bot set Elena greeting_delivery private_notice
/bot set Elena greeter_repeat_window 43200
/bot set Elena public_greeting \c02\b[Elena]\o \b{nickname}\o llega a la redacción.
/bot set Elena onboarding_1 \c14\b[{botname}]\o \c10/join #hispano\o entra en una sala · \c10/msg nick\o habla en privado · \c10/nick nombre\o cambia el tuyo.
/bot set Elena onboarding_2 \c14\b[{botname}]\o \c10/part\o sale de una sala · \c10/help\o lista todos los comandos.
/bot set Elena farewell none
/bot set Elena mention_response \c02\b[Elena]\o Publico lo que manda el feed. \c14!fuentes\o para la lista, !primera para lo demás.
/bot addcmd Elena fuentes \c02\b[Elena]\o 20minutos, elDiario.es y El Mundo, revisados \c14cada veinte minutos\o.
/bot addcmd Elena primera \c02\b[Elena]\o La primera descarga de un feed publica la página actual y la registra. Después \c14solo sale lo nuevo\o.
/bot join Elena #noticias
/bot rss add Elena https://www.20minutos.es/rss/ #noticias
/bot rss add Elena https://www.eldiario.es/rss/ #noticias
/bot rss add Elena https://e00-elmundo.uecdn.es/elmundo/rss/portada.xml #noticias

# ── Diego — #latinoamerica ───────────────────────────────
/bot create Diego Corresponsal del cono sur
/bot set Diego language es
/bot set Diego prefix !
/bot set Diego cooldown 1000
/bot set Diego rss_interval 20
/bot set Diego greeting \c07\b[Diego]\o Bienvenido, {nickname}. \c11Clarín, La Nación e Infobae\o caen acá solos. !fuentes para la lista.
/bot set Diego greeting_delivery private_notice
/bot set Diego greeter_repeat_window 43200
/bot set Diego public_greeting \c07\b[Diego]\o \b{nickname}\o se suma. Bienvenido.
/bot set Diego onboarding_1 \c14\b[{botname}]\o \c10/join #hispano\o entra en una sala · \c10/msg nick\o habla en privado · \c10/nick nombre\o cambia el tuyo.
/bot set Diego onboarding_2 \c14\b[{botname}]\o \c10/part\o sale de una sala · \c10/help\o lista todos los comandos.
/bot set Diego farewell none
/bot set Diego mention_response \c07\b[Diego]\o Tres diarios del otro lado del charco. \c11!fuentes\o los lista.
/bot addcmd Diego fuentes \c07\b[Diego]\o Clarín, La Nación e Infobae, revisados \c11cada veinte minutos\o.
/bot join Diego #latinoamerica
/bot rss add Diego https://www.clarin.com/rss/lo-ultimo/ #latinoamerica
/bot rss add Diego https://www.lanacion.com.ar/arcio/rss/ #latinoamerica
/bot rss add Diego https://www.infobae.com/arc/outboundfeeds/rss/?outputType=xml #latinoamerica

# ── Marisol — #internacional ─────────────────────────────
/bot create Marisol Jefa de la mesa internacional
/bot set Marisol language es
/bot set Marisol prefix !
/bot set Marisol cooldown 1000
/bot set Marisol rss_interval 30
/bot set Marisol greeting \c10\b[Marisol]\o Hola, {nickname}. \c06BBC Mundo, ABC, El Confidencial y La Vanguardia\o en el cable. !fuentes para la lista.
/bot set Marisol greeting_delivery private_notice
/bot set Marisol greeter_repeat_window 43200
/bot set Marisol public_greeting \c10\b[Marisol]\o \b{nickname}\o entra al cable.
/bot set Marisol onboarding_1 \c14\b[{botname}]\o \c10/join #hispano\o entra en una sala · \c10/msg nick\o habla en privado · \c10/nick nombre\o cambia el tuyo.
/bot set Marisol onboarding_2 \c14\b[{botname}]\o \c10/part\o sale de una sala · \c10/help\o lista todos los comandos.
/bot set Marisol farewell none
/bot set Marisol mention_response \c10\b[Marisol]\o El mundo, en español. \c06!fuentes\o lista los cuatro feeds.
/bot addcmd Marisol fuentes \c10\b[Marisol]\o BBC Mundo, ABC, El Confidencial y La Vanguardia, revisados \c06cada media hora\o.
/bot join Marisol #internacional
/bot rss add Marisol https://www.bbc.com/mundo/index.xml #internacional
/bot rss add Marisol https://www.abc.es/rss/2.0/portada/ #internacional
/bot rss add Marisol https://rss.elconfidencial.com/espana/ #internacional
/bot rss add Marisol https://www.lavanguardia.com/rss/home.xml #internacional

# ── Nacho — #tecno ───────────────────────────────────────
# Cinco feeds es el máximo por bot; este llega justo al tope.
/bot create Nacho Cacharreador profesional
/bot set Nacho language es
/bot set Nacho prefix !
/bot set Nacho cooldown 1000
/bot set Nacho rss_interval 30
/bot set Nacho rss_max_feeds 5
/bot set Nacho greeting \c12\b[Nacho]\o ¡Hola, {nickname}! \c10Cinco feeds de tecnología\o caen aquí solos. !fuentes para la lista, !soporte antes de preguntar.
/bot set Nacho greeting_delivery private_notice
/bot set Nacho greeter_repeat_window 43200
/bot set Nacho public_greeting \c12\b[Nacho]\o \b{nickname}\o apareció por aquí.
/bot set Nacho onboarding_1 \c14\b[{botname}]\o \c10/join #hispano\o entra en una sala · \c10/msg nick\o habla en privado · \c10/nick nombre\o cambia el tuyo.
/bot set Nacho onboarding_2 \c14\b[{botname}]\o \c10/part\o sale de una sala · \c10/help\o lista todos los comandos.
/bot set Nacho farewell none
/bot set Nacho mention_response \c12\b[Nacho]\o Xataka, Genbeta, Hipertextual, Microsiervos y Applesfera. \c10!fuentes\o los lista.
/bot addcmd Nacho fuentes \c12\b[Nacho]\o Xataka, Genbeta, Hipertextual, Microsiervos y Applesfera, revisados \c10cada media hora\o.
/bot addcmd Nacho soporte \c12\b[Nacho]\o El soporte de un proyecto está en el proyecto, {nickname} — quien contesta bien es quien lo mantiene. \c10Esto es la barra\o.
/bot join Nacho #tecno
/bot rss add Nacho https://www.xataka.com/index.xml #tecno
/bot rss add Nacho https://www.genbeta.com/index.xml #tecno
/bot rss add Nacho https://hipertextual.com/feed #tecno
/bot rss add Nacho https://www.microsiervos.com/index.xml #tecno
/bot rss add Nacho https://www.applesfera.com/index.xml #tecno

# ── Rocio — #videojuegos ─────────────────────────────────
/bot create Rocio Operadora del salon recreativo
/bot set Rocio language es
/bot set Rocio prefix !
/bot set Rocio cooldown 1000
/bot set Rocio rss_interval 45
/bot set Rocio greeting \c13\b[Rocio]\o ¡Dentro, {nickname}! \c06Vida Extra\o en el cable, y el menú Games abre 18 clásicos en el navegador. !fuentes, !jugar.
/bot set Rocio greeting_delivery private_notice
/bot set Rocio greeter_repeat_window 43200
/bot set Rocio public_greeting \c13\b[Rocio]\o \b{nickname}\o entra a jugar.
/bot set Rocio onboarding_1 \c14\b[{botname}]\o \c10/join #hispano\o entra en una sala · \c10/msg nick\o habla en privado · \c10/nick nombre\o cambia el tuyo.
/bot set Rocio onboarding_2 \c14\b[{botname}]\o \c10/part\o sale de una sala · \c10/help\o lista todos los comandos.
/bot set Rocio farewell none
/bot set Rocio mention_response \c13\b[Rocio]\o Noticias de juegos las traigo yo. \c06!jugar\o explica cómo se juega aquí mismo.
/bot addcmd Rocio fuentes \c13\b[Rocio]\o Vida Extra, revisado \c06cada 45 minutos\o.
/bot addcmd Rocio jugar \c13\b[Rocio]\o Abre el menú \c06Games\o de la barra superior, {nickname}: DOOM, Quake, Wolfenstein y seis aventuras ScummVM, todo en el navegador.
/bot join Rocio #videojuegos
/bot rss add Rocio https://www.vidaextra.com/index.xml #videojuegos

# ── Ramon — #deportes ────────────────────────────────────
/bot create Ramon Cronista de grada
/bot set Ramon language es
/bot set Ramon prefix !
/bot set Ramon cooldown 1000
/bot set Ramon rss_interval 20
/bot set Ramon greeting \c09\b[Ramon]\o ¡Buenas, {nickname}! \c03Marca y Mundo Deportivo\o en el cable. !fuentes para la lista, !equipo si insistes.
/bot set Ramon greeting_delivery private_notice
/bot set Ramon greeter_repeat_window 43200
/bot set Ramon public_greeting \c09\b[Ramon]\o \b{nickname}\o salta al campo.
/bot set Ramon onboarding_1 \c14\b[{botname}]\o \c10/join #hispano\o entra en una sala · \c10/msg nick\o habla en privado · \c10/nick nombre\o cambia el tuyo.
/bot set Ramon onboarding_2 \c14\b[{botname}]\o \c10/part\o sale de una sala · \c10/help\o lista todos los comandos.
/bot set Ramon farewell none
/bot set Ramon mention_response \c09\b[Ramon]\o Balón rodando. \c03!fuentes\o dice qué leo.
/bot addcmd Ramon fuentes \c09\b[Ramon]\o Marca y Mundo Deportivo, revisados \c03cada veinte minutos\o.
/bot addcmd Ramon equipo \c09\b[Ramon]\o No digo el mío, {nickname}. \c03Un bot con equipo\o pierde media sala en el primer derbi.
/bot join Ramon #deportes
/bot rss add Ramon https://www.marca.com/rss/portada.xml #deportes
/bot rss add Ramon https://www.mundodeportivo.com/feed/rss/home #deportes

# ── Carmen — #cine ───────────────────────────────────────
/bot create Carmen Acomodadora de la sala oscura
/bot set Carmen language es
/bot set Carmen prefix !
/bot set Carmen cooldown 1000
/bot set Carmen rss_interval 60
/bot set Carmen greeting \c06\b[Carmen]\o Pasa, {nickname}. \c13Espinof\o en el cable — estrenos, series y temporadas. !fuentes para la lista.
/bot set Carmen greeting_delivery private_notice
/bot set Carmen greeter_repeat_window 43200
/bot set Carmen public_greeting \c06\b[Carmen]\o \b{nickname}\o entra en sala.
/bot set Carmen onboarding_1 \c14\b[{botname}]\o \c10/join #hispano\o entra en una sala · \c10/msg nick\o habla en privado · \c10/nick nombre\o cambia el tuyo.
/bot set Carmen onboarding_2 \c14\b[{botname}]\o \c10/part\o sale de una sala · \c10/help\o lista todos los comandos.
/bot set Carmen farewell none
/bot set Carmen mention_response \c06\b[Carmen]\o Cine y series. \c13!fuentes\o dice de dónde.
/bot addcmd Carmen fuentes \c06\b[Carmen]\o Espinof, revisado \c13cada hora\o.
/bot join Carmen #cine
/bot rss add Carmen https://www.espinof.com/index.xml #cine

# ── Teresa — #divulgacion ────────────────────────────────
/bot create Teresa Divulgadora de guardia
/bot set Teresa language es
/bot set Teresa prefix !
/bot set Teresa cooldown 1000
/bot set Teresa rss_interval 60
/bot set Teresa greeting \c11\b[Teresa]\o Hola, {nickname}. \c02Muy Interesante\o llega cada hora. !fuentes para la lista.
/bot set Teresa greeting_delivery private_notice
/bot set Teresa greeter_repeat_window 43200
/bot set Teresa public_greeting \c11\b[Teresa]\o \b{nickname}\o llega. Bienvenido.
/bot set Teresa onboarding_1 \c14\b[{botname}]\o \c10/join #hispano\o entra en una sala · \c10/msg nick\o habla en privado · \c10/nick nombre\o cambia el tuyo.
/bot set Teresa onboarding_2 \c14\b[{botname}]\o \c10/part\o sale de una sala · \c10/help\o lista todos los comandos.
/bot set Teresa farewell none
/bot set Teresa mention_response \c11\b[Teresa]\o Divulgación sin muro de pago. \c02!fuentes\o lista el cable.
/bot addcmd Teresa fuentes \c11\b[Teresa]\o Muy Interesante, revisado \c02cada hora\o.
/bot join Teresa #divulgacion
/bot rss add Teresa https://www.muyinteresante.es/feed/ #divulgacion

# ── Pepa — #cocina ───────────────────────────────────────
/bot create Pepa Jefa de cocina del canal
/bot set Pepa language es
/bot set Pepa prefix !
/bot set Pepa cooldown 1000
/bot set Pepa rss_interval 90
/bot set Pepa greeting \c05\b[Pepa]\o Adelante, {nickname}. \c08Directo al Paladar\o en el cable. !fuentes para la lista, !tortilla bajo tu responsabilidad.
/bot set Pepa greeting_delivery private_notice
/bot set Pepa greeter_repeat_window 43200
/bot set Pepa public_greeting \c05\b[Pepa]\o \b{nickname}\o entra en la cocina.
/bot set Pepa onboarding_1 \c14\b[{botname}]\o \c10/join #hispano\o entra en una sala · \c10/msg nick\o habla en privado · \c10/nick nombre\o cambia el tuyo.
/bot set Pepa onboarding_2 \c14\b[{botname}]\o \c10/part\o sale de una sala · \c10/help\o lista todos los comandos.
/bot set Pepa farewell none
/bot set Pepa mention_response \c05\b[Pepa]\o Recetas y técnica. \c08!fuentes\o dice de dónde salen.
/bot addcmd Pepa fuentes \c05\b[Pepa]\o Directo al Paladar, revisado \c08cada hora y media\o.
/bot addcmd Pepa tortilla \c05\b[Pepa]\o Con cebolla, {nickname}. \c08Y ya está\o.
/bot join Pepa #cocina
/bot rss add Pepa https://www.directoalpaladar.com/index.xml #cocina

# ── Manolo — #motor ──────────────────────────────────────
/bot create Manolo Mecanico de guardia
/bot set Manolo language es
/bot set Manolo prefix !
/bot set Manolo cooldown 1000
/bot set Manolo rss_interval 90
/bot set Manolo greeting \c14\b[Manolo]\o Buenas, {nickname}. \c04Motorpasión\o en el cable. !fuentes para la lista.
/bot set Manolo greeting_delivery private_notice
/bot set Manolo greeter_repeat_window 43200
/bot set Manolo public_greeting \c14\b[Manolo]\o \b{nickname}\o arranca. Bienvenido.
/bot set Manolo onboarding_1 \c14\b[{botname}]\o \c10/join #hispano\o entra en una sala · \c10/msg nick\o habla en privado · \c10/nick nombre\o cambia el tuyo.
/bot set Manolo onboarding_2 \c14\b[{botname}]\o \c10/part\o sale de una sala · \c10/help\o lista todos los comandos.
/bot set Manolo farewell none
/bot set Manolo mention_response \c14\b[Manolo]\o Coches, motos y averías. \c04!fuentes\o lista el cable.
/bot addcmd Manolo fuentes \c14\b[Manolo]\o Motorpasión, revisado \c04cada hora y media\o.
/bot join Manolo #motor
/bot rss add Manolo https://www.motorpasion.com/index.xml #motor

# ── Alonso — #mercados ───────────────────────────────────
/bot create Alonso Observador de los mercados
/bot set Alonso language es
/bot set Alonso prefix !
/bot set Alonso cooldown 1000
/bot set Alonso rss_interval 30
/bot set Alonso greeting \c07\b[Alonso]\o Hola, {nickname}. \c14Expansión\o en el cable — !fuentes para la lista, !aviso antes de creerte nada.
/bot set Alonso greeting_delivery private_notice
/bot set Alonso greeter_repeat_window 43200
/bot set Alonso public_greeting \c07\b[Alonso]\o \b{nickname}\o llega al parqué.
/bot set Alonso onboarding_1 \c14\b[{botname}]\o \c10/join #hispano\o entra en una sala · \c10/msg nick\o habla en privado · \c10/nick nombre\o cambia el tuyo.
/bot set Alonso onboarding_2 \c14\b[{botname}]\o \c10/part\o sale de una sala · \c10/help\o lista todos los comandos.
/bot set Alonso farewell none
/bot set Alonso mention_response \c07\b[Alonso]\o Leo Expansión. \c14!fuentes\o para la lista.
/bot addcmd Alonso fuentes \c07\b[Alonso]\o Expansión, revisado \c14cada media hora\o.
/bot addcmd Alonso aviso \c07\b[Alonso]\o Un titular no es una recomendación, {nickname}. \c14Yo leo feeds\o, no bolas de cristal.
/bot join Alonso #mercados
/bot rss add Alonso https://www.expansion.com/rss/portada.xml #mercados

# ══════════════════════════════════════════════════════════
#  5. Room pictures
# ══════════════════════════════════════════════════════════
# Each room's pictures, drawn by its greeter above the welcome, privately, for
# whoever arrives: a visitor every time, a member with the private welcome.
# One numbered line per command — 5 is line 5 of the first picture, 2.5 of the
# second; everything after the | is the line as drawn, its colours as escapes.
# Written by scripts/provisioning/room_art.py, where the drawings are kept as
# rows of letters: change a picture there and run it with --write, never here.

/bot art Lucia #hispano 1 |\c01,01                                    \o
/bot art Lucia #hispano 2 |\c01,01  \c00,00                      \c01,01            \o
/bot art Lucia #hispano 3 |\c01,01  \c00,00                      \c01,01            \o
/bot art Lucia #hispano 4 |\c01,01  \c00,00    \c01,01  \c00,00    \c01,01  \c00,00    \c01,01  \c00,00    \c01,01            \o
/bot art Lucia #hispano 5 |\c01,01  \c00,00                      \c01,01            \o
/bot art Lucia #hispano 6 |\c01,01      \c00,00    \c01,01      \c13,13                  \c01,01  \o
/bot art Lucia #hispano 7 |\c01,01      \c00,00  \c01,01        \c13,13  \c01,01  \c13,13    \c01,01  \c13,13    \c01,01  \c13,13  \c01,01  \o
/bot art Lucia #hispano 8 |\c01,01                \c13,13                  \c01,01  \o
/bot art Lucia #hispano 9 |\c01,01                            \c13,13    \c01,01    \o
/bot art Lucia #hispano 10 |\c01,01                              \c13,13  \c01,01    \o
/bot art Lucia #hispano 11 |\c01,01                                    \o
/bot art Lucia #hispano 12 |\c00,01              #hispano              \o
/bot art Lucia #hispano 13 |\c01,01                                    \o
/bot art Lucia #hispano 2.1 |\c01,01                                    \o
/bot art Lucia #hispano 2.2 |\c14,14                                    \o
/bot art Lucia #hispano 2.3 |\c14,14  \c04,04                                \c14,14  \o
/bot art Lucia #hispano 2.4 |\c14,14  \c04,04                                \c14,14  \o
/bot art Lucia #hispano 2.5 |\c14,14  \c04,04                                \c14,14  \o
/bot art Lucia #hispano 2.6 |\c14,14  \c08,08                                \c14,14  \o
/bot art Lucia #hispano 2.7 |\c14,14  \c08,08      \c05,05  \c04,04  \c08,08                      \c14,14  \o
/bot art Lucia #hispano 2.8 |\c14,14  \c08,08      \c04,04  \c05,05  \c08,08                      \c14,14  \o
/bot art Lucia #hispano 2.9 |\c14,14  \c08,08                                \c14,14  \o
/bot art Lucia #hispano 2.10 |\c14,14  \c04,04                                \c14,14  \o
/bot art Lucia #hispano 2.11 |\c14,14  \c04,04                                \c14,14  \o
/bot art Lucia #hispano 2.12 |\c14,14  \c04,04                                \c14,14  \o
/bot art Lucia #hispano 2.13 |\c14,14                                    \o
/bot art Lucia #hispano 2.14 |\c01,01                                    \o

/bot art Elena #noticias 1 |\c01,01                                    \o
/bot art Elena #noticias 2 |\c01,01    \c00,00                            \c01,01    \o
/bot art Elena #noticias 3 |\c01,01    \c00,00  \c14,14                        \c00,00  \c01,01    \o
/bot art Elena #noticias 4 |\c01,01    \c00,00                            \c01,01    \o
/bot art Elena #noticias 5 |\c01,01    \c00,00  \c12,12          \c00,00  \c14,14            \c00,00  \c01,01    \o
/bot art Elena #noticias 6 |\c01,01    \c00,00  \c12,12          \c00,00                \c01,01    \o
/bot art Elena #noticias 7 |\c01,01    \c00,00  \c12,12          \c00,00  \c14,14            \c00,00  \c01,01    \o
/bot art Elena #noticias 8 |\c01,01    \c00,00                            \c01,01    \o
/bot art Elena #noticias 9 |\c01,01    \c00,00  \c14,14            \c00,00  \c14,14          \c00,00  \c01,01    \o
/bot art Elena #noticias 10 |\c01,01    \c00,00                            \c01,01    \o
/bot art Elena #noticias 11 |\c01,01                                    \o
/bot art Elena #noticias 12 |\c00,01             #noticias              \o
/bot art Elena #noticias 13 |\c01,01                                    \o
/bot art Elena #noticias 2.1 |\c01,01                                    \o
/bot art Elena #noticias 2.2 |\c14,14                                    \o
/bot art Elena #noticias 2.3 |\c14,14  \c04,04                                \c14,14  \o
/bot art Elena #noticias 2.4 |\c14,14  \c04,04                                \c14,14  \o
/bot art Elena #noticias 2.5 |\c14,14  \c04,04                                \c14,14  \o
/bot art Elena #noticias 2.6 |\c14,14  \c08,08                                \c14,14  \o
/bot art Elena #noticias 2.7 |\c14,14  \c08,08      \c05,05  \c04,04  \c08,08                      \c14,14  \o
/bot art Elena #noticias 2.8 |\c14,14  \c08,08      \c04,04  \c05,05  \c08,08                      \c14,14  \o
/bot art Elena #noticias 2.9 |\c14,14  \c08,08                                \c14,14  \o
/bot art Elena #noticias 2.10 |\c14,14  \c04,04                                \c14,14  \o
/bot art Elena #noticias 2.11 |\c14,14  \c04,04                                \c14,14  \o
/bot art Elena #noticias 2.12 |\c14,14  \c04,04                                \c14,14  \o
/bot art Elena #noticias 2.13 |\c14,14                                    \o
/bot art Elena #noticias 2.14 |\c01,01                                    \o

/bot art Diego #latinoamerica 1 |\c01,01                                    \o
/bot art Diego #latinoamerica 2 |\c01,01    \c00,00                            \c01,01    \o
/bot art Diego #latinoamerica 3 |\c01,01    \c00,00  \c14,14                        \c00,00  \c01,01    \o
/bot art Diego #latinoamerica 4 |\c01,01    \c00,00                            \c01,01    \o
/bot art Diego #latinoamerica 5 |\c01,01    \c00,00  \c12,12          \c00,00  \c14,14            \c00,00  \c01,01    \o
/bot art Diego #latinoamerica 6 |\c01,01    \c00,00  \c12,12          \c00,00                \c01,01    \o
/bot art Diego #latinoamerica 7 |\c01,01    \c00,00  \c12,12          \c00,00  \c14,14            \c00,00  \c01,01    \o
/bot art Diego #latinoamerica 8 |\c01,01    \c00,00                            \c01,01    \o
/bot art Diego #latinoamerica 9 |\c01,01    \c00,00  \c14,14            \c00,00  \c14,14          \c00,00  \c01,01    \o
/bot art Diego #latinoamerica 10 |\c01,01    \c00,00                            \c01,01    \o
/bot art Diego #latinoamerica 11 |\c01,01                                    \o
/bot art Diego #latinoamerica 12 |\c00,01           #latinoamerica           \o
/bot art Diego #latinoamerica 13 |\c01,01                                    \o
/bot art Diego #latinoamerica 2.1 |\c01,01                                    \o
/bot art Diego #latinoamerica 2.2 |\c14,14                                    \o
/bot art Diego #latinoamerica 2.3 |\c14,14  \c04,04                                \c14,14  \o
/bot art Diego #latinoamerica 2.4 |\c14,14  \c04,04                                \c14,14  \o
/bot art Diego #latinoamerica 2.5 |\c14,14  \c04,04                                \c14,14  \o
/bot art Diego #latinoamerica 2.6 |\c14,14  \c08,08                                \c14,14  \o
/bot art Diego #latinoamerica 2.7 |\c14,14  \c08,08      \c05,05  \c04,04  \c08,08                      \c14,14  \o
/bot art Diego #latinoamerica 2.8 |\c14,14  \c08,08      \c04,04  \c05,05  \c08,08                      \c14,14  \o
/bot art Diego #latinoamerica 2.9 |\c14,14  \c08,08                                \c14,14  \o
/bot art Diego #latinoamerica 2.10 |\c14,14  \c04,04                                \c14,14  \o
/bot art Diego #latinoamerica 2.11 |\c14,14  \c04,04                                \c14,14  \o
/bot art Diego #latinoamerica 2.12 |\c14,14  \c04,04                                \c14,14  \o
/bot art Diego #latinoamerica 2.13 |\c14,14                                    \o
/bot art Diego #latinoamerica 2.14 |\c01,01                                    \o

/bot art Marisol #internacional 1 |\c01,01                                    \o
/bot art Marisol #internacional 2 |\c01,01    \c00,00                            \c01,01    \o
/bot art Marisol #internacional 3 |\c01,01    \c00,00  \c14,14                        \c00,00  \c01,01    \o
/bot art Marisol #internacional 4 |\c01,01    \c00,00                            \c01,01    \o
/bot art Marisol #internacional 5 |\c01,01    \c00,00  \c12,12          \c00,00  \c14,14            \c00,00  \c01,01    \o
/bot art Marisol #internacional 6 |\c01,01    \c00,00  \c12,12          \c00,00                \c01,01    \o
/bot art Marisol #internacional 7 |\c01,01    \c00,00  \c12,12          \c00,00  \c14,14            \c00,00  \c01,01    \o
/bot art Marisol #internacional 8 |\c01,01    \c00,00                            \c01,01    \o
/bot art Marisol #internacional 9 |\c01,01    \c00,00  \c14,14            \c00,00  \c14,14          \c00,00  \c01,01    \o
/bot art Marisol #internacional 10 |\c01,01    \c00,00                            \c01,01    \o
/bot art Marisol #internacional 11 |\c01,01                                    \o
/bot art Marisol #internacional 12 |\c00,01           #internacional           \o
/bot art Marisol #internacional 13 |\c01,01                                    \o
/bot art Marisol #internacional 2.1 |\c01,01                                    \o
/bot art Marisol #internacional 2.2 |\c14,14                                    \o
/bot art Marisol #internacional 2.3 |\c14,14  \c04,04                                \c14,14  \o
/bot art Marisol #internacional 2.4 |\c14,14  \c04,04                                \c14,14  \o
/bot art Marisol #internacional 2.5 |\c14,14  \c04,04                                \c14,14  \o
/bot art Marisol #internacional 2.6 |\c14,14  \c08,08                                \c14,14  \o
/bot art Marisol #internacional 2.7 |\c14,14  \c08,08      \c05,05  \c04,04  \c08,08                      \c14,14  \o
/bot art Marisol #internacional 2.8 |\c14,14  \c08,08      \c04,04  \c05,05  \c08,08                      \c14,14  \o
/bot art Marisol #internacional 2.9 |\c14,14  \c08,08                                \c14,14  \o
/bot art Marisol #internacional 2.10 |\c14,14  \c04,04                                \c14,14  \o
/bot art Marisol #internacional 2.11 |\c14,14  \c04,04                                \c14,14  \o
/bot art Marisol #internacional 2.12 |\c14,14  \c04,04                                \c14,14  \o
/bot art Marisol #internacional 2.13 |\c14,14                                    \o
/bot art Marisol #internacional 2.14 |\c01,01                                    \o

/bot art Nacho #tecno 1 |\c01,01                                    \o
/bot art Nacho #tecno 2 |\c01,01        \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01          \o
/bot art Nacho #tecno 3 |\c01,01      \c14,14                      \c01,01        \o
/bot art Nacho #tecno 4 |\c01,01    \c15,15  \c14,14                      \c15,15  \c01,01      \o
/bot art Nacho #tecno 5 |\c01,01      \c14,14      \c11,11          \c14,14      \c01,01        \o
/bot art Nacho #tecno 6 |\c01,01    \c15,15  \c14,14      \c11,11          \c14,14      \c15,15  \c01,01      \o
/bot art Nacho #tecno 7 |\c01,01      \c14,14      \c11,11          \c14,14      \c01,01        \o
/bot art Nacho #tecno 8 |\c01,01    \c15,15  \c14,14                      \c15,15  \c01,01      \o
/bot art Nacho #tecno 9 |\c01,01      \c14,14                      \c01,01        \o
/bot art Nacho #tecno 10 |\c01,01        \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01          \o
/bot art Nacho #tecno 11 |\c01,01                                    \o
/bot art Nacho #tecno 12 |\c11,01               #tecno               \o
/bot art Nacho #tecno 13 |\c01,01                                    \o
/bot art Nacho #tecno 2.1 |\c01,01                                    \o
/bot art Nacho #tecno 2.2 |\c14,14                                    \o
/bot art Nacho #tecno 2.3 |\c14,14  \c04,04                                \c14,14  \o
/bot art Nacho #tecno 2.4 |\c14,14  \c04,04                                \c14,14  \o
/bot art Nacho #tecno 2.5 |\c14,14  \c04,04                                \c14,14  \o
/bot art Nacho #tecno 2.6 |\c14,14  \c08,08                                \c14,14  \o
/bot art Nacho #tecno 2.7 |\c14,14  \c08,08      \c05,05  \c04,04  \c08,08                      \c14,14  \o
/bot art Nacho #tecno 2.8 |\c14,14  \c08,08      \c04,04  \c05,05  \c08,08                      \c14,14  \o
/bot art Nacho #tecno 2.9 |\c14,14  \c08,08                                \c14,14  \o
/bot art Nacho #tecno 2.10 |\c14,14  \c04,04                                \c14,14  \o
/bot art Nacho #tecno 2.11 |\c14,14  \c04,04                                \c14,14  \o
/bot art Nacho #tecno 2.12 |\c14,14  \c04,04                                \c14,14  \o
/bot art Nacho #tecno 2.13 |\c14,14                                    \o
/bot art Nacho #tecno 2.14 |\c01,01                                    \o

/bot art Rocio #videojuegos 1 |\c01,01                                    \o
/bot art Rocio #videojuegos 2 |\c01,01    \c06,06        \c01,01            \c06,06        \c01,01    \o
/bot art Rocio #videojuegos 3 |\c01,01  \c06,06                                \c01,01  \o
/bot art Rocio #videojuegos 4 |\c01,01  \c06,06    \c00,00  \c06,06                  \c04,04  \c06,06      \c01,01  \o
/bot art Rocio #videojuegos 5 |\c01,01  \c06,06  \c00,00      \c06,06              \c08,08  \c06,06  \c04,04  \c06,06    \c01,01  \o
/bot art Rocio #videojuegos 6 |\c01,01  \c06,06    \c00,00  \c06,06                  \c08,08  \c06,06      \c01,01  \o
/bot art Rocio #videojuegos 7 |\c01,01  \c06,06            \c01,01        \c06,06            \c01,01  \o
/bot art Rocio #videojuegos 8 |\c01,01    \c06,06        \c01,01            \c06,06        \c01,01    \o
/bot art Rocio #videojuegos 9 |\c01,01                                    \o
/bot art Rocio #videojuegos 10 |\c13,01            #videojuegos            \o
/bot art Rocio #videojuegos 11 |\c01,01                                    \o
/bot art Rocio #videojuegos 2.1 |\c01,01                                    \o
/bot art Rocio #videojuegos 2.2 |\c14,14                                    \o
/bot art Rocio #videojuegos 2.3 |\c14,14  \c04,04                                \c14,14  \o
/bot art Rocio #videojuegos 2.4 |\c14,14  \c04,04                                \c14,14  \o
/bot art Rocio #videojuegos 2.5 |\c14,14  \c04,04                                \c14,14  \o
/bot art Rocio #videojuegos 2.6 |\c14,14  \c08,08                                \c14,14  \o
/bot art Rocio #videojuegos 2.7 |\c14,14  \c08,08      \c05,05  \c04,04  \c08,08                      \c14,14  \o
/bot art Rocio #videojuegos 2.8 |\c14,14  \c08,08      \c04,04  \c05,05  \c08,08                      \c14,14  \o
/bot art Rocio #videojuegos 2.9 |\c14,14  \c08,08                                \c14,14  \o
/bot art Rocio #videojuegos 2.10 |\c14,14  \c04,04                                \c14,14  \o
/bot art Rocio #videojuegos 2.11 |\c14,14  \c04,04                                \c14,14  \o
/bot art Rocio #videojuegos 2.12 |\c14,14  \c04,04                                \c14,14  \o
/bot art Rocio #videojuegos 2.13 |\c14,14                                    \o
/bot art Rocio #videojuegos 2.14 |\c01,01                                    \o

/bot art Ramon #deportes 1 |\c01,01                                    \o
/bot art Ramon #deportes 2 |\c01,01            \c00,00            \c01,01            \o
/bot art Ramon #deportes 3 |\c01,01        \c00,00        \c14,14    \c00,00        \c01,01        \o
/bot art Ramon #deportes 4 |\c01,01      \c00,00        \c14,14        \c00,00        \c01,01      \o
/bot art Ramon #deportes 5 |\c01,01    \c00,00  \c14,14    \c00,00      \c14,14    \c00,00      \c14,14    \c00,00  \c01,01    \o
/bot art Ramon #deportes 6 |\c01,01    \c00,00  \c14,14  \c00,00                    \c14,14  \c00,00  \c01,01    \o
/bot art Ramon #deportes 7 |\c01,01    \c00,00        \c14,14  \c00,00        \c14,14  \c00,00        \c01,01    \o
/bot art Ramon #deportes 8 |\c01,01      \c00,00    \c14,14      \c00,00    \c14,14      \c00,00    \c01,01      \o
/bot art Ramon #deportes 9 |\c01,01        \c00,00                    \c01,01        \o
/bot art Ramon #deportes 10 |\c01,01            \c00,00            \c01,01            \o
/bot art Ramon #deportes 11 |\c01,01                                    \o
/bot art Ramon #deportes 12 |\c00,01             #deportes              \o
/bot art Ramon #deportes 13 |\c01,01                                    \o
/bot art Ramon #deportes 2.1 |\c01,01                                    \o
/bot art Ramon #deportes 2.2 |\c14,14                                    \o
/bot art Ramon #deportes 2.3 |\c14,14  \c04,04                                \c14,14  \o
/bot art Ramon #deportes 2.4 |\c14,14  \c04,04                                \c14,14  \o
/bot art Ramon #deportes 2.5 |\c14,14  \c04,04                                \c14,14  \o
/bot art Ramon #deportes 2.6 |\c14,14  \c08,08                                \c14,14  \o
/bot art Ramon #deportes 2.7 |\c14,14  \c08,08      \c05,05  \c04,04  \c08,08                      \c14,14  \o
/bot art Ramon #deportes 2.8 |\c14,14  \c08,08      \c04,04  \c05,05  \c08,08                      \c14,14  \o
/bot art Ramon #deportes 2.9 |\c14,14  \c08,08                                \c14,14  \o
/bot art Ramon #deportes 2.10 |\c14,14  \c04,04                                \c14,14  \o
/bot art Ramon #deportes 2.11 |\c14,14  \c04,04                                \c14,14  \o
/bot art Ramon #deportes 2.12 |\c14,14  \c04,04                                \c14,14  \o
/bot art Ramon #deportes 2.13 |\c14,14                                    \o
/bot art Ramon #deportes 2.14 |\c01,01                                    \o

/bot art Carmen #cine 1 |\c01,01                                    \o
/bot art Carmen #cine 2 |\c01,01    \c14,14  \c00,00  \c14,14  \c00,00  \c14,14  \c00,00  \c14,14  \c00,00  \c14,14  \c00,00  \c14,14  \c00,00  \c01,01        \o
/bot art Carmen #cine 3 |\c01,01    \c00,00  \c14,14  \c00,00  \c14,14  \c00,00  \c14,14  \c00,00  \c14,14  \c00,00  \c14,14  \c00,00  \c14,14  \c01,01        \o
/bot art Carmen #cine 4 |\c01,01                                    \o
/bot art Carmen #cine 5 |\c01,01    \c15,15                            \c01,01    \o
/bot art Carmen #cine 6 |\c01,01    \c15,15                            \c01,01    \o
/bot art Carmen #cine 7 |\c01,01    \c15,15                            \c01,01    \o
/bot art Carmen #cine 8 |\c01,01    \c15,15                            \c01,01    \o
/bot art Carmen #cine 9 |\c01,01                                    \o
/bot art Carmen #cine 10 |\c15,01               #cine                \o
/bot art Carmen #cine 11 |\c01,01                                    \o
/bot art Carmen #cine 2.1 |\c01,01                                    \o
/bot art Carmen #cine 2.2 |\c14,14                                    \o
/bot art Carmen #cine 2.3 |\c14,14  \c04,04                                \c14,14  \o
/bot art Carmen #cine 2.4 |\c14,14  \c04,04                                \c14,14  \o
/bot art Carmen #cine 2.5 |\c14,14  \c04,04                                \c14,14  \o
/bot art Carmen #cine 2.6 |\c14,14  \c08,08                                \c14,14  \o
/bot art Carmen #cine 2.7 |\c14,14  \c08,08      \c05,05  \c04,04  \c08,08                      \c14,14  \o
/bot art Carmen #cine 2.8 |\c14,14  \c08,08      \c04,04  \c05,05  \c08,08                      \c14,14  \o
/bot art Carmen #cine 2.9 |\c14,14  \c08,08                                \c14,14  \o
/bot art Carmen #cine 2.10 |\c14,14  \c04,04                                \c14,14  \o
/bot art Carmen #cine 2.11 |\c14,14  \c04,04                                \c14,14  \o
/bot art Carmen #cine 2.12 |\c14,14  \c04,04                                \c14,14  \o
/bot art Carmen #cine 2.13 |\c14,14                                    \o
/bot art Carmen #cine 2.14 |\c01,01                                    \o

/bot art Teresa #divulgacion 1 |\c01,01                                    \o
/bot art Teresa #divulgacion 2 |\c01,01    \c00,00  \c01,01                      \c00,00  \c01,01      \o
/bot art Teresa #divulgacion 3 |\c01,01              \c07,07        \c01,01              \o
/bot art Teresa #divulgacion 4 |\c01,01          \c07,07                \c01,01          \o
/bot art Teresa #divulgacion 5 |\c01,01    \c15,15    \c01,01  \c07,07                \c01,01  \c15,15    \c01,01    \o
/bot art Teresa #divulgacion 6 |\c01,01        \c15,15                    \c01,01        \o
/bot art Teresa #divulgacion 7 |\c01,01          \c07,07                \c01,01          \o
/bot art Teresa #divulgacion 8 |\c01,01              \c07,07        \c01,01              \o
/bot art Teresa #divulgacion 9 |\c00,00  \c01,01                            \c00,00  \c01,01    \o
/bot art Teresa #divulgacion 10 |\c01,01                                    \o
/bot art Teresa #divulgacion 11 |\c07,01            #divulgacion            \o
/bot art Teresa #divulgacion 12 |\c01,01                                    \o
/bot art Teresa #divulgacion 2.1 |\c01,01                                    \o
/bot art Teresa #divulgacion 2.2 |\c14,14                                    \o
/bot art Teresa #divulgacion 2.3 |\c14,14  \c04,04                                \c14,14  \o
/bot art Teresa #divulgacion 2.4 |\c14,14  \c04,04                                \c14,14  \o
/bot art Teresa #divulgacion 2.5 |\c14,14  \c04,04                                \c14,14  \o
/bot art Teresa #divulgacion 2.6 |\c14,14  \c08,08                                \c14,14  \o
/bot art Teresa #divulgacion 2.7 |\c14,14  \c08,08      \c05,05  \c04,04  \c08,08                      \c14,14  \o
/bot art Teresa #divulgacion 2.8 |\c14,14  \c08,08      \c04,04  \c05,05  \c08,08                      \c14,14  \o
/bot art Teresa #divulgacion 2.9 |\c14,14  \c08,08                                \c14,14  \o
/bot art Teresa #divulgacion 2.10 |\c14,14  \c04,04                                \c14,14  \o
/bot art Teresa #divulgacion 2.11 |\c14,14  \c04,04                                \c14,14  \o
/bot art Teresa #divulgacion 2.12 |\c14,14  \c04,04                                \c14,14  \o
/bot art Teresa #divulgacion 2.13 |\c14,14                                    \o
/bot art Teresa #divulgacion 2.14 |\c01,01                                    \o

/bot art Pepa #cocina 1 |\c01,01                                    \o
/bot art Pepa #cocina 2 |\c01,01          \c15,15  \c01,01    \c15,15  \c01,01    \c15,15  \c01,01            \o
/bot art Pepa #cocina 3 |\c01,01        \c15,15  \c01,01    \c15,15  \c01,01    \c15,15  \c01,01              \o
/bot art Pepa #cocina 4 |\c01,01      \c00,00                  \c01,01            \o
/bot art Pepa #cocina 5 |\c01,01      \c00,00  \c05,05              \c00,00      \c01,01        \o
/bot art Pepa #cocina 6 |\c01,01      \c00,00  \c05,05              \c00,00  \c01,01  \c00,00  \c01,01        \o
/bot art Pepa #cocina 7 |\c01,01      \c00,00                      \c01,01        \o
/bot art Pepa #cocina 8 |\c01,01        \c00,00              \c01,01              \o
/bot art Pepa #cocina 9 |\c01,01    \c15,15                      \c01,01          \o
/bot art Pepa #cocina 10 |\c01,01                                    \o
/bot art Pepa #cocina 11 |\c07,01              #cocina               \o
/bot art Pepa #cocina 12 |\c01,01                                    \o
/bot art Pepa #cocina 2.1 |\c01,01                                    \o
/bot art Pepa #cocina 2.2 |\c14,14                                    \o
/bot art Pepa #cocina 2.3 |\c14,14  \c04,04                                \c14,14  \o
/bot art Pepa #cocina 2.4 |\c14,14  \c04,04                                \c14,14  \o
/bot art Pepa #cocina 2.5 |\c14,14  \c04,04                                \c14,14  \o
/bot art Pepa #cocina 2.6 |\c14,14  \c08,08                                \c14,14  \o
/bot art Pepa #cocina 2.7 |\c14,14  \c08,08      \c05,05  \c04,04  \c08,08                      \c14,14  \o
/bot art Pepa #cocina 2.8 |\c14,14  \c08,08      \c04,04  \c05,05  \c08,08                      \c14,14  \o
/bot art Pepa #cocina 2.9 |\c14,14  \c08,08                                \c14,14  \o
/bot art Pepa #cocina 2.10 |\c14,14  \c04,04                                \c14,14  \o
/bot art Pepa #cocina 2.11 |\c14,14  \c04,04                                \c14,14  \o
/bot art Pepa #cocina 2.12 |\c14,14  \c04,04                                \c14,14  \o
/bot art Pepa #cocina 2.13 |\c14,14                                    \o
/bot art Pepa #cocina 2.14 |\c01,01                                    \o

/bot art Manolo #motor 1 |\c01,01                                    \o
/bot art Manolo #motor 2 |\c01,01          \c04,04            \c01,01              \o
/bot art Manolo #motor 3 |\c01,01        \c04,04  \c11,11    \c04,04    \c11,11    \c04,04  \c01,01            \o
/bot art Manolo #motor 4 |\c01,01    \c04,04                          \c01,01      \o
/bot art Manolo #motor 5 |\c01,01  \c04,04                            \c08,08  \c01,01    \o
/bot art Manolo #motor 6 |\c01,01    \c14,14    \c01,01              \c14,14    \c01,01          \o
/bot art Manolo #motor 7 |\c01,01    \c14,14    \c01,01              \c14,14    \c01,01          \o
/bot art Manolo #motor 8 |\c01,01                                    \o
/bot art Manolo #motor 9 |\c04,01               #motor               \o
/bot art Manolo #motor 10 |\c01,01                                    \o
/bot art Manolo #motor 2.1 |\c01,01                                    \o
/bot art Manolo #motor 2.2 |\c14,14                                    \o
/bot art Manolo #motor 2.3 |\c14,14  \c04,04                                \c14,14  \o
/bot art Manolo #motor 2.4 |\c14,14  \c04,04                                \c14,14  \o
/bot art Manolo #motor 2.5 |\c14,14  \c04,04                                \c14,14  \o
/bot art Manolo #motor 2.6 |\c14,14  \c08,08                                \c14,14  \o
/bot art Manolo #motor 2.7 |\c14,14  \c08,08      \c05,05  \c04,04  \c08,08                      \c14,14  \o
/bot art Manolo #motor 2.8 |\c14,14  \c08,08      \c04,04  \c05,05  \c08,08                      \c14,14  \o
/bot art Manolo #motor 2.9 |\c14,14  \c08,08                                \c14,14  \o
/bot art Manolo #motor 2.10 |\c14,14  \c04,04                                \c14,14  \o
/bot art Manolo #motor 2.11 |\c14,14  \c04,04                                \c14,14  \o
/bot art Manolo #motor 2.12 |\c14,14  \c04,04                                \c14,14  \o
/bot art Manolo #motor 2.13 |\c14,14                                    \o
/bot art Manolo #motor 2.14 |\c01,01                                    \o

/bot art Alonso #mercados 1 |\c01,01                                    \o
/bot art Alonso #mercados 2 |\c01,01    \c08,08        \c01,01                \c09,09    \c01,01    \o
/bot art Alonso #mercados 3 |\c01,01  \c08,08    \c07,07    \c08,08    \c01,01              \c09,09    \c01,01    \o
/bot art Alonso #mercados 4 |\c01,01    \c08,08        \c01,01        \c09,09    \c01,01    \c09,09    \c01,01    \o
/bot art Alonso #mercados 5 |\c01,01                    \c09,09    \c01,01    \c09,09    \c01,01    \o
/bot art Alonso #mercados 6 |\c01,01            \c09,09    \c01,01    \c09,09    \c01,01    \c09,09    \c01,01    \o
/bot art Alonso #mercados 7 |\c01,01    \c09,09    \c01,01    \c09,09    \c01,01    \c09,09    \c01,01    \c09,09    \c01,01    \o
/bot art Alonso #mercados 8 |\c14,14                                    \o
/bot art Alonso #mercados 9 |\c01,01                                    \o
/bot art Alonso #mercados 10 |\c08,01             #mercados              \o
/bot art Alonso #mercados 11 |\c01,01                                    \o
/bot art Alonso #mercados 2.1 |\c01,01                                    \o
/bot art Alonso #mercados 2.2 |\c14,14                                    \o
/bot art Alonso #mercados 2.3 |\c14,14  \c04,04                                \c14,14  \o
/bot art Alonso #mercados 2.4 |\c14,14  \c04,04                                \c14,14  \o
/bot art Alonso #mercados 2.5 |\c14,14  \c04,04                                \c14,14  \o
/bot art Alonso #mercados 2.6 |\c14,14  \c08,08                                \c14,14  \o
/bot art Alonso #mercados 2.7 |\c14,14  \c08,08      \c05,05  \c04,04  \c08,08                      \c14,14  \o
/bot art Alonso #mercados 2.8 |\c14,14  \c08,08      \c04,04  \c05,05  \c08,08                      \c14,14  \o
/bot art Alonso #mercados 2.9 |\c14,14  \c08,08                                \c14,14  \o
/bot art Alonso #mercados 2.10 |\c14,14  \c04,04                                \c14,14  \o
/bot art Alonso #mercados 2.11 |\c14,14  \c04,04                                \c14,14  \o
/bot art Alonso #mercados 2.12 |\c14,14  \c04,04                                \c14,14  \o
/bot art Alonso #mercados 2.13 |\c14,14                                    \o
/bot art Alonso #mercados 2.14 |\c01,01                                    \o
# ── end of the room pictures ──
```

---

## Verification

```
/bot list
/bot info Cerbero
/bot info Nacho
/admin channel list
```

`!Nacho rss list` is the one worth checking: it is the only bot at the five-feed
ceiling, so a sixth address silently refused would show up there first.

## Channel reference

| channel | category | host / wire bot | feeds |
|---|---|---|---|
| `#hispano` | `social` | **Lucia**, Paco | El País, RTVE |
| `#noticias` | `news` | **Elena** | 20minutos, elDiario.es, El Mundo |
| `#latinoamerica` | `news` | **Diego** | Clarín, La Nación, Infobae |
| `#internacional` | `news` | **Marisol** | BBC Mundo, ABC, El Confidencial, La Vanguardia |
| `#tecno` | `tech` | **Nacho** | Xataka, Genbeta, Hipertextual, Microsiervos, Applesfera |
| `#videojuegos` | `games` | **Rocio** | Vida Extra |
| `#deportes` | `sports` | **Ramon** | Marca, Mundo Deportivo |
| `#cine` | `culture` | **Carmen** | Espinof |
| `#divulgacion` | `science` | **Teresa** | Muy Interesante |
| `#cocina` | `life` | **Pepa** | Directo al Paladar |
| `#motor` | `life` | **Manolo** | Motorpasión |
| `#mercados` | `money` | **Alonso** | Expansión |

**Cerbero** stands in all twelve and greets in none of them. All channels are `+tn` and are marked Spanish (`/cs language es`).
Every bot is marked Spanish too: `/bot set <Bot> language es` follows its
`/bot create` and draws the same flag beside its nickname.
Every room also says what it is about: the `category` column is the
`/cs category` that follows its `/cs language`, and draws a subject plaque beside
the flag.

Channel names carry no accents and no `ñ`: the client only turns `#ordenadores`
into a link when it matches `[a-zA-Z][a-zA-Z0-9_-]*`. Inside a room, nothing is
restricted — topics, greetings and messages are written properly.
