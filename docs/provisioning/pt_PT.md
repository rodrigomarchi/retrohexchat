# RetroHexChat — Portuguese (Portugal) Rooms — `pt_PT`

Ten channels, twelve bots, eighteen verified feeds. Documentation in English for
the operator; every line a user reads is in European Portuguese.

Separate from `pt_BR` on purpose. The two variants share a grammar and almost no
newsroom: a Brazilian reading `#portugal` gets Lisbon municipal politics, a
Portuguese reader in `#brasil` gets the Brazilian league. Splitting the rooms
costs nothing here — the feeds were already distinct — and a room whose wire is
foreign to the reader is a room they leave.

## Prerequisite

Run [`en.md`](en.md) first. Paste the block below into the Admin Console in one
shot, logged in as an admin who has `/identify`-ed.

## Full script

```
# ══════════════════════════════════════════════════════════
#  RetroHexChat — Setup pt_PT
#  10 canais · 12 bots · feeds verificados um a um
# ══════════════════════════════════════════════════════════

# ── 1. Canais ────────────────────────────────────────────

/join #portugal
/cs register
/cs language pt_PT
/cs category social
/topic Canal português — conversa à portuguesa. Entra, senta-te, o café é por conta da casa.
/mode +tn

/join #actualidade
/cs register
/cs language pt_PT
/cs category news
/topic Actualidade — Observador e SAPO 24 directamente do feed. !Duarte fontes mostra de onde vem.
/mode +tn

/join #ultimahora
/cs register
/cs language pt_PT
/cs category news
/topic Última hora — Notícias ao Minuto e TVI. Chega primeiro aqui, contexto vem depois no #actualidade.
/mode +tn

/join #informatica
/cs register
/cs language pt_PT
/cs category tech
/topic Informática — SAPO Tek e Pplware no fio. Suporte de projecto é com o projecto; aqui é conversa.
/mode +tn

/join #gadgets
/cs register
/cs language pt_PT
/cs category tech
/topic Gadgets — 4gnews e Leak. Telemóveis, relógios e coisas que não precisas mas queres.
/mode +tn

/join #negocios
/cs register
/cs language pt_PT
/cs category money
/topic Negócios — ECO e Jornal de Negócios. !Afonso fontes lista os feeds.
/mode +tn

/join #bolsa
/cs register
/cs language pt_PT
/cs category money
/topic Bolsa — Dinheiro Vivo no fio. Manchete não é conselho de investimento.
/mode +tn

/join #desporto
/cs register
/cs language pt_PT
/cs category sports
/topic Desporto — Record e Mais Futebol. Bola, tabela e a discussão do costume.
/mode +tn

/join #cultura
/cs register
/cs language pt_PT
/cs category culture
/topic Cultura — Visão e Sábado. Livros, cinema, exposições e o que anda a dar.
/mode +tn

/join #natureza
/cs register
/cs language pt_PT
/cs category science
/topic Natureza — Wilder no fio. Aves, plantas, bichos e o território que os aguenta.
/mode +tn

# ══════════════════════════════════════════════════════════
#  2. Sentinela — moderação, todos os canais
# ══════════════════════════════════════════════════════════
/bot create Sentinela Responsavel pela ordem nas salas
/bot set Sentinela language pt_PT
/bot set Sentinela prefix !
/bot set Sentinela cooldown 1000
/bot set Sentinela mod_action warn
/bot set Sentinela mod_spam 5
/bot set Sentinela mod_flood 8
/bot set Sentinela mod_warn \c04\b[Sentinela]\o Calma, {nickname}. \c05Educação primeiro\o — isto aqui é uma sala, não um comício.
/bot set Sentinela greeting none
/bot set Sentinela farewell none
/bot set Sentinela mention_response \c04\b[Sentinela]\o Estou atento. \c05Sempre atento\o. Porta-te bem e damo-nos lindamente.

/bot addcmd Sentinela regras \c04\b[Sentinela]\o Versão curta: \c05não sejas parvo\o. Versão longa: não há versão longa.
/bot addcmd Sentinela denuncia \c04\b[Sentinela]\o Viste algo estranho? \c05Fala com um admin\o. Eu trato do automático, as pessoas tratam do resto.

/bot join Sentinela #portugal
/bot join Sentinela #actualidade
/bot join Sentinela #ultimahora
/bot join Sentinela #informatica
/bot join Sentinela #gadgets
/bot join Sentinela #negocios
/bot join Sentinela #bolsa
/bot join Sentinela #desporto
/bot join Sentinela #cultura
/bot join Sentinela #natureza

# ══════════════════════════════════════════════════════════
#  3. Fernao — anfitrião do #portugal
# ══════════════════════════════════════════════════════════
/bot create Fernao Anfitriao do canal portugues
/bot set Fernao language pt_PT
/bot set Fernao prefix !
/bot set Fernao cooldown 1000
/bot set Fernao dice_default 1d20
/bot set Fernao greeting \c03\b[Fernao]\o Viva, {nickname}! Sou o Fernao. \c02Experimenta !salas\o, !bomdia ou !ingles. Fica à vontade.
/bot set Fernao greeting_delivery private_notice
/bot set Fernao greeter_repeat_window 43200
/bot set Fernao public_greeting \c03\b[Fernao]\o \b{nickname}\o chegou. Senta-te.
/bot set Fernao onboarding_1 \c14\b[{botname}]\o \c10/join #portugal\o entra numa sala · \c10/msg nick\o fala em privado · \c10/nick nome\o muda o teu.
/bot set Fernao onboarding_2 \c14\b[{botname}]\o \c10/part\o sai de uma sala · \c10/help\o lista todos os comandos.
/bot set Fernao farewell none
/bot set Fernao mention_response \c03\b[Fernao]\o Chamaste? Estou cá. \c02Tenta !salas\o.

/bot addcmd Fernao salas \c03\b[Fernao]\o #portugal #actualidade #ultimahora #informatica #gadgets #negocios #bolsa #desporto #cultura #natureza — \c02dez salas em português\o, todas com alguma coisa a acontecer.
/bot addcmd Fernao bomdia \c03\b[Fernao]\o \c02Bom dia\o, {nickname}. Café tirado, teclado limpo, dia a começar.
/bot addcmd Fernao ingles \c03\b[Fernao]\o Há também salas em inglês, {nickname}: \c02#lobby, #tech, #news\o e mais. O idioma muda-se na barra de ferramentas.
/bot addcmd Fernao brasil \c03\b[Fernao]\o O #brasil existe e é bem-vindo, {nickname} — \c02separámos as salas\o porque as fontes são outras, não porque a conversa é.

/bot join Fernao #portugal

# ══════════════════════════════════════════════════════════
#  4. Bots de feed — um por canal
# ══════════════════════════════════════════════════════════
# Cada endereço abaixo foi buscado pelo fetcher de produção e lido pelo parser
# da aplicação antes de entrar aqui. O primeiro poll publica a página que recebe
# e regista-a; a partir daí só sai o que chega de novo.
#
# A primeira leitura sai em lotes, não de uma vez: a protecção de flood vive na
# sessão de cada leitor e auto-ignora quem excede o limite. Nada é descartado —
# um feed com fila volta em menos de um minuto para o resto.

# ── Vasco — #portugal ────────────────────────────────────
# Sem saudação: quem recebe os recém-chegados nesta sala é o Fernao.
/bot create Vasco Jornalista de servico
/bot set Vasco language pt_PT
/bot set Vasco prefix !
/bot set Vasco cooldown 1000
/bot set Vasco rss_interval 20
/bot set Vasco greeting none
/bot set Vasco farewell none
/bot set Vasco mention_response \c03\b[Vasco]\o Leio o Público e a RTP. \c02!fontes\o lista os feeds.
/bot addcmd Vasco fontes \c03\b[Vasco]\o Público e RTP Notícias, verificados \c02de vinte em vinte minutos\o.
/bot join Vasco #portugal
/bot rss add Vasco https://feeds.feedburner.com/PublicoRSS #portugal
/bot rss add Vasco https://www.rtp.pt/noticias/rss #portugal

# ── Duarte — #actualidade ────────────────────────────────
/bot create Duarte Editor da mesa de actualidade
/bot set Duarte language pt_PT
/bot set Duarte prefix !
/bot set Duarte cooldown 1000
/bot set Duarte rss_interval 20
/bot set Duarte greeting \c02\b[Duarte]\o Bem-vindo à #actualidade, {nickname}. \c14As manchetes chegam sozinhas\o — !fontes mostra de onde.
/bot set Duarte greeting_delivery private_notice
/bot set Duarte greeter_repeat_window 43200
/bot set Duarte public_greeting \c02\b[Duarte]\o \b{nickname}\o entrou na redação.
/bot set Duarte onboarding_1 \c14\b[{botname}]\o \c10/join #portugal\o entra numa sala · \c10/msg nick\o fala em privado · \c10/nick nome\o muda o teu.
/bot set Duarte onboarding_2 \c14\b[{botname}]\o \c10/part\o sai de uma sala · \c10/help\o lista todos os comandos.
/bot set Duarte farewell none
/bot set Duarte mention_response \c02\b[Duarte]\o Publico o que o feed manda. \c14!fontes\o para a lista, !primeira para o resto.
/bot addcmd Duarte fontes \c02\b[Duarte]\o Observador e SAPO 24, verificados \c14de vinte em vinte minutos\o.
/bot addcmd Duarte primeira \c02\b[Duarte]\o A primeira busca de um feed publica a página actual e regista-a. Depois disso \c14só sai o que é novo\o.
/bot join Duarte #actualidade
/bot rss add Duarte https://observador.pt/feed/ #actualidade
/bot rss add Duarte https://24.sapo.pt/rss #actualidade

# ── Leonor — #ultimahora ─────────────────────────────────
/bot create Leonor Plantao de ultima hora
/bot set Leonor language pt_PT
/bot set Leonor prefix !
/bot set Leonor cooldown 1000
/bot set Leonor rss_interval 20
/bot set Leonor greeting \c04\b[Leonor]\o {nickname}, isto aqui é o fio rápido. \c07Notícias ao Minuto e TVI\o — !fontes para a lista.
/bot set Leonor greeting_delivery private_notice
/bot set Leonor greeter_repeat_window 43200
/bot set Leonor public_greeting \c04\b[Leonor]\o \b{nickname}\o chegou à última hora.
/bot set Leonor onboarding_1 \c14\b[{botname}]\o \c10/join #portugal\o entra numa sala · \c10/msg nick\o fala em privado · \c10/nick nome\o muda o teu.
/bot set Leonor onboarding_2 \c14\b[{botname}]\o \c10/part\o sai de uma sala · \c10/help\o lista todos os comandos.
/bot set Leonor farewell none
/bot set Leonor mention_response \c04\b[Leonor]\o Última hora, sem contexto e sem desculpas. \c07!fontes\o lista o fio.
/bot addcmd Leonor fontes \c04\b[Leonor]\o Notícias ao Minuto e TVI, verificados \c07de vinte em vinte minutos\o.
/bot join Leonor #ultimahora
/bot rss add Leonor https://www.noticiasaominuto.com/rss/ultima-hora #ultimahora
/bot rss add Leonor https://tvi.iol.pt/rss #ultimahora

# ── Gil — #informatica ───────────────────────────────────
/bot create Gil Curioso de informatica
/bot set Gil language pt_PT
/bot set Gil prefix !
/bot set Gil cooldown 1000
/bot set Gil rss_interval 30
/bot set Gil greeting \c10\b[Gil]\o Olá, {nickname}. \c06SAPO Tek e Pplware\o caem aqui sozinhos. !fontes para a lista, !suporte antes de perguntares.
/bot set Gil greeting_delivery private_notice
/bot set Gil greeter_repeat_window 43200
/bot set Gil public_greeting \c10\b[Gil]\o \b{nickname}\o apareceu por cá.
/bot set Gil onboarding_1 \c14\b[{botname}]\o \c10/join #portugal\o entra numa sala · \c10/msg nick\o fala em privado · \c10/nick nome\o muda o teu.
/bot set Gil onboarding_2 \c14\b[{botname}]\o \c10/part\o sai de uma sala · \c10/help\o lista todos os comandos.
/bot set Gil farewell none
/bot set Gil mention_response \c10\b[Gil]\o Dois feeds de informática no ar. \c06!fontes\o mostra quais.
/bot addcmd Gil fontes \c10\b[Gil]\o SAPO Tek e Pplware, verificados \c06de meia em meia hora\o.
/bot addcmd Gil suporte \c10\b[Gil]\o Suporte de um projecto é com o projecto, {nickname} — quem responde bem é quem o mantém. \c06Aqui é conversa\o.
/bot join Gil #informatica
/bot rss add Gil https://tek.sapo.pt/feed #informatica
/bot rss add Gil https://pplware.sapo.pt/feed/ #informatica

# ── Mafalda — #gadgets ───────────────────────────────────
/bot create Mafalda Testadora de bugigangas
/bot set Mafalda language pt_PT
/bot set Mafalda prefix !
/bot set Mafalda cooldown 1000
/bot set Mafalda rss_interval 45
/bot set Mafalda greeting \c13\b[Mafalda]\o Entra, {nickname}. \c11 4gnews e Leak\o no fio — !fontes para a lista.
/bot set Mafalda greeting_delivery private_notice
/bot set Mafalda greeter_repeat_window 43200
/bot set Mafalda public_greeting \c13\b[Mafalda]\o \b{nickname}\o chegou. Bem-vindo.
/bot set Mafalda onboarding_1 \c14\b[{botname}]\o \c10/join #portugal\o entra numa sala · \c10/msg nick\o fala em privado · \c10/nick nome\o muda o teu.
/bot set Mafalda onboarding_2 \c14\b[{botname}]\o \c10/part\o sai de uma sala · \c10/help\o lista todos os comandos.
/bot set Mafalda farewell none
/bot set Mafalda mention_response \c13\b[Mafalda]\o Telemóveis, relógios e carregadores que não servem em nada. \c11!fontes\o lista o fio.
/bot addcmd Mafalda fontes \c13\b[Mafalda]\o 4gnews e Leak, verificados \c11de 45 em 45 minutos\o.
/bot join Mafalda #gadgets
/bot rss add Mafalda https://4gnews.pt/feed/ #gadgets
/bot rss add Mafalda https://leak.pt/feed/ #gadgets

# ── Afonso — #negocios ───────────────────────────────────
/bot create Afonso Cronista de economia
/bot set Afonso language pt_PT
/bot set Afonso prefix !
/bot set Afonso cooldown 1000
/bot set Afonso rss_interval 30
/bot set Afonso greeting \c11\b[Afonso]\o Bem-vindo, {nickname}. \c02ECO e Jornal de Negócios\o chegam aqui sozinhos. !fontes para a lista.
/bot set Afonso greeting_delivery private_notice
/bot set Afonso greeter_repeat_window 43200
/bot set Afonso public_greeting \c11\b[Afonso]\o \b{nickname}\o entrou no negócio.
/bot set Afonso onboarding_1 \c14\b[{botname}]\o \c10/join #portugal\o entra numa sala · \c10/msg nick\o fala em privado · \c10/nick nome\o muda o teu.
/bot set Afonso onboarding_2 \c14\b[{botname}]\o \c10/part\o sai de uma sala · \c10/help\o lista todos os comandos.
/bot set Afonso farewell none
/bot set Afonso mention_response \c11\b[Afonso]\o Dois feeds de economia no ar. \c02!fontes\o mostra quais.
/bot addcmd Afonso fontes \c11\b[Afonso]\o ECO e Jornal de Negócios, verificados \c02de meia em meia hora\o.
/bot join Afonso #negocios
/bot rss add Afonso https://eco.sapo.pt/feed/ #negocios
/bot rss add Afonso https://www.jornaldenegocios.pt/rss #negocios

# ── Beatriz — #bolsa ─────────────────────────────────────
/bot create Beatriz Observadora dos mercados
/bot set Beatriz language pt_PT
/bot set Beatriz prefix !
/bot set Beatriz cooldown 1000
/bot set Beatriz rss_interval 30
/bot set Beatriz greeting \c07\b[Beatriz]\o Olá, {nickname}. \c14Dinheiro Vivo\o no fio — !fontes para a lista, !aviso antes de acreditares.
/bot set Beatriz greeting_delivery private_notice
/bot set Beatriz greeter_repeat_window 43200
/bot set Beatriz public_greeting \c07\b[Beatriz]\o \b{nickname}\o chegou à bolsa.
/bot set Beatriz onboarding_1 \c14\b[{botname}]\o \c10/join #portugal\o entra numa sala · \c10/msg nick\o fala em privado · \c10/nick nome\o muda o teu.
/bot set Beatriz onboarding_2 \c14\b[{botname}]\o \c10/part\o sai de uma sala · \c10/help\o lista todos os comandos.
/bot set Beatriz farewell none
/bot set Beatriz mention_response \c07\b[Beatriz]\o Leio o Dinheiro Vivo. \c14!fontes\o para a lista.
/bot addcmd Beatriz fontes \c07\b[Beatriz]\o Dinheiro Vivo, verificado \c14de meia em meia hora\o.
/bot addcmd Beatriz aviso \c07\b[Beatriz]\o Manchete não é conselho, {nickname}. \c14Eu leio feeds\o, não bolas de cristal.
/bot join Beatriz #bolsa
/bot rss add Beatriz https://www.dinheirovivo.pt/feed/ #bolsa

# ── Eusebio — #desporto ──────────────────────────────────
/bot create Eusebio Cronista de bancada
/bot set Eusebio language pt_PT
/bot set Eusebio prefix !
/bot set Eusebio cooldown 1000
/bot set Eusebio rss_interval 20
/bot set Eusebio greeting \c03\b[Eusebio]\o Viva, {nickname}! \c09Record e Mais Futebol\o no fio. !fontes para a lista, !clube se insistires.
/bot set Eusebio greeting_delivery private_notice
/bot set Eusebio greeter_repeat_window 43200
/bot set Eusebio public_greeting \c03\b[Eusebio]\o \b{nickname}\o entrou em campo.
/bot set Eusebio onboarding_1 \c14\b[{botname}]\o \c10/join #portugal\o entra numa sala · \c10/msg nick\o fala em privado · \c10/nick nome\o muda o teu.
/bot set Eusebio onboarding_2 \c14\b[{botname}]\o \c10/part\o sai de uma sala · \c10/help\o lista todos os comandos.
/bot set Eusebio farewell none
/bot set Eusebio mention_response \c03\b[Eusebio]\o Bola a rolar. \c09!fontes\o lista o que leio.
/bot addcmd Eusebio fontes \c03\b[Eusebio]\o Record e Mais Futebol, verificados \c09de vinte em vinte minutos\o.
/bot addcmd Eusebio clube \c03\b[Eusebio]\o Não digo o meu, {nickname}. \c09Um bot com clube\o perde metade da sala ao primeiro dérbi.
/bot join Eusebio #desporto
/bot rss add Eusebio https://www.record.pt/rss #desporto
/bot rss add Eusebio https://maisfutebol.iol.pt/rss #desporto

# ── Amalia — #cultura ────────────────────────────────────
/bot create Amalia Guardia da agenda cultural
/bot set Amalia language pt_PT
/bot set Amalia prefix !
/bot set Amalia cooldown 1000
/bot set Amalia rss_interval 60
/bot set Amalia greeting \c06\b[Amalia]\o Olá, {nickname}. \c13Visão e Sábado\o chegam de hora a hora. !fontes para a lista.
/bot set Amalia greeting_delivery private_notice
/bot set Amalia greeter_repeat_window 43200
/bot set Amalia public_greeting \c06\b[Amalia]\o \b{nickname}\o chegou. Fica à vontade.
/bot set Amalia onboarding_1 \c14\b[{botname}]\o \c10/join #portugal\o entra numa sala · \c10/msg nick\o fala em privado · \c10/nick nome\o muda o teu.
/bot set Amalia onboarding_2 \c14\b[{botname}]\o \c10/part\o sai de uma sala · \c10/help\o lista todos os comandos.
/bot set Amalia farewell none
/bot set Amalia mention_response \c06\b[Amalia]\o Livros, cinema e exposições. \c13!fontes\o lista o fio.
/bot addcmd Amalia fontes \c06\b[Amalia]\o Visão e Sábado, verificados \c13de hora a hora\o.
/bot join Amalia #cultura
/bot rss add Amalia https://visao.pt/feed/ #cultura
/bot rss add Amalia https://www.sabado.pt/rss #cultura

# ── Ines — #natureza ─────────────────────────────────────
/bot create Ines Vigilante do territorio
/bot set Ines language pt_PT
/bot set Ines prefix !
/bot set Ines cooldown 1000
/bot set Ines rss_interval 120
/bot set Ines greeting \c09\b[Ines]\o Bem-vindo, {nickname}. \c03Wilder\o no fio — aves, plantas e o território. !fontes para a lista.
/bot set Ines greeting_delivery private_notice
/bot set Ines greeter_repeat_window 43200
/bot set Ines public_greeting \c09\b[Ines]\o \b{nickname}\o chegou cá fora.
/bot set Ines onboarding_1 \c14\b[{botname}]\o \c10/join #portugal\o entra numa sala · \c10/msg nick\o fala em privado · \c10/nick nome\o muda o teu.
/bot set Ines onboarding_2 \c14\b[{botname}]\o \c10/part\o sai de uma sala · \c10/help\o lista todos os comandos.
/bot set Ines farewell none
/bot set Ines mention_response \c09\b[Ines]\o Publico o Wilder. \c03!fontes\o para a lista.
/bot addcmd Ines fontes \c09\b[Ines]\o Wilder, verificado \c03de duas em duas horas\o — publica poucas peças por semana e não vale a pena bater à porta mais vezes.
/bot join Ines #natureza
/bot rss add Ines https://www.wilder.pt/feed/ #natureza

# ══════════════════════════════════════════════════════════
#  5. Room pictures
# ══════════════════════════════════════════════════════════
# Each room's pictures, drawn by its greeter above the welcome, privately, for
# whoever arrives: a visitor every time, a member with the private welcome.
# One numbered line per command — 5 is line 5 of the first picture, 2.5 of the
# second; everything after the | is the line as drawn, its colours as escapes.
# Written by scripts/provisioning/room_art.py, where the drawings are kept as
# rows of letters: change a picture there and run it with --write, never here.

/bot art Fernao #portugal 1 |\c01,01                                    \o
/bot art Fernao #portugal 2 |\c01,01  \c00,00                      \c01,01            \o
/bot art Fernao #portugal 3 |\c01,01  \c00,00                      \c01,01            \o
/bot art Fernao #portugal 4 |\c01,01  \c00,00    \c01,01  \c00,00    \c01,01  \c00,00    \c01,01  \c00,00    \c01,01            \o
/bot art Fernao #portugal 5 |\c01,01  \c00,00                      \c01,01            \o
/bot art Fernao #portugal 6 |\c01,01      \c00,00    \c01,01      \c13,13                  \c01,01  \o
/bot art Fernao #portugal 7 |\c01,01      \c00,00  \c01,01        \c13,13  \c01,01  \c13,13    \c01,01  \c13,13    \c01,01  \c13,13  \c01,01  \o
/bot art Fernao #portugal 8 |\c01,01                \c13,13                  \c01,01  \o
/bot art Fernao #portugal 9 |\c01,01                            \c13,13    \c01,01    \o
/bot art Fernao #portugal 10 |\c01,01                              \c13,13  \c01,01    \o
/bot art Fernao #portugal 11 |\c01,01                                    \o
/bot art Fernao #portugal 12 |\c00,01             #portugal              \o
/bot art Fernao #portugal 13 |\c01,01                                    \o
/bot art Fernao #portugal 2.1 |\c01,01                                    \o
/bot art Fernao #portugal 2.2 |\c14,14                                    \o
/bot art Fernao #portugal 2.3 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Fernao #portugal 2.4 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Fernao #portugal 2.5 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Fernao #portugal 2.6 |\c14,14  \c03,03        \c08,08        \c04,04                \c14,14  \o
/bot art Fernao #portugal 2.7 |\c14,14  \c03,03      \c08,08    \c04,04  \c00,00  \c08,08    \c04,04              \c14,14  \o
/bot art Fernao #portugal 2.8 |\c14,14  \c03,03      \c08,08    \c00,00  \c04,04  \c08,08    \c04,04              \c14,14  \o
/bot art Fernao #portugal 2.9 |\c14,14  \c03,03        \c08,08        \c04,04                \c14,14  \o
/bot art Fernao #portugal 2.10 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Fernao #portugal 2.11 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Fernao #portugal 2.12 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Fernao #portugal 2.13 |\c14,14                                    \o
/bot art Fernao #portugal 2.14 |\c01,01                                    \o

/bot art Duarte #actualidade 1 |\c01,01                                    \o
/bot art Duarte #actualidade 2 |\c01,01    \c00,00                            \c01,01    \o
/bot art Duarte #actualidade 3 |\c01,01    \c00,00  \c14,14                        \c00,00  \c01,01    \o
/bot art Duarte #actualidade 4 |\c01,01    \c00,00                            \c01,01    \o
/bot art Duarte #actualidade 5 |\c01,01    \c00,00  \c12,12          \c00,00  \c14,14            \c00,00  \c01,01    \o
/bot art Duarte #actualidade 6 |\c01,01    \c00,00  \c12,12          \c00,00                \c01,01    \o
/bot art Duarte #actualidade 7 |\c01,01    \c00,00  \c12,12          \c00,00  \c14,14            \c00,00  \c01,01    \o
/bot art Duarte #actualidade 8 |\c01,01    \c00,00                            \c01,01    \o
/bot art Duarte #actualidade 9 |\c01,01    \c00,00  \c14,14            \c00,00  \c14,14          \c00,00  \c01,01    \o
/bot art Duarte #actualidade 10 |\c01,01    \c00,00                            \c01,01    \o
/bot art Duarte #actualidade 11 |\c01,01                                    \o
/bot art Duarte #actualidade 12 |\c00,01            #actualidade            \o
/bot art Duarte #actualidade 13 |\c01,01                                    \o
/bot art Duarte #actualidade 2.1 |\c01,01                                    \o
/bot art Duarte #actualidade 2.2 |\c14,14                                    \o
/bot art Duarte #actualidade 2.3 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Duarte #actualidade 2.4 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Duarte #actualidade 2.5 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Duarte #actualidade 2.6 |\c14,14  \c03,03        \c08,08        \c04,04                \c14,14  \o
/bot art Duarte #actualidade 2.7 |\c14,14  \c03,03      \c08,08    \c04,04  \c00,00  \c08,08    \c04,04              \c14,14  \o
/bot art Duarte #actualidade 2.8 |\c14,14  \c03,03      \c08,08    \c00,00  \c04,04  \c08,08    \c04,04              \c14,14  \o
/bot art Duarte #actualidade 2.9 |\c14,14  \c03,03        \c08,08        \c04,04                \c14,14  \o
/bot art Duarte #actualidade 2.10 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Duarte #actualidade 2.11 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Duarte #actualidade 2.12 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Duarte #actualidade 2.13 |\c14,14                                    \o
/bot art Duarte #actualidade 2.14 |\c01,01                                    \o

/bot art Leonor #ultimahora 1 |\c01,01                                    \o
/bot art Leonor #ultimahora 2 |\c01,01    \c00,00                            \c01,01    \o
/bot art Leonor #ultimahora 3 |\c01,01    \c00,00  \c14,14                        \c00,00  \c01,01    \o
/bot art Leonor #ultimahora 4 |\c01,01    \c00,00                            \c01,01    \o
/bot art Leonor #ultimahora 5 |\c01,01    \c00,00  \c12,12          \c00,00  \c14,14            \c00,00  \c01,01    \o
/bot art Leonor #ultimahora 6 |\c01,01    \c00,00  \c12,12          \c00,00                \c01,01    \o
/bot art Leonor #ultimahora 7 |\c01,01    \c00,00  \c12,12          \c00,00  \c14,14            \c00,00  \c01,01    \o
/bot art Leonor #ultimahora 8 |\c01,01    \c00,00                            \c01,01    \o
/bot art Leonor #ultimahora 9 |\c01,01    \c00,00  \c14,14            \c00,00  \c14,14          \c00,00  \c01,01    \o
/bot art Leonor #ultimahora 10 |\c01,01    \c00,00                            \c01,01    \o
/bot art Leonor #ultimahora 11 |\c01,01                                    \o
/bot art Leonor #ultimahora 12 |\c00,01            #ultimahora             \o
/bot art Leonor #ultimahora 13 |\c01,01                                    \o
/bot art Leonor #ultimahora 2.1 |\c01,01                                    \o
/bot art Leonor #ultimahora 2.2 |\c14,14                                    \o
/bot art Leonor #ultimahora 2.3 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Leonor #ultimahora 2.4 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Leonor #ultimahora 2.5 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Leonor #ultimahora 2.6 |\c14,14  \c03,03        \c08,08        \c04,04                \c14,14  \o
/bot art Leonor #ultimahora 2.7 |\c14,14  \c03,03      \c08,08    \c04,04  \c00,00  \c08,08    \c04,04              \c14,14  \o
/bot art Leonor #ultimahora 2.8 |\c14,14  \c03,03      \c08,08    \c00,00  \c04,04  \c08,08    \c04,04              \c14,14  \o
/bot art Leonor #ultimahora 2.9 |\c14,14  \c03,03        \c08,08        \c04,04                \c14,14  \o
/bot art Leonor #ultimahora 2.10 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Leonor #ultimahora 2.11 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Leonor #ultimahora 2.12 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Leonor #ultimahora 2.13 |\c14,14                                    \o
/bot art Leonor #ultimahora 2.14 |\c01,01                                    \o

/bot art Gil #informatica 1 |\c01,01                                    \o
/bot art Gil #informatica 2 |\c01,01        \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01          \o
/bot art Gil #informatica 3 |\c01,01      \c14,14                      \c01,01        \o
/bot art Gil #informatica 4 |\c01,01    \c15,15  \c14,14                      \c15,15  \c01,01      \o
/bot art Gil #informatica 5 |\c01,01      \c14,14      \c11,11          \c14,14      \c01,01        \o
/bot art Gil #informatica 6 |\c01,01    \c15,15  \c14,14      \c11,11          \c14,14      \c15,15  \c01,01      \o
/bot art Gil #informatica 7 |\c01,01      \c14,14      \c11,11          \c14,14      \c01,01        \o
/bot art Gil #informatica 8 |\c01,01    \c15,15  \c14,14                      \c15,15  \c01,01      \o
/bot art Gil #informatica 9 |\c01,01      \c14,14                      \c01,01        \o
/bot art Gil #informatica 10 |\c01,01        \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01          \o
/bot art Gil #informatica 11 |\c01,01                                    \o
/bot art Gil #informatica 12 |\c11,01            #informatica            \o
/bot art Gil #informatica 13 |\c01,01                                    \o
/bot art Gil #informatica 2.1 |\c01,01                                    \o
/bot art Gil #informatica 2.2 |\c14,14                                    \o
/bot art Gil #informatica 2.3 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Gil #informatica 2.4 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Gil #informatica 2.5 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Gil #informatica 2.6 |\c14,14  \c03,03        \c08,08        \c04,04                \c14,14  \o
/bot art Gil #informatica 2.7 |\c14,14  \c03,03      \c08,08    \c04,04  \c00,00  \c08,08    \c04,04              \c14,14  \o
/bot art Gil #informatica 2.8 |\c14,14  \c03,03      \c08,08    \c00,00  \c04,04  \c08,08    \c04,04              \c14,14  \o
/bot art Gil #informatica 2.9 |\c14,14  \c03,03        \c08,08        \c04,04                \c14,14  \o
/bot art Gil #informatica 2.10 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Gil #informatica 2.11 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Gil #informatica 2.12 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Gil #informatica 2.13 |\c14,14                                    \o
/bot art Gil #informatica 2.14 |\c01,01                                    \o

/bot art Mafalda #gadgets 1 |\c01,01                                    \o
/bot art Mafalda #gadgets 2 |\c01,01        \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01          \o
/bot art Mafalda #gadgets 3 |\c01,01      \c14,14                      \c01,01        \o
/bot art Mafalda #gadgets 4 |\c01,01    \c15,15  \c14,14                      \c15,15  \c01,01      \o
/bot art Mafalda #gadgets 5 |\c01,01      \c14,14      \c11,11          \c14,14      \c01,01        \o
/bot art Mafalda #gadgets 6 |\c01,01    \c15,15  \c14,14      \c11,11          \c14,14      \c15,15  \c01,01      \o
/bot art Mafalda #gadgets 7 |\c01,01      \c14,14      \c11,11          \c14,14      \c01,01        \o
/bot art Mafalda #gadgets 8 |\c01,01    \c15,15  \c14,14                      \c15,15  \c01,01      \o
/bot art Mafalda #gadgets 9 |\c01,01      \c14,14                      \c01,01        \o
/bot art Mafalda #gadgets 10 |\c01,01        \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01          \o
/bot art Mafalda #gadgets 11 |\c01,01                                    \o
/bot art Mafalda #gadgets 12 |\c11,01              #gadgets              \o
/bot art Mafalda #gadgets 13 |\c01,01                                    \o
/bot art Mafalda #gadgets 2.1 |\c01,01                                    \o
/bot art Mafalda #gadgets 2.2 |\c14,14                                    \o
/bot art Mafalda #gadgets 2.3 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Mafalda #gadgets 2.4 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Mafalda #gadgets 2.5 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Mafalda #gadgets 2.6 |\c14,14  \c03,03        \c08,08        \c04,04                \c14,14  \o
/bot art Mafalda #gadgets 2.7 |\c14,14  \c03,03      \c08,08    \c04,04  \c00,00  \c08,08    \c04,04              \c14,14  \o
/bot art Mafalda #gadgets 2.8 |\c14,14  \c03,03      \c08,08    \c00,00  \c04,04  \c08,08    \c04,04              \c14,14  \o
/bot art Mafalda #gadgets 2.9 |\c14,14  \c03,03        \c08,08        \c04,04                \c14,14  \o
/bot art Mafalda #gadgets 2.10 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Mafalda #gadgets 2.11 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Mafalda #gadgets 2.12 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Mafalda #gadgets 2.13 |\c14,14                                    \o
/bot art Mafalda #gadgets 2.14 |\c01,01                                    \o

/bot art Afonso #negocios 1 |\c01,01                                    \o
/bot art Afonso #negocios 2 |\c01,01    \c08,08        \c01,01                \c09,09    \c01,01    \o
/bot art Afonso #negocios 3 |\c01,01  \c08,08    \c07,07    \c08,08    \c01,01              \c09,09    \c01,01    \o
/bot art Afonso #negocios 4 |\c01,01    \c08,08        \c01,01        \c09,09    \c01,01    \c09,09    \c01,01    \o
/bot art Afonso #negocios 5 |\c01,01                    \c09,09    \c01,01    \c09,09    \c01,01    \o
/bot art Afonso #negocios 6 |\c01,01            \c09,09    \c01,01    \c09,09    \c01,01    \c09,09    \c01,01    \o
/bot art Afonso #negocios 7 |\c01,01    \c09,09    \c01,01    \c09,09    \c01,01    \c09,09    \c01,01    \c09,09    \c01,01    \o
/bot art Afonso #negocios 8 |\c14,14                                    \o
/bot art Afonso #negocios 9 |\c01,01                                    \o
/bot art Afonso #negocios 10 |\c08,01             #negocios              \o
/bot art Afonso #negocios 11 |\c01,01                                    \o
/bot art Afonso #negocios 2.1 |\c01,01                                    \o
/bot art Afonso #negocios 2.2 |\c14,14                                    \o
/bot art Afonso #negocios 2.3 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Afonso #negocios 2.4 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Afonso #negocios 2.5 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Afonso #negocios 2.6 |\c14,14  \c03,03        \c08,08        \c04,04                \c14,14  \o
/bot art Afonso #negocios 2.7 |\c14,14  \c03,03      \c08,08    \c04,04  \c00,00  \c08,08    \c04,04              \c14,14  \o
/bot art Afonso #negocios 2.8 |\c14,14  \c03,03      \c08,08    \c00,00  \c04,04  \c08,08    \c04,04              \c14,14  \o
/bot art Afonso #negocios 2.9 |\c14,14  \c03,03        \c08,08        \c04,04                \c14,14  \o
/bot art Afonso #negocios 2.10 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Afonso #negocios 2.11 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Afonso #negocios 2.12 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Afonso #negocios 2.13 |\c14,14                                    \o
/bot art Afonso #negocios 2.14 |\c01,01                                    \o

/bot art Beatriz #bolsa 1 |\c01,01                                    \o
/bot art Beatriz #bolsa 2 |\c01,01    \c08,08        \c01,01                \c09,09    \c01,01    \o
/bot art Beatriz #bolsa 3 |\c01,01  \c08,08    \c07,07    \c08,08    \c01,01              \c09,09    \c01,01    \o
/bot art Beatriz #bolsa 4 |\c01,01    \c08,08        \c01,01        \c09,09    \c01,01    \c09,09    \c01,01    \o
/bot art Beatriz #bolsa 5 |\c01,01                    \c09,09    \c01,01    \c09,09    \c01,01    \o
/bot art Beatriz #bolsa 6 |\c01,01            \c09,09    \c01,01    \c09,09    \c01,01    \c09,09    \c01,01    \o
/bot art Beatriz #bolsa 7 |\c01,01    \c09,09    \c01,01    \c09,09    \c01,01    \c09,09    \c01,01    \c09,09    \c01,01    \o
/bot art Beatriz #bolsa 8 |\c14,14                                    \o
/bot art Beatriz #bolsa 9 |\c01,01                                    \o
/bot art Beatriz #bolsa 10 |\c08,01               #bolsa               \o
/bot art Beatriz #bolsa 11 |\c01,01                                    \o
/bot art Beatriz #bolsa 2.1 |\c01,01                                    \o
/bot art Beatriz #bolsa 2.2 |\c14,14                                    \o
/bot art Beatriz #bolsa 2.3 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Beatriz #bolsa 2.4 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Beatriz #bolsa 2.5 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Beatriz #bolsa 2.6 |\c14,14  \c03,03        \c08,08        \c04,04                \c14,14  \o
/bot art Beatriz #bolsa 2.7 |\c14,14  \c03,03      \c08,08    \c04,04  \c00,00  \c08,08    \c04,04              \c14,14  \o
/bot art Beatriz #bolsa 2.8 |\c14,14  \c03,03      \c08,08    \c00,00  \c04,04  \c08,08    \c04,04              \c14,14  \o
/bot art Beatriz #bolsa 2.9 |\c14,14  \c03,03        \c08,08        \c04,04                \c14,14  \o
/bot art Beatriz #bolsa 2.10 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Beatriz #bolsa 2.11 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Beatriz #bolsa 2.12 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Beatriz #bolsa 2.13 |\c14,14                                    \o
/bot art Beatriz #bolsa 2.14 |\c01,01                                    \o

/bot art Eusebio #desporto 1 |\c01,01                                    \o
/bot art Eusebio #desporto 2 |\c01,01            \c00,00            \c01,01            \o
/bot art Eusebio #desporto 3 |\c01,01        \c00,00        \c14,14    \c00,00        \c01,01        \o
/bot art Eusebio #desporto 4 |\c01,01      \c00,00        \c14,14        \c00,00        \c01,01      \o
/bot art Eusebio #desporto 5 |\c01,01    \c00,00  \c14,14    \c00,00      \c14,14    \c00,00      \c14,14    \c00,00  \c01,01    \o
/bot art Eusebio #desporto 6 |\c01,01    \c00,00  \c14,14  \c00,00                    \c14,14  \c00,00  \c01,01    \o
/bot art Eusebio #desporto 7 |\c01,01    \c00,00        \c14,14  \c00,00        \c14,14  \c00,00        \c01,01    \o
/bot art Eusebio #desporto 8 |\c01,01      \c00,00    \c14,14      \c00,00    \c14,14      \c00,00    \c01,01      \o
/bot art Eusebio #desporto 9 |\c01,01        \c00,00                    \c01,01        \o
/bot art Eusebio #desporto 10 |\c01,01            \c00,00            \c01,01            \o
/bot art Eusebio #desporto 11 |\c01,01                                    \o
/bot art Eusebio #desporto 12 |\c00,01             #desporto              \o
/bot art Eusebio #desporto 13 |\c01,01                                    \o
/bot art Eusebio #desporto 2.1 |\c01,01                                    \o
/bot art Eusebio #desporto 2.2 |\c14,14                                    \o
/bot art Eusebio #desporto 2.3 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Eusebio #desporto 2.4 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Eusebio #desporto 2.5 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Eusebio #desporto 2.6 |\c14,14  \c03,03        \c08,08        \c04,04                \c14,14  \o
/bot art Eusebio #desporto 2.7 |\c14,14  \c03,03      \c08,08    \c04,04  \c00,00  \c08,08    \c04,04              \c14,14  \o
/bot art Eusebio #desporto 2.8 |\c14,14  \c03,03      \c08,08    \c00,00  \c04,04  \c08,08    \c04,04              \c14,14  \o
/bot art Eusebio #desporto 2.9 |\c14,14  \c03,03        \c08,08        \c04,04                \c14,14  \o
/bot art Eusebio #desporto 2.10 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Eusebio #desporto 2.11 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Eusebio #desporto 2.12 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Eusebio #desporto 2.13 |\c14,14                                    \o
/bot art Eusebio #desporto 2.14 |\c01,01                                    \o

/bot art Amalia #cultura 1 |\c01,01                                    \o
/bot art Amalia #cultura 2 |\c01,01    \c08,08            \c01,01    \c12,12            \c01,01    \o
/bot art Amalia #cultura 3 |\c01,01    \c08,08  \c01,01  \c08,08    \c01,01  \c08,08  \c01,01    \c12,12  \c01,01  \c12,12    \c01,01  \c12,12  \c01,01    \o
/bot art Amalia #cultura 4 |\c01,01    \c08,08            \c01,01    \c12,12            \c01,01    \o
/bot art Amalia #cultura 5 |\c01,01    \c08,08    \c01,01    \c08,08    \c01,01    \c12,12            \c01,01    \o
/bot art Amalia #cultura 6 |\c01,01      \c08,08        \c01,01      \c12,12    \c01,01    \c12,12    \c01,01    \o
/bot art Amalia #cultura 7 |\c01,01        \c08,08    \c01,01          \c12,12        \c01,01      \o
/bot art Amalia #cultura 8 |\c01,01                                    \o
/bot art Amalia #cultura 9 |\c13,01              #cultura              \o
/bot art Amalia #cultura 10 |\c01,01                                    \o
/bot art Amalia #cultura 2.1 |\c01,01                                    \o
/bot art Amalia #cultura 2.2 |\c14,14                                    \o
/bot art Amalia #cultura 2.3 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Amalia #cultura 2.4 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Amalia #cultura 2.5 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Amalia #cultura 2.6 |\c14,14  \c03,03        \c08,08        \c04,04                \c14,14  \o
/bot art Amalia #cultura 2.7 |\c14,14  \c03,03      \c08,08    \c04,04  \c00,00  \c08,08    \c04,04              \c14,14  \o
/bot art Amalia #cultura 2.8 |\c14,14  \c03,03      \c08,08    \c00,00  \c04,04  \c08,08    \c04,04              \c14,14  \o
/bot art Amalia #cultura 2.9 |\c14,14  \c03,03        \c08,08        \c04,04                \c14,14  \o
/bot art Amalia #cultura 2.10 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Amalia #cultura 2.11 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Amalia #cultura 2.12 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Amalia #cultura 2.13 |\c14,14                                    \o
/bot art Amalia #cultura 2.14 |\c01,01                                    \o

/bot art Ines #natureza 1 |\c01,01                                    \o
/bot art Ines #natureza 2 |\c01,01              \c03,03        \c01,01              \o
/bot art Ines #natureza 3 |\c01,01          \c03,03      \c09,09  \c03,03        \c01,01          \o
/bot art Ines #natureza 4 |\c01,01        \c03,03    \c09,09  \c03,03        \c09,09  \c03,03    \c01,01        \o
/bot art Ines #natureza 5 |\c01,01          \c03,03                \c01,01          \o
/bot art Ines #natureza 6 |\c01,01                \c05,05    \c01,01                \o
/bot art Ines #natureza 7 |\c01,01                \c05,05    \c01,01                \o
/bot art Ines #natureza 8 |\c01,01        \c09,09                    \c01,01        \o
/bot art Ines #natureza 9 |\c01,01                                    \o
/bot art Ines #natureza 10 |\c09,01             #natureza              \o
/bot art Ines #natureza 11 |\c01,01                                    \o
/bot art Ines #natureza 2.1 |\c01,01                                    \o
/bot art Ines #natureza 2.2 |\c14,14                                    \o
/bot art Ines #natureza 2.3 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Ines #natureza 2.4 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Ines #natureza 2.5 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Ines #natureza 2.6 |\c14,14  \c03,03        \c08,08        \c04,04                \c14,14  \o
/bot art Ines #natureza 2.7 |\c14,14  \c03,03      \c08,08    \c04,04  \c00,00  \c08,08    \c04,04              \c14,14  \o
/bot art Ines #natureza 2.8 |\c14,14  \c03,03      \c08,08    \c00,00  \c04,04  \c08,08    \c04,04              \c14,14  \o
/bot art Ines #natureza 2.9 |\c14,14  \c03,03        \c08,08        \c04,04                \c14,14  \o
/bot art Ines #natureza 2.10 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Ines #natureza 2.11 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Ines #natureza 2.12 |\c14,14  \c03,03            \c04,04                    \c14,14  \o
/bot art Ines #natureza 2.13 |\c14,14                                    \o
/bot art Ines #natureza 2.14 |\c01,01                                    \o
# ── end of the room pictures ──
```

---

## Verification

```
/bot list
/bot info Sentinela
/admin channel list
```

`!Vasco rss list` in `#portugal` shows what a bot actually stored — the check
that matters after a paste.

## Channel reference

| channel | category | host / wire bot | feeds |
|---|---|---|---|
| `#portugal` | `social` | **Fernao**, Vasco | Público, RTP |
| `#actualidade` | `news` | **Duarte** | Observador, SAPO 24 |
| `#ultimahora` | `news` | **Leonor** | Notícias ao Minuto, TVI |
| `#informatica` | `tech` | **Gil** | SAPO Tek, Pplware |
| `#gadgets` | `tech` | **Mafalda** | 4gnews, Leak |
| `#negocios` | `money` | **Afonso** | ECO, Jornal de Negócios |
| `#bolsa` | `money` | **Beatriz** | Dinheiro Vivo |
| `#desporto` | `sports` | **Eusebio** | Record, Mais Futebol |
| `#cultura` | `culture` | **Amalia** | Visão, Sábado |
| `#natureza` | `science` | **Ines** | Wilder |

**Sentinela** stands in all ten and greets in none of them. All channels are `+tn` and are marked European Portuguese (`/cs language pt_PT`).
Every bot is marked European Portuguese too: `/bot set <Bot> language pt_PT`
follows its `/bot create` and draws the same flag beside its nickname.
Every room also says what it is about: the `category` column is the
`/cs category` that follows its `/cs language`, and draws a subject plaque beside
the flag.
