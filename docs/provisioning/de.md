# RetroHexChat — German Rooms — `de`

Ten channels, twelve bots, twenty verified feeds. Documentation in English for
the operator; everything a user reads is in German.

`#dach` is the room that would not exist in a naive translation of the English
script. German-language news is not one newsroom: Der Standard and the NZZ write
for Vienna and Zurich, and putting them in `#nachrichten` next to the Tagesschau
would bury both. One room for Germany, one for the rest of the German-speaking
world.

## Prerequisite

Run [`en.md`](en.md) first. Paste the block below into the Admin Console in one
shot, logged in as an admin who has `/identify`-ed.

## Full script

```
# ══════════════════════════════════════════════════════════
#  RetroHexChat — Einrichtung de
#  10 Räume · 12 Bots · Feeds einzeln geprüft
# ══════════════════════════════════════════════════════════

# ── 1. Räume ─────────────────────────────────────────────

/join #deutschland
/cs register
/cs language de
/cs category social
/topic Deutschsprachiger Raum — reinkommen, hinsetzen, reden. Der Kaffee geht aufs Haus.
/mode +tn

/join #nachrichten
/cs register
/cs language de
/cs category news
/topic Nachrichten — Spiegel, SZ, FAZ und Deutschlandfunk, direkt aus dem Feed. !Greta quellen zeigt die Liste.
/mode +tn

/join #dach
/cs register
/cs language de
/cs category news
/topic Österreich und Schweiz — Der Standard und NZZ. Deutschsprachig ist nicht dasselbe wie deutsch.
/mode +tn

/join #technik
/cs register
/cs language de
/cs category tech
/topic Technik — heise und Golem. Projekt-Support gehört zum Projekt; hier wird geredet.
/mode +tn

/join #netz
/cs register
/cs language de
/cs category tech
/topic Netz — netzpolitik.org und t3n. Digitalpolitik, Plattformen, das Kleingedruckte.
/mode +tn

/join #computer
/cs register
/cs language de
/cs category tech
/topic Computer — ComputerBase am Draht. Hardware, Bauteile, Bastelei.
/mode +tn

/join #wirtschaft
/cs register
/cs language de
/cs category money
/topic Wirtschaft — Handelsblatt und WirtschaftsWoche. Eine Schlagzeile ist keine Empfehlung.
/mode +tn

/join #wissenschaft
/cs register
/cs language de
/cs category science
/topic Wissenschaft — Spektrum und wissenschaft.de. Dumme Fragen gibt es nicht, nur ungestellte.
/mode +tn

/join #sport
/cs register
/cs language de
/cs category sports
/topic Sport — kicker und Sportschau. Tabelle, Transfers und die übliche Diskussion.
/mode +tn

/join #spiele
/cs register
/cs language de
/cs category news
/topic Spiele — Eurogamer.de am Draht. Wer wirklich spielen will: Menü Games, 18 Klassiker im Browser.
/mode +tn

# ══════════════════════════════════════════════════════════
#  2. Wachtmeister — Moderation, alle Räume
# ══════════════════════════════════════════════════════════
# Jede Sprache bekommt ihren eigenen Moderator: eine Verwarnung, die niemand
# liest, ist keine. Still beim Kommen und Gehen — er steht in allen zehn Räumen,
# und ein Türsteher, der zweimal Hallo sagt, wirkt wie ein Fehler.
/bot create Wachtmeister Chef fuer Ordnung und Ruhe
/bot set Wachtmeister language de
/bot set Wachtmeister prefix !
/bot set Wachtmeister cooldown 1000
/bot set Wachtmeister mod_action warn
/bot set Wachtmeister mod_spam 5
/bot set Wachtmeister mod_flood 8
/bot set Wachtmeister mod_warn \c04\b[Wachtmeister]\o Immer langsam, {nickname}. \c05Bleib höflich\o, dann bleibt der Wachtmeister es auch.
/bot set Wachtmeister greeting none
/bot set Wachtmeister farewell none
/bot set Wachtmeister mention_response \c04\b[Wachtmeister]\o Ich schaue zu. \c05Immer\o. Benimm dich, dann kommen wir bestens klar.

/bot addcmd Wachtmeister regeln \c04\b[Wachtmeister]\o Kurzfassung: \c05sei kein Idiot\o. Langfassung: gibt es nicht.
/bot addcmd Wachtmeister melden \c04\b[Wachtmeister]\o Etwas Merkwürdiges gesehen? \c05Sag einem Admin Bescheid\o. Ich mache das Automatische, Menschen den Rest.

/bot join Wachtmeister #deutschland
/bot join Wachtmeister #nachrichten
/bot join Wachtmeister #dach
/bot join Wachtmeister #technik
/bot join Wachtmeister #netz
/bot join Wachtmeister #computer
/bot join Wachtmeister #wirtschaft
/bot join Wachtmeister #wissenschaft
/bot join Wachtmeister #sport
/bot join Wachtmeister #spiele

# ══════════════════════════════════════════════════════════
#  3. Fritzi — Gastgeberin in #deutschland
# ══════════════════════════════════════════════════════════
# Begrüßung als private Notice: Neuankömmlinge bekommen die Orientierung im
# Raum, ohne dass der Verlauf aller anderen vollläuft.
/bot create Fritzi Gastgeberin des deutschsprachigen Raums
/bot set Fritzi language de
/bot set Fritzi prefix !
/bot set Fritzi cooldown 1000
/bot set Fritzi dice_default 1d20
/bot set Fritzi greeting \c03\b[Fritzi]\o Servus {nickname}! Ich bin Fritzi. \c02Probier !raeume\o, !moin oder !englisch. Fühl dich wie zu Hause.
/bot set Fritzi greeting_delivery private_notice
/bot set Fritzi greeter_repeat_window 43200
/bot set Fritzi public_greeting \c03\b[Fritzi]\o \b{nickname}\o ist gerade reingekommen. Setz dich.
/bot set Fritzi onboarding_1 \c14\b[{botname}]\o \c10/join #deutschland\o betritt einen Raum · \c10/msg nick\o schreibt privat · \c10/nick name\o ändert deinen.
/bot set Fritzi onboarding_2 \c14\b[{botname}]\o \c10/part\o verlässt einen Raum · \c10/help\o listet alle Befehle.
/bot set Fritzi farewell none
/bot set Fritzi mention_response \c03\b[Fritzi]\o Gerufen? Bin da. \c02Probier !raeume\o.

/bot addcmd Fritzi raeume \c03\b[Fritzi]\o #deutschland #nachrichten #dach #technik #netz #computer #wirtschaft #wissenschaft #sport #spiele — \c02zehn Räume auf Deutsch\o, und in jedem passiert etwas.
/bot addcmd Fritzi moin \c03\b[Fritzi]\o \c02Moin\o, {nickname}. Kaffee läuft, Tastatur sauber, der Tag fängt an.
/bot addcmd Fritzi englisch \c03\b[Fritzi]\o Es gibt auch englische Räume, {nickname}: \c02#lobby, #tech, #news\o und mehr. Die Sprache stellst du in der Werkzeugleiste um.
/bot addcmd Fritzi umlaute \c03\b[Fritzi]\o Raumnamen haben keine Umlaute, {nickname} — \c02der Client verlinkt nur ASCII\o. Im Raum selbst schreibst du normal.

/bot join Fritzi #deutschland

# ══════════════════════════════════════════════════════════
#  4. Feed-Bots — einer pro Raum
# ══════════════════════════════════════════════════════════
# Jede Adresse hier unten wurde vom Produktions-Fetcher geholt und vom Parser
# der Anwendung gelesen, bevor sie hier stand. Der erste Abruf veröffentlicht
# die empfangene Seite und merkt sie sich; danach kommt nur noch Neues.
#
# Eine erste Lesung kommt in Schüben, nicht am Stück: Der Flood-Schutz sitzt in
# der Sitzung jedes Lesers und ignoriert automatisch, wer ihn überholt. Nichts
# geht verloren — ein Feed mit Rückstand kommt in unter einer Minute wieder.

# ── Klaus — #deutschland ─────────────────────────────────
# Ohne Begrüßung: In diesem Raum empfängt Fritzi.
/bot create Klaus Reporter im Bereitschaftsdienst
/bot set Klaus language de
/bot set Klaus prefix !
/bot set Klaus cooldown 1000
/bot set Klaus rss_interval 20
/bot set Klaus greeting none
/bot set Klaus farewell none
/bot set Klaus mention_response \c03\b[Klaus]\o Ich lese Tagesschau und Zeit. \c02!quellen\o zeigt die Feeds.
/bot addcmd Klaus quellen \c03\b[Klaus]\o Tagesschau und Die Zeit, \c02alle zwanzig Minuten\o abgerufen.
/bot join Klaus #deutschland
/bot rss add Klaus https://www.tagesschau.de/xml/rss2/ #deutschland
/bot rss add Klaus https://newsfeed.zeit.de/index #deutschland

# ── Greta — #nachrichten ─────────────────────────────────
/bot create Greta Leiterin des Nachrichtentisches
/bot set Greta language de
/bot set Greta prefix !
/bot set Greta cooldown 1000
/bot set Greta rss_interval 20
/bot set Greta greeting \c02\b[Greta]\o Willkommen in #nachrichten, {nickname}. \c14Die Schlagzeilen kommen von allein\o — !quellen sagt woher.
/bot set Greta greeting_delivery private_notice
/bot set Greta greeter_repeat_window 43200
/bot set Greta public_greeting \c02\b[Greta]\o \b{nickname}\o kommt in die Redaktion.
/bot set Greta onboarding_1 \c14\b[{botname}]\o \c10/join #deutschland\o betritt einen Raum · \c10/msg nick\o schreibt privat · \c10/nick name\o ändert deinen.
/bot set Greta onboarding_2 \c14\b[{botname}]\o \c10/part\o verlässt einen Raum · \c10/help\o listet alle Befehle.
/bot set Greta farewell none
/bot set Greta mention_response \c02\b[Greta]\o Ich poste, was der Feed schickt. \c14!quellen\o für die Liste, !erster für den Rest.
/bot addcmd Greta quellen \c02\b[Greta]\o Spiegel, Süddeutsche, FAZ und Deutschlandfunk, \c14alle zwanzig Minuten\o abgerufen.
/bot addcmd Greta erster \c02\b[Greta]\o Der erste Abruf eines Feeds veröffentlicht die aktuelle Seite und merkt sie sich. Danach \c14kommt nur noch Neues\o.
/bot join Greta #nachrichten
/bot rss add Greta https://www.spiegel.de/schlagzeilen/tops/index.rss #nachrichten
/bot rss add Greta https://rss.sueddeutsche.de/rss/Topthemen #nachrichten
/bot rss add Greta https://www.faz.net/rss/aktuell/ #nachrichten
/bot rss add Greta https://www.deutschlandfunk.de/nachrichten-100.rss #nachrichten

# ── Heidi — #dach ────────────────────────────────────────
/bot create Heidi Korrespondentin aus Wien und Zuerich
/bot set Heidi language de
/bot set Heidi prefix !
/bot set Heidi cooldown 1000
/bot set Heidi rss_interval 30
/bot set Heidi greeting \c10\b[Heidi]\o Grüß dich, {nickname}. \c06Der Standard und die NZZ\o landen hier von allein. !quellen für die Liste.
/bot set Heidi greeting_delivery private_notice
/bot set Heidi greeter_repeat_window 43200
/bot set Heidi public_greeting \c10\b[Heidi]\o \b{nickname}\o ist da. Grüß dich.
/bot set Heidi onboarding_1 \c14\b[{botname}]\o \c10/join #deutschland\o betritt einen Raum · \c10/msg nick\o schreibt privat · \c10/nick name\o ändert deinen.
/bot set Heidi onboarding_2 \c14\b[{botname}]\o \c10/part\o verlässt einen Raum · \c10/help\o listet alle Befehle.
/bot set Heidi farewell none
/bot set Heidi mention_response \c10\b[Heidi]\o Wien und Zürich, nicht Berlin. \c06!quellen\o zeigt die beiden Feeds.
/bot addcmd Heidi quellen \c10\b[Heidi]\o Der Standard und NZZ, \c06jede halbe Stunde\o abgerufen.
/bot join Heidi #dach
/bot rss add Heidi https://www.derstandard.at/rss #dach
/bot rss add Heidi https://www.nzz.ch/recent.rss #dach

# ── Werner — #technik ────────────────────────────────────
/bot create Werner Techniktisch mit Kaffeefleck
/bot set Werner language de
/bot set Werner prefix !
/bot set Werner cooldown 1000
/bot set Werner rss_interval 30
/bot set Werner greeting \c12\b[Werner]\o Moin {nickname}. \c10heise und Golem\o kommen hier von allein. !quellen für die Liste, !support vor dem Fragen.
/bot set Werner greeting_delivery private_notice
/bot set Werner greeter_repeat_window 43200
/bot set Werner public_greeting \c12\b[Werner]\o \b{nickname}\o ist da. Moin.
/bot set Werner onboarding_1 \c14\b[{botname}]\o \c10/join #deutschland\o betritt einen Raum · \c10/msg nick\o schreibt privat · \c10/nick name\o ändert deinen.
/bot set Werner onboarding_2 \c14\b[{botname}]\o \c10/part\o verlässt einen Raum · \c10/help\o listet alle Befehle.
/bot set Werner farewell none
/bot set Werner mention_response \c12\b[Werner]\o Zwei Technik-Feeds am Draht. \c10!quellen\o sagt welche.
/bot addcmd Werner quellen \c12\b[Werner]\o heise und Golem, \c10jede halbe Stunde\o abgerufen.
/bot addcmd Werner support \c12\b[Werner]\o Support für ein Projekt gehört zum Projekt, {nickname} — dort antworten die, die es bauen. \c10Hier ist die Kneipe\o.
/bot join Werner #technik
/bot rss add Werner https://www.heise.de/rss/heise-atom.xml #technik
/bot rss add Werner https://www.golem.de/rss.php?feed=RSS2.0 #technik

# ── Lotte — #netz ────────────────────────────────────────
/bot create Lotte Beobachterin der Netzpolitik
/bot set Lotte language de
/bot set Lotte prefix !
/bot set Lotte cooldown 1000
/bot set Lotte rss_interval 45
/bot set Lotte greeting \c13\b[Lotte]\o Hallo {nickname}. \c11netzpolitik.org und t3n\o am Draht — !quellen für die Liste.
/bot set Lotte greeting_delivery private_notice
/bot set Lotte greeter_repeat_window 43200
/bot set Lotte public_greeting \c13\b[Lotte]\o \b{nickname}\o ist eingetroffen.
/bot set Lotte onboarding_1 \c14\b[{botname}]\o \c10/join #deutschland\o betritt einen Raum · \c10/msg nick\o schreibt privat · \c10/nick name\o ändert deinen.
/bot set Lotte onboarding_2 \c14\b[{botname}]\o \c10/part\o verlässt einen Raum · \c10/help\o listet alle Befehle.
/bot set Lotte farewell none
/bot set Lotte mention_response \c13\b[Lotte]\o Digitalpolitik und Plattformen. \c11!quellen\o zeigt den Draht.
/bot addcmd Lotte quellen \c13\b[Lotte]\o netzpolitik.org und t3n, \c11alle 45 Minuten\o abgerufen.
/bot join Lotte #netz
/bot rss add Lotte https://netzpolitik.org/feed/ #netz
/bot rss add Lotte https://t3n.de/rss.xml #netz

# ── Konrad — #computer ───────────────────────────────────
/bot create Konrad Schrauber am Gehaeuse
/bot set Konrad language de
/bot set Konrad prefix !
/bot set Konrad cooldown 1000
/bot set Konrad rss_interval 60
/bot set Konrad greeting \c11\b[Konrad]\o Willkommen, {nickname}. \c14ComputerBase\o am Draht. !quellen für die Liste, !aufruesten bevor du kaufst.
/bot set Konrad greeting_delivery private_notice
/bot set Konrad greeter_repeat_window 43200
/bot set Konrad public_greeting \c11\b[Konrad]\o \b{nickname}\o ist da. Willkommen.
/bot set Konrad onboarding_1 \c14\b[{botname}]\o \c10/join #deutschland\o betritt einen Raum · \c10/msg nick\o schreibt privat · \c10/nick name\o ändert deinen.
/bot set Konrad onboarding_2 \c14\b[{botname}]\o \c10/part\o verlässt einen Raum · \c10/help\o listet alle Befehle.
/bot set Konrad farewell none
/bot set Konrad mention_response \c11\b[Konrad]\o Hardware, Bauteile, Bastelei. \c14!quellen\o zeigt den Draht.
/bot addcmd Konrad quellen \c11\b[Konrad]\o ComputerBase, \c14stündlich\o abgerufen.
/bot addcmd Konrad aufruesten \c11\b[Konrad]\o Vor dem Aufrüsten \c14misst man den Engpass\o, {nickname}. Eine neue Grafikkarte wegen eines schlecht optimierten Spiels ist weggeworfenes Geld.
/bot join Konrad #computer
/bot rss add Konrad https://www.computerbase.de/rss/news.xml #computer

# ── Ilse — #wirtschaft ───────────────────────────────────
/bot create Ilse Beobachterin der Maerkte
/bot set Ilse language de
/bot set Ilse prefix !
/bot set Ilse cooldown 1000
/bot set Ilse rss_interval 30
/bot set Ilse greeting \c07\b[Ilse]\o Hallo {nickname}. \c02Handelsblatt und WirtschaftsWoche\o am Draht — !quellen für die Liste, !hinweis vorm Glauben.
/bot set Ilse greeting_delivery private_notice
/bot set Ilse greeter_repeat_window 43200
/bot set Ilse public_greeting \c07\b[Ilse]\o \b{nickname}\o kommt dazu.
/bot set Ilse onboarding_1 \c14\b[{botname}]\o \c10/join #deutschland\o betritt einen Raum · \c10/msg nick\o schreibt privat · \c10/nick name\o ändert deinen.
/bot set Ilse onboarding_2 \c14\b[{botname}]\o \c10/part\o verlässt einen Raum · \c10/help\o listet alle Befehle.
/bot set Ilse farewell none
/bot set Ilse mention_response \c07\b[Ilse]\o Zwei Wirtschafts-Feeds. \c02!quellen\o sagt welche.
/bot addcmd Ilse quellen \c07\b[Ilse]\o Handelsblatt und WirtschaftsWoche, \c02jede halbe Stunde\o abgerufen.
/bot addcmd Ilse hinweis \c07\b[Ilse]\o Eine Schlagzeile ist keine Empfehlung, {nickname}. \c02Ich lese Feeds\o, keine Kristallkugel.
/bot join Ilse #wirtschaft
/bot rss add Ilse https://www.handelsblatt.com/contentexport/feed/schlagzeilen #wirtschaft
/bot rss add Ilse https://www.wiwo.de/contentexport/feed/rss/schlagzeilen #wirtschaft

# ── Otto — #wissenschaft ─────────────────────────────────
/bot create Otto Huter der Beobachtungen
/bot set Otto language de
/bot set Otto prefix !
/bot set Otto cooldown 1000
/bot set Otto rss_interval 60
/bot set Otto greeting \c06\b[Otto]\o Willkommen, {nickname}. \c13Spektrum und wissenschaft.de\o kommen stündlich. !quellen für die Liste.
/bot set Otto greeting_delivery private_notice
/bot set Otto greeter_repeat_window 43200
/bot set Otto public_greeting \c06\b[Otto]\o \b{nickname}\o ist da. Willkommen.
/bot set Otto onboarding_1 \c14\b[{botname}]\o \c10/join #deutschland\o betritt einen Raum · \c10/msg nick\o schreibt privat · \c10/nick name\o ändert deinen.
/bot set Otto onboarding_2 \c14\b[{botname}]\o \c10/part\o verlässt einen Raum · \c10/help\o listet alle Befehle.
/bot set Otto farewell none
/bot set Otto mention_response \c06\b[Otto]\o Wissenschaft ohne Bezahlschranke. \c13!quellen\o zeigt den Draht.
/bot addcmd Otto quellen \c06\b[Otto]\o Spektrum und wissenschaft.de, \c13stündlich\o abgerufen.
/bot join Otto #wissenschaft
/bot rss add Otto https://www.spektrum.de/alias/rss/spektrum-de-rss-feed/996406 #wissenschaft
/bot rss add Otto https://www.wissenschaft.de/feed/ #wissenschaft

# ── Uwe — #sport ─────────────────────────────────────────
/bot create Uwe Chronist von der Tribuene
/bot set Uwe language de
/bot set Uwe prefix !
/bot set Uwe cooldown 1000
/bot set Uwe rss_interval 20
/bot set Uwe greeting \c09\b[Uwe]\o Servus {nickname}! \c03kicker und Sportschau\o am Draht. !quellen für die Liste, !verein wenn du drauf bestehst.
/bot set Uwe greeting_delivery private_notice
/bot set Uwe greeter_repeat_window 43200
/bot set Uwe public_greeting \c09\b[Uwe]\o \b{nickname}\o läuft ein.
/bot set Uwe onboarding_1 \c14\b[{botname}]\o \c10/join #deutschland\o betritt einen Raum · \c10/msg nick\o schreibt privat · \c10/nick name\o ändert deinen.
/bot set Uwe onboarding_2 \c14\b[{botname}]\o \c10/part\o verlässt einen Raum · \c10/help\o listet alle Befehle.
/bot set Uwe farewell none
/bot set Uwe mention_response \c09\b[Uwe]\o Der Ball rollt. \c03!quellen\o sagt, was ich lese.
/bot addcmd Uwe quellen \c09\b[Uwe]\o kicker und Sportschau, \c03alle zwanzig Minuten\o abgerufen.
/bot addcmd Uwe verein \c09\b[Uwe]\o Meinen sage ich nicht, {nickname}. \c03Ein Bot mit Verein\o verliert beim ersten Derby den halben Raum.
/bot join Uwe #sport
/bot rss add Uwe https://newsfeed.kicker.de/news/aktuell #sport
/bot rss add Uwe https://www.sportschau.de/index~rss2.xml #sport

# ── Jonas — #spiele ──────────────────────────────────────
/bot create Jonas Betreiber der Spielhalle
/bot set Jonas language de
/bot set Jonas prefix !
/bot set Jonas cooldown 1000
/bot set Jonas rss_interval 45
/bot set Jonas greeting \c12\b[Jonas]\o Rein mit dir, {nickname}! \c10Eurogamer.de\o am Draht, und das Menü Games öffnet 18 Klassiker im Browser. !quellen, !spielen.
/bot set Jonas greeting_delivery private_notice
/bot set Jonas greeter_repeat_window 43200
/bot set Jonas public_greeting \c12\b[Jonas]\o \b{nickname}\o ist im Spiel.
/bot set Jonas onboarding_1 \c14\b[{botname}]\o \c10/join #deutschland\o betritt einen Raum · \c10/msg nick\o schreibt privat · \c10/nick name\o ändert deinen.
/bot set Jonas onboarding_2 \c14\b[{botname}]\o \c10/part\o verlässt einen Raum · \c10/help\o listet alle Befehle.
/bot set Jonas farewell none
/bot set Jonas mention_response \c12\b[Jonas]\o Spielenachrichten bringe ich. \c10!spielen\o erklärt, wie hier gespielt wird.
/bot addcmd Jonas quellen \c12\b[Jonas]\o Eurogamer.de, \c10alle 45 Minuten\o abgerufen.
/bot addcmd Jonas spielen \c12\b[Jonas]\o Oben im Menü \c10Games\o, {nickname}: DOOM, Quake, Wolfenstein und sechs ScummVM-Abenteuer, alles im Browser.
/bot join Jonas #spiele
/bot rss add Jonas https://www.eurogamer.de/feed #spiele

# ══════════════════════════════════════════════════════════
#  5. Room pictures
# ══════════════════════════════════════════════════════════
# Each room's pictures, drawn by its greeter above the welcome, privately, for
# whoever arrives: a visitor every time, a member with the private welcome.
# One numbered line per command — 5 is line 5 of the first picture, 2.5 of the
# second; everything after the | is the line as drawn, its colours as escapes.
# Written by scripts/provisioning/room_art.py, where the drawings are kept as
# rows of letters: change a picture there and run it with --write, never here.

/bot art Fritzi #deutschland 1 |\c01,01                                    \o
/bot art Fritzi #deutschland 2 |\c01,01  \c00,00                      \c01,01            \o
/bot art Fritzi #deutschland 3 |\c01,01  \c00,00                      \c01,01            \o
/bot art Fritzi #deutschland 4 |\c01,01  \c00,00    \c01,01  \c00,00    \c01,01  \c00,00    \c01,01  \c00,00    \c01,01            \o
/bot art Fritzi #deutschland 5 |\c01,01  \c00,00                      \c01,01            \o
/bot art Fritzi #deutschland 6 |\c01,01      \c00,00    \c01,01      \c13,13                  \c01,01  \o
/bot art Fritzi #deutschland 7 |\c01,01      \c00,00  \c01,01        \c13,13  \c01,01  \c13,13    \c01,01  \c13,13    \c01,01  \c13,13  \c01,01  \o
/bot art Fritzi #deutschland 8 |\c01,01                \c13,13                  \c01,01  \o
/bot art Fritzi #deutschland 9 |\c01,01                            \c13,13    \c01,01    \o
/bot art Fritzi #deutschland 10 |\c01,01                              \c13,13  \c01,01    \o
/bot art Fritzi #deutschland 11 |\c01,01                                    \o
/bot art Fritzi #deutschland 12 |\c00,01            #deutschland            \o
/bot art Fritzi #deutschland 13 |\c01,01                                    \o
/bot art Fritzi #deutschland 2.1 |\c01,01                                    \o
/bot art Fritzi #deutschland 2.2 |\c14,14                                    \o
/bot art Fritzi #deutschland 2.3 |\c14,14  \c01,01                                \c14,14  \o
/bot art Fritzi #deutschland 2.4 |\c14,14  \c01,01                                \c14,14  \o
/bot art Fritzi #deutschland 2.5 |\c14,14  \c01,01                                \c14,14  \o
/bot art Fritzi #deutschland 2.6 |\c14,14  \c04,04                                \c14,14  \o
/bot art Fritzi #deutschland 2.7 |\c14,14  \c04,04                                \c14,14  \o
/bot art Fritzi #deutschland 2.8 |\c14,14  \c04,04                                \c14,14  \o
/bot art Fritzi #deutschland 2.9 |\c14,14  \c04,04                                \c14,14  \o
/bot art Fritzi #deutschland 2.10 |\c14,14  \c08,08                                \c14,14  \o
/bot art Fritzi #deutschland 2.11 |\c14,14  \c08,08                                \c14,14  \o
/bot art Fritzi #deutschland 2.12 |\c14,14  \c08,08                                \c14,14  \o
/bot art Fritzi #deutschland 2.13 |\c14,14                                    \o
/bot art Fritzi #deutschland 2.14 |\c01,01                                    \o

/bot art Greta #nachrichten 1 |\c01,01                                    \o
/bot art Greta #nachrichten 2 |\c01,01    \c00,00                            \c01,01    \o
/bot art Greta #nachrichten 3 |\c01,01    \c00,00  \c14,14                        \c00,00  \c01,01    \o
/bot art Greta #nachrichten 4 |\c01,01    \c00,00                            \c01,01    \o
/bot art Greta #nachrichten 5 |\c01,01    \c00,00  \c12,12          \c00,00  \c14,14            \c00,00  \c01,01    \o
/bot art Greta #nachrichten 6 |\c01,01    \c00,00  \c12,12          \c00,00                \c01,01    \o
/bot art Greta #nachrichten 7 |\c01,01    \c00,00  \c12,12          \c00,00  \c14,14            \c00,00  \c01,01    \o
/bot art Greta #nachrichten 8 |\c01,01    \c00,00                            \c01,01    \o
/bot art Greta #nachrichten 9 |\c01,01    \c00,00  \c14,14            \c00,00  \c14,14          \c00,00  \c01,01    \o
/bot art Greta #nachrichten 10 |\c01,01    \c00,00                            \c01,01    \o
/bot art Greta #nachrichten 11 |\c01,01                                    \o
/bot art Greta #nachrichten 12 |\c00,01            #nachrichten            \o
/bot art Greta #nachrichten 13 |\c01,01                                    \o
/bot art Greta #nachrichten 2.1 |\c01,01                                    \o
/bot art Greta #nachrichten 2.2 |\c14,14                                    \o
/bot art Greta #nachrichten 2.3 |\c14,14  \c01,01                                \c14,14  \o
/bot art Greta #nachrichten 2.4 |\c14,14  \c01,01                                \c14,14  \o
/bot art Greta #nachrichten 2.5 |\c14,14  \c01,01                                \c14,14  \o
/bot art Greta #nachrichten 2.6 |\c14,14  \c04,04                                \c14,14  \o
/bot art Greta #nachrichten 2.7 |\c14,14  \c04,04                                \c14,14  \o
/bot art Greta #nachrichten 2.8 |\c14,14  \c04,04                                \c14,14  \o
/bot art Greta #nachrichten 2.9 |\c14,14  \c04,04                                \c14,14  \o
/bot art Greta #nachrichten 2.10 |\c14,14  \c08,08                                \c14,14  \o
/bot art Greta #nachrichten 2.11 |\c14,14  \c08,08                                \c14,14  \o
/bot art Greta #nachrichten 2.12 |\c14,14  \c08,08                                \c14,14  \o
/bot art Greta #nachrichten 2.13 |\c14,14                                    \o
/bot art Greta #nachrichten 2.14 |\c01,01                                    \o

/bot art Heidi #dach 1 |\c01,01                                    \o
/bot art Heidi #dach 2 |\c01,01    \c00,00                            \c01,01    \o
/bot art Heidi #dach 3 |\c01,01    \c00,00  \c14,14                        \c00,00  \c01,01    \o
/bot art Heidi #dach 4 |\c01,01    \c00,00                            \c01,01    \o
/bot art Heidi #dach 5 |\c01,01    \c00,00  \c12,12          \c00,00  \c14,14            \c00,00  \c01,01    \o
/bot art Heidi #dach 6 |\c01,01    \c00,00  \c12,12          \c00,00                \c01,01    \o
/bot art Heidi #dach 7 |\c01,01    \c00,00  \c12,12          \c00,00  \c14,14            \c00,00  \c01,01    \o
/bot art Heidi #dach 8 |\c01,01    \c00,00                            \c01,01    \o
/bot art Heidi #dach 9 |\c01,01    \c00,00  \c14,14            \c00,00  \c14,14          \c00,00  \c01,01    \o
/bot art Heidi #dach 10 |\c01,01    \c00,00                            \c01,01    \o
/bot art Heidi #dach 11 |\c01,01                                    \o
/bot art Heidi #dach 12 |\c00,01               #dach                \o
/bot art Heidi #dach 13 |\c01,01                                    \o
/bot art Heidi #dach 2.1 |\c01,01                                    \o
/bot art Heidi #dach 2.2 |\c14,14                                    \o
/bot art Heidi #dach 2.3 |\c14,14  \c01,01                                \c14,14  \o
/bot art Heidi #dach 2.4 |\c14,14  \c01,01                                \c14,14  \o
/bot art Heidi #dach 2.5 |\c14,14  \c01,01                                \c14,14  \o
/bot art Heidi #dach 2.6 |\c14,14  \c04,04                                \c14,14  \o
/bot art Heidi #dach 2.7 |\c14,14  \c04,04                                \c14,14  \o
/bot art Heidi #dach 2.8 |\c14,14  \c04,04                                \c14,14  \o
/bot art Heidi #dach 2.9 |\c14,14  \c04,04                                \c14,14  \o
/bot art Heidi #dach 2.10 |\c14,14  \c08,08                                \c14,14  \o
/bot art Heidi #dach 2.11 |\c14,14  \c08,08                                \c14,14  \o
/bot art Heidi #dach 2.12 |\c14,14  \c08,08                                \c14,14  \o
/bot art Heidi #dach 2.13 |\c14,14                                    \o
/bot art Heidi #dach 2.14 |\c01,01                                    \o

/bot art Werner #technik 1 |\c01,01                                    \o
/bot art Werner #technik 2 |\c01,01        \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01          \o
/bot art Werner #technik 3 |\c01,01      \c14,14                      \c01,01        \o
/bot art Werner #technik 4 |\c01,01    \c15,15  \c14,14                      \c15,15  \c01,01      \o
/bot art Werner #technik 5 |\c01,01      \c14,14      \c11,11          \c14,14      \c01,01        \o
/bot art Werner #technik 6 |\c01,01    \c15,15  \c14,14      \c11,11          \c14,14      \c15,15  \c01,01      \o
/bot art Werner #technik 7 |\c01,01      \c14,14      \c11,11          \c14,14      \c01,01        \o
/bot art Werner #technik 8 |\c01,01    \c15,15  \c14,14                      \c15,15  \c01,01      \o
/bot art Werner #technik 9 |\c01,01      \c14,14                      \c01,01        \o
/bot art Werner #technik 10 |\c01,01        \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01          \o
/bot art Werner #technik 11 |\c01,01                                    \o
/bot art Werner #technik 12 |\c11,01              #technik              \o
/bot art Werner #technik 13 |\c01,01                                    \o
/bot art Werner #technik 2.1 |\c01,01                                    \o
/bot art Werner #technik 2.2 |\c14,14                                    \o
/bot art Werner #technik 2.3 |\c14,14  \c01,01                                \c14,14  \o
/bot art Werner #technik 2.4 |\c14,14  \c01,01                                \c14,14  \o
/bot art Werner #technik 2.5 |\c14,14  \c01,01                                \c14,14  \o
/bot art Werner #technik 2.6 |\c14,14  \c04,04                                \c14,14  \o
/bot art Werner #technik 2.7 |\c14,14  \c04,04                                \c14,14  \o
/bot art Werner #technik 2.8 |\c14,14  \c04,04                                \c14,14  \o
/bot art Werner #technik 2.9 |\c14,14  \c04,04                                \c14,14  \o
/bot art Werner #technik 2.10 |\c14,14  \c08,08                                \c14,14  \o
/bot art Werner #technik 2.11 |\c14,14  \c08,08                                \c14,14  \o
/bot art Werner #technik 2.12 |\c14,14  \c08,08                                \c14,14  \o
/bot art Werner #technik 2.13 |\c14,14                                    \o
/bot art Werner #technik 2.14 |\c01,01                                    \o

/bot art Lotte #netz 1 |\c01,01                                    \o
/bot art Lotte #netz 2 |\c01,01        \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01          \o
/bot art Lotte #netz 3 |\c01,01      \c14,14                      \c01,01        \o
/bot art Lotte #netz 4 |\c01,01    \c15,15  \c14,14                      \c15,15  \c01,01      \o
/bot art Lotte #netz 5 |\c01,01      \c14,14      \c11,11          \c14,14      \c01,01        \o
/bot art Lotte #netz 6 |\c01,01    \c15,15  \c14,14      \c11,11          \c14,14      \c15,15  \c01,01      \o
/bot art Lotte #netz 7 |\c01,01      \c14,14      \c11,11          \c14,14      \c01,01        \o
/bot art Lotte #netz 8 |\c01,01    \c15,15  \c14,14                      \c15,15  \c01,01      \o
/bot art Lotte #netz 9 |\c01,01      \c14,14                      \c01,01        \o
/bot art Lotte #netz 10 |\c01,01        \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01          \o
/bot art Lotte #netz 11 |\c01,01                                    \o
/bot art Lotte #netz 12 |\c11,01               #netz                \o
/bot art Lotte #netz 13 |\c01,01                                    \o
/bot art Lotte #netz 2.1 |\c01,01                                    \o
/bot art Lotte #netz 2.2 |\c14,14                                    \o
/bot art Lotte #netz 2.3 |\c14,14  \c01,01                                \c14,14  \o
/bot art Lotte #netz 2.4 |\c14,14  \c01,01                                \c14,14  \o
/bot art Lotte #netz 2.5 |\c14,14  \c01,01                                \c14,14  \o
/bot art Lotte #netz 2.6 |\c14,14  \c04,04                                \c14,14  \o
/bot art Lotte #netz 2.7 |\c14,14  \c04,04                                \c14,14  \o
/bot art Lotte #netz 2.8 |\c14,14  \c04,04                                \c14,14  \o
/bot art Lotte #netz 2.9 |\c14,14  \c04,04                                \c14,14  \o
/bot art Lotte #netz 2.10 |\c14,14  \c08,08                                \c14,14  \o
/bot art Lotte #netz 2.11 |\c14,14  \c08,08                                \c14,14  \o
/bot art Lotte #netz 2.12 |\c14,14  \c08,08                                \c14,14  \o
/bot art Lotte #netz 2.13 |\c14,14                                    \o
/bot art Lotte #netz 2.14 |\c01,01                                    \o

/bot art Konrad #computer 1 |\c01,01                                    \o
/bot art Konrad #computer 2 |\c01,01        \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01          \o
/bot art Konrad #computer 3 |\c01,01      \c14,14                      \c01,01        \o
/bot art Konrad #computer 4 |\c01,01    \c15,15  \c14,14                      \c15,15  \c01,01      \o
/bot art Konrad #computer 5 |\c01,01      \c14,14      \c11,11          \c14,14      \c01,01        \o
/bot art Konrad #computer 6 |\c01,01    \c15,15  \c14,14      \c11,11          \c14,14      \c15,15  \c01,01      \o
/bot art Konrad #computer 7 |\c01,01      \c14,14      \c11,11          \c14,14      \c01,01        \o
/bot art Konrad #computer 8 |\c01,01    \c15,15  \c14,14                      \c15,15  \c01,01      \o
/bot art Konrad #computer 9 |\c01,01      \c14,14                      \c01,01        \o
/bot art Konrad #computer 10 |\c01,01        \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01          \o
/bot art Konrad #computer 11 |\c01,01                                    \o
/bot art Konrad #computer 12 |\c11,01             #computer              \o
/bot art Konrad #computer 13 |\c01,01                                    \o
/bot art Konrad #computer 2.1 |\c01,01                                    \o
/bot art Konrad #computer 2.2 |\c14,14                                    \o
/bot art Konrad #computer 2.3 |\c14,14  \c01,01                                \c14,14  \o
/bot art Konrad #computer 2.4 |\c14,14  \c01,01                                \c14,14  \o
/bot art Konrad #computer 2.5 |\c14,14  \c01,01                                \c14,14  \o
/bot art Konrad #computer 2.6 |\c14,14  \c04,04                                \c14,14  \o
/bot art Konrad #computer 2.7 |\c14,14  \c04,04                                \c14,14  \o
/bot art Konrad #computer 2.8 |\c14,14  \c04,04                                \c14,14  \o
/bot art Konrad #computer 2.9 |\c14,14  \c04,04                                \c14,14  \o
/bot art Konrad #computer 2.10 |\c14,14  \c08,08                                \c14,14  \o
/bot art Konrad #computer 2.11 |\c14,14  \c08,08                                \c14,14  \o
/bot art Konrad #computer 2.12 |\c14,14  \c08,08                                \c14,14  \o
/bot art Konrad #computer 2.13 |\c14,14                                    \o
/bot art Konrad #computer 2.14 |\c01,01                                    \o

/bot art Ilse #wirtschaft 1 |\c01,01                                    \o
/bot art Ilse #wirtschaft 2 |\c01,01    \c08,08        \c01,01                \c09,09    \c01,01    \o
/bot art Ilse #wirtschaft 3 |\c01,01  \c08,08    \c07,07    \c08,08    \c01,01              \c09,09    \c01,01    \o
/bot art Ilse #wirtschaft 4 |\c01,01    \c08,08        \c01,01        \c09,09    \c01,01    \c09,09    \c01,01    \o
/bot art Ilse #wirtschaft 5 |\c01,01                    \c09,09    \c01,01    \c09,09    \c01,01    \o
/bot art Ilse #wirtschaft 6 |\c01,01            \c09,09    \c01,01    \c09,09    \c01,01    \c09,09    \c01,01    \o
/bot art Ilse #wirtschaft 7 |\c01,01    \c09,09    \c01,01    \c09,09    \c01,01    \c09,09    \c01,01    \c09,09    \c01,01    \o
/bot art Ilse #wirtschaft 8 |\c14,14                                    \o
/bot art Ilse #wirtschaft 9 |\c01,01                                    \o
/bot art Ilse #wirtschaft 10 |\c08,01            #wirtschaft             \o
/bot art Ilse #wirtschaft 11 |\c01,01                                    \o
/bot art Ilse #wirtschaft 2.1 |\c01,01                                    \o
/bot art Ilse #wirtschaft 2.2 |\c14,14                                    \o
/bot art Ilse #wirtschaft 2.3 |\c14,14  \c01,01                                \c14,14  \o
/bot art Ilse #wirtschaft 2.4 |\c14,14  \c01,01                                \c14,14  \o
/bot art Ilse #wirtschaft 2.5 |\c14,14  \c01,01                                \c14,14  \o
/bot art Ilse #wirtschaft 2.6 |\c14,14  \c04,04                                \c14,14  \o
/bot art Ilse #wirtschaft 2.7 |\c14,14  \c04,04                                \c14,14  \o
/bot art Ilse #wirtschaft 2.8 |\c14,14  \c04,04                                \c14,14  \o
/bot art Ilse #wirtschaft 2.9 |\c14,14  \c04,04                                \c14,14  \o
/bot art Ilse #wirtschaft 2.10 |\c14,14  \c08,08                                \c14,14  \o
/bot art Ilse #wirtschaft 2.11 |\c14,14  \c08,08                                \c14,14  \o
/bot art Ilse #wirtschaft 2.12 |\c14,14  \c08,08                                \c14,14  \o
/bot art Ilse #wirtschaft 2.13 |\c14,14                                    \o
/bot art Ilse #wirtschaft 2.14 |\c01,01                                    \o

/bot art Otto #wissenschaft 1 |\c01,01                                    \o
/bot art Otto #wissenschaft 2 |\c01,01    \c00,00  \c01,01                      \c00,00  \c01,01      \o
/bot art Otto #wissenschaft 3 |\c01,01              \c07,07        \c01,01              \o
/bot art Otto #wissenschaft 4 |\c01,01          \c07,07                \c01,01          \o
/bot art Otto #wissenschaft 5 |\c01,01    \c15,15    \c01,01  \c07,07                \c01,01  \c15,15    \c01,01    \o
/bot art Otto #wissenschaft 6 |\c01,01        \c15,15                    \c01,01        \o
/bot art Otto #wissenschaft 7 |\c01,01          \c07,07                \c01,01          \o
/bot art Otto #wissenschaft 8 |\c01,01              \c07,07        \c01,01              \o
/bot art Otto #wissenschaft 9 |\c00,00  \c01,01                            \c00,00  \c01,01    \o
/bot art Otto #wissenschaft 10 |\c01,01                                    \o
/bot art Otto #wissenschaft 11 |\c07,01           #wissenschaft            \o
/bot art Otto #wissenschaft 12 |\c01,01                                    \o
/bot art Otto #wissenschaft 2.1 |\c01,01                                    \o
/bot art Otto #wissenschaft 2.2 |\c14,14                                    \o
/bot art Otto #wissenschaft 2.3 |\c14,14  \c01,01                                \c14,14  \o
/bot art Otto #wissenschaft 2.4 |\c14,14  \c01,01                                \c14,14  \o
/bot art Otto #wissenschaft 2.5 |\c14,14  \c01,01                                \c14,14  \o
/bot art Otto #wissenschaft 2.6 |\c14,14  \c04,04                                \c14,14  \o
/bot art Otto #wissenschaft 2.7 |\c14,14  \c04,04                                \c14,14  \o
/bot art Otto #wissenschaft 2.8 |\c14,14  \c04,04                                \c14,14  \o
/bot art Otto #wissenschaft 2.9 |\c14,14  \c04,04                                \c14,14  \o
/bot art Otto #wissenschaft 2.10 |\c14,14  \c08,08                                \c14,14  \o
/bot art Otto #wissenschaft 2.11 |\c14,14  \c08,08                                \c14,14  \o
/bot art Otto #wissenschaft 2.12 |\c14,14  \c08,08                                \c14,14  \o
/bot art Otto #wissenschaft 2.13 |\c14,14                                    \o
/bot art Otto #wissenschaft 2.14 |\c01,01                                    \o

/bot art Uwe #sport 1 |\c01,01                                    \o
/bot art Uwe #sport 2 |\c01,01            \c00,00            \c01,01            \o
/bot art Uwe #sport 3 |\c01,01        \c00,00        \c14,14    \c00,00        \c01,01        \o
/bot art Uwe #sport 4 |\c01,01      \c00,00        \c14,14        \c00,00        \c01,01      \o
/bot art Uwe #sport 5 |\c01,01    \c00,00  \c14,14    \c00,00      \c14,14    \c00,00      \c14,14    \c00,00  \c01,01    \o
/bot art Uwe #sport 6 |\c01,01    \c00,00  \c14,14  \c00,00                    \c14,14  \c00,00  \c01,01    \o
/bot art Uwe #sport 7 |\c01,01    \c00,00        \c14,14  \c00,00        \c14,14  \c00,00        \c01,01    \o
/bot art Uwe #sport 8 |\c01,01      \c00,00    \c14,14      \c00,00    \c14,14      \c00,00    \c01,01      \o
/bot art Uwe #sport 9 |\c01,01        \c00,00                    \c01,01        \o
/bot art Uwe #sport 10 |\c01,01            \c00,00            \c01,01            \o
/bot art Uwe #sport 11 |\c01,01                                    \o
/bot art Uwe #sport 12 |\c00,01               #sport               \o
/bot art Uwe #sport 13 |\c01,01                                    \o
/bot art Uwe #sport 2.1 |\c01,01                                    \o
/bot art Uwe #sport 2.2 |\c14,14                                    \o
/bot art Uwe #sport 2.3 |\c14,14  \c01,01                                \c14,14  \o
/bot art Uwe #sport 2.4 |\c14,14  \c01,01                                \c14,14  \o
/bot art Uwe #sport 2.5 |\c14,14  \c01,01                                \c14,14  \o
/bot art Uwe #sport 2.6 |\c14,14  \c04,04                                \c14,14  \o
/bot art Uwe #sport 2.7 |\c14,14  \c04,04                                \c14,14  \o
/bot art Uwe #sport 2.8 |\c14,14  \c04,04                                \c14,14  \o
/bot art Uwe #sport 2.9 |\c14,14  \c04,04                                \c14,14  \o
/bot art Uwe #sport 2.10 |\c14,14  \c08,08                                \c14,14  \o
/bot art Uwe #sport 2.11 |\c14,14  \c08,08                                \c14,14  \o
/bot art Uwe #sport 2.12 |\c14,14  \c08,08                                \c14,14  \o
/bot art Uwe #sport 2.13 |\c14,14                                    \o
/bot art Uwe #sport 2.14 |\c01,01                                    \o

/bot art Jonas #spiele 1 |\c01,01                                    \o
/bot art Jonas #spiele 2 |\c01,01    \c06,06        \c01,01            \c06,06        \c01,01    \o
/bot art Jonas #spiele 3 |\c01,01  \c06,06                                \c01,01  \o
/bot art Jonas #spiele 4 |\c01,01  \c06,06    \c00,00  \c06,06                  \c04,04  \c06,06      \c01,01  \o
/bot art Jonas #spiele 5 |\c01,01  \c06,06  \c00,00      \c06,06              \c08,08  \c06,06  \c04,04  \c06,06    \c01,01  \o
/bot art Jonas #spiele 6 |\c01,01  \c06,06    \c00,00  \c06,06                  \c08,08  \c06,06      \c01,01  \o
/bot art Jonas #spiele 7 |\c01,01  \c06,06            \c01,01        \c06,06            \c01,01  \o
/bot art Jonas #spiele 8 |\c01,01    \c06,06        \c01,01            \c06,06        \c01,01    \o
/bot art Jonas #spiele 9 |\c01,01                                    \o
/bot art Jonas #spiele 10 |\c13,01              #spiele               \o
/bot art Jonas #spiele 11 |\c01,01                                    \o
/bot art Jonas #spiele 2.1 |\c01,01                                    \o
/bot art Jonas #spiele 2.2 |\c14,14                                    \o
/bot art Jonas #spiele 2.3 |\c14,14  \c01,01                                \c14,14  \o
/bot art Jonas #spiele 2.4 |\c14,14  \c01,01                                \c14,14  \o
/bot art Jonas #spiele 2.5 |\c14,14  \c01,01                                \c14,14  \o
/bot art Jonas #spiele 2.6 |\c14,14  \c04,04                                \c14,14  \o
/bot art Jonas #spiele 2.7 |\c14,14  \c04,04                                \c14,14  \o
/bot art Jonas #spiele 2.8 |\c14,14  \c04,04                                \c14,14  \o
/bot art Jonas #spiele 2.9 |\c14,14  \c04,04                                \c14,14  \o
/bot art Jonas #spiele 2.10 |\c14,14  \c08,08                                \c14,14  \o
/bot art Jonas #spiele 2.11 |\c14,14  \c08,08                                \c14,14  \o
/bot art Jonas #spiele 2.12 |\c14,14  \c08,08                                \c14,14  \o
/bot art Jonas #spiele 2.13 |\c14,14                                    \o
/bot art Jonas #spiele 2.14 |\c01,01                                    \o
# ── end of the room pictures ──
```

---

## Verification

```
/bot list
/bot info Wachtmeister
/admin channel list
```

`!Klaus rss list` in `#deutschland` shows what a bot actually stored — the check
that matters after a paste.

## Channel reference

| channel | category | host / wire bot | feeds |
|---|---|---|---|
| `#deutschland` | `social` | **Fritzi**, Klaus | Tagesschau, Die Zeit |
| `#nachrichten` | `news` | **Greta** | Spiegel, SZ, FAZ, Deutschlandfunk |
| `#dach` | `news` | **Heidi** | Der Standard, NZZ |
| `#technik` | `tech` | **Werner** | heise, Golem |
| `#netz` | `tech` | **Lotte** | netzpolitik.org, t3n |
| `#computer` | `tech` | **Konrad** | ComputerBase |
| `#wirtschaft` | `money` | **Ilse** | Handelsblatt, WirtschaftsWoche |
| `#wissenschaft` | `science` | **Otto** | Spektrum, wissenschaft.de |
| `#sport` | `sports` | **Uwe** | kicker, Sportschau |
| `#spiele` | `games` | **Jonas** | Eurogamer.de |

**Wachtmeister** stands in all ten and greets in none of them. All channels are `+tn` and are marked German (`/cs language de`).
Every bot is marked German too: `/bot set <Bot> language de` follows its
`/bot create` and draws the same flag beside its nickname.
Every room also says what it is about: the `category` column is the
`/cs category` that follows its `/cs language`, and draws a subject plaque beside
the flag.

Room names carry no umlauts: the client only linkifies `[a-zA-Z][a-zA-Z0-9_-]*`,
so `#räume` would be typed and never clickable. Everything inside a room is
written properly.
