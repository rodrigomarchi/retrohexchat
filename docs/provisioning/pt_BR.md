# RetroHexChat — Portuguese (Brazil) Rooms — `pt_BR`

Ten channels, twelve bots, twenty-three verified feeds. Documentation is in
English because the operator reads it; everything a user sees — topics,
greetings, bot answers — is in Brazilian Portuguese, because they read that.

`#brasil` is the room the census argued for and the English script used to carry:
13 live `#brasil` rooms spread over 12 networks, 273 people between them, the
largest holding 57. Distributed demand with no owner. The other nine rooms follow
the same reasoning applied to a language rather than a subject — a wire gives a
room something to show before it has a crowd.

## Prerequisite

Run [`en.md`](en.md) first. It names the server and opens the English rooms; this
script adds rooms and touches no server-wide setting. Paste the block below into
the Admin Console in one shot, logged in as an admin who has `/identify`-ed.

## Full script

```
# ══════════════════════════════════════════════════════════
#  RetroHexChat — Setup pt_BR
#  10 canais · 12 bots · feeds verificados um a um
# ══════════════════════════════════════════════════════════

# ── 1. Canais ────────────────────────────────────────────

# #brasil — a sala social. O censo achou 13 canais #brasil vivos em 12 redes,
# 273 pessoas somadas, o maior com 57. Demanda distribuida, sem dono.
/join #brasil
/cs register
/cs language pt_BR
/cs category social
/topic Canal brasileiro — bate-papo em português. Chega aí, senta e fica à vontade.
/mode +tn

# #jornal — manchetes por feed, não por opinião.
/join #jornal
/cs register
/cs language pt_BR
/cs category news
/topic Jornal — manchetes de Folha, BBC Brasil e Poder360, direto do feed. !Zeca fontes lista tudo.
/mode +tn

/join #tecnologia
/cs register
/cs language pt_BR
/cs category tech
/topic Tecnologia — Tecnoblog, Canaltech, Olhar Digital e Manual do Usuário. !Bento fontes para a lista.
/mode +tn

/join #hardware
/cs register
/cs language pt_BR
/cs category tech
/topic Hardware — placa, gabinete, gambiarra e upgrade. Fofoca de silício por conta do !Juca.
/mode +tn

/join #programacao
/cs register
/cs language pt_BR
/cs category dev
/topic Programação — TabNews e Meio Bit no fio. Dúvida de linguagem é com o projeto dela; aqui é o boteco.
/mode +tn

/join #economia
/cs register
/cs language pt_BR
/cs category money
/topic Economia — InfoMoney, Exame e Valor. !Iara fontes mostra de onde vem cada manchete.
/mode +tn

/join #futebol
/cs register
/cs language pt_BR
/cs category sports
/topic Futebol — ge e Trivela no ar. Tabela, bola rolando e opinião de quem não joga há vinte anos.
/mode +tn

/join #ciencia
/cs register
/cs language pt_BR
/cs category science
/topic Ciência — Superinteressante e Galileu. Pergunta idiota não existe, existe pergunta não feita.
/mode +tn

/join #musica
/cs register
/cs language pt_BR
/cs category culture
/topic Música — Rolling Stone Brasil e Tracklist no fio. Lançamento, show e briga de fandom.
/mode +tn

/join #jogos
/cs register
/cs language pt_BR
/cs category news
/topic Jogos — Adrenaline no fio. Para jogar de verdade, abre o menu Games: 18 clássicos rodando no navegador.
/mode +tn

# ══════════════════════════════════════════════════════════
#  2. Sansao — moderação, todos os canais
# ══════════════════════════════════════════════════════════
# Cada idioma tem o seu moderador: um aviso que a pessoa não lê não é aviso.
# Calado na entrada e na saída — ele está nas dez salas, e um segurança que
# cumprimenta duas vezes parece defeito, não personalidade.
/bot create Sansao Chefe de seguranca e paz nos canais
/bot set Sansao language pt_BR
/bot set Sansao prefix !
/bot set Sansao cooldown 1000
/bot set Sansao mod_action warn
/bot set Sansao mod_spam 5
/bot set Sansao mod_flood 8
/bot set Sansao mod_warn \c04\b[Sansao]\o Calma lá, {nickname}. \c05Respeito é bom\o e eu gosto. Segura a onda.
/bot set Sansao greeting none
/bot set Sansao farewell none
/bot set Sansao mention_response \c04\b[Sansao]\o Tô de olho. \c05Sempre de olho\o. Se comportar, a gente se dá bem.

/bot addcmd Sansao regras \c04\b[Sansao]\o Versão curta: \c05não seja babaca\o. Versão longa: não tem versão longa.
/bot addcmd Sansao denuncia \c04\b[Sansao]\o Viu algo estranho? \c05Chama um admin\o. Eu cuido do automático, humano cuida do resto.

/bot join Sansao #brasil
/bot join Sansao #jornal
/bot join Sansao #tecnologia
/bot join Sansao #hardware
/bot join Sansao #programacao
/bot join Sansao #economia
/bot join Sansao #futebol
/bot join Sansao #ciencia
/bot join Sansao #musica
/bot join Sansao #jogos

# ══════════════════════════════════════════════════════════
#  3. Tiao — anfitrião do #brasil
# ══════════════════════════════════════════════════════════
# Boas-vindas por notice privado: o recém-chegado recebe orientação dentro da
# sala sem encher o histórico de todo mundo.
/bot create Tiao Anfitriao do canal brasileiro
/bot set Tiao language pt_BR
/bot set Tiao prefix !
/bot set Tiao cooldown 1000
/bot set Tiao dice_default 1d20
/bot set Tiao greeting \c03\b[Tiao]\o Opa, {nickname}! Eu sou o Tiao. \c02Manda um !salas\o, um !causo ou um !bomdia. Fica à vontade.
/bot set Tiao greeting_delivery private_notice
/bot set Tiao greeter_repeat_window 43200
/bot set Tiao public_greeting \c03\b[Tiao]\o \b{nickname}\o chegou. Senta aí.
/bot set Tiao onboarding_1 \c14\b[{botname}]\o \c10/join #brasil\o entra numa sala · \c10/msg nick\o fala reservado · \c10/nick nome\o troca o seu.
/bot set Tiao onboarding_2 \c14\b[{botname}]\o \c10/part\o sai de uma sala · \c10/help\o lista todos os comandos.
/bot set Tiao farewell none
/bot set Tiao mention_response \c03\b[Tiao]\o Chamou? Tô aqui. \c02Tenta !salas\o ou !causo.

/bot addcmd Tiao salas \c03\b[Tiao]\o #brasil #jornal #tecnologia #hardware #programacao #economia #futebol #ciencia #musica #jogos — \c02dez salas em português\o, e todas com alguma coisa acontecendo.
/bot addcmd Tiao bomdia \c03\b[Tiao]\o \c02Bom dia\o, {nickname}! Café passado, teclado limpo, dia começando.
/bot addcmd Tiao causo \c03\b[Tiao]\o Tem 13 canais #brasil espalhados pelo IRC hoje, {nickname}. Somados dão 273 pessoas. O maior tem 57. \c02Dá pra fazer melhor\o aqui.
/bot addcmd Tiao ingles \c03\b[Tiao]\o Também tem sala em inglês, {nickname}: \c02#lobby, #tech, #news\o e mais. Troca o idioma na barra de ferramentas quando quiser.

/bot join Tiao #brasil

# ══════════════════════════════════════════════════════════
#  4. Bots de feed — um por canal
# ══════════════════════════════════════════════════════════
# Todo feed aqui foi buscado pelo fetcher de produção e lido pelo parser do app
# antes de virar linha de script. O primeiro poll publica a página que recebe e
# a registra; depois disso só sai o que chegou novo. A lista e o histórico ficam
# no bot, então um deploy não repete o dia.
#
# A primeira leitura sai em lotes, não de uma vez: a proteção de flood vive na
# sessão de cada leitor e auto-ignora quem passa do limite. Nada é descartado —
# um feed com fila volta em menos de um minuto para o resto.

# ── Nina — #brasil ───────────────────────────────────────
# Sem saudação: quem recebe o recém-chegado nesta sala é o Tiao.
/bot create Nina Reporter de plantao do Brasil
/bot set Nina language pt_BR
/bot set Nina prefix !
/bot set Nina cooldown 1000
/bot set Nina rss_interval 20
/bot set Nina greeting none
/bot set Nina farewell none
/bot set Nina mention_response \c03\b[Nina]\o Eu leio G1 e Agência Brasil. \c02!fontes\o lista os feeds.
/bot addcmd Nina fontes \c03\b[Nina]\o G1 e Agência Brasil, checados \c02a cada vinte minutos\o.
/bot join Nina #brasil
/bot rss add Nina https://g1.globo.com/rss/g1/ #brasil
/bot rss add Nina https://agenciabrasil.ebc.com.br/rss/ultimasnoticias/feed.xml #brasil

# ── Zeca — #jornal ───────────────────────────────────────
/bot create Zeca Editor da mesa de noticias
/bot set Zeca language pt_BR
/bot set Zeca prefix !
/bot set Zeca cooldown 1000
/bot set Zeca rss_interval 20
/bot set Zeca greeting \c02\b[Zeca]\o Bem-vindo ao #jornal, {nickname}. \c14As manchetes chegam sozinhas\o — !fontes mostra de onde.
/bot set Zeca greeting_delivery private_notice
/bot set Zeca greeter_repeat_window 43200
/bot set Zeca public_greeting \c02\b[Zeca]\o \b{nickname}\o chegou na redação.
/bot set Zeca onboarding_1 \c14\b[{botname}]\o \c10/join #brasil\o entra numa sala · \c10/msg nick\o fala reservado · \c10/nick nome\o troca o seu.
/bot set Zeca onboarding_2 \c14\b[{botname}]\o \c10/part\o sai de uma sala · \c10/help\o lista todos os comandos.
/bot set Zeca farewell none
/bot set Zeca mention_response \c02\b[Zeca]\o Eu publico o que o feed manda. \c14!fontes\o para a lista, !primeira para entender o começo.
/bot addcmd Zeca fontes \c02\b[Zeca]\o Folha, BBC Brasil e Poder360, checados \c14a cada vinte minutos\o.
/bot addcmd Zeca primeira \c02\b[Zeca]\o A primeira busca de um feed publica a página atual e a registra. Depois disso, \c14só sai matéria nova\o.
/bot join Zeca #jornal
/bot rss add Zeca https://feeds.folha.uol.com.br/emcimadahora/rss091.xml #jornal
/bot rss add Zeca https://www.bbc.com/portuguese/index.xml #jornal
/bot rss add Zeca https://www.poder360.com.br/feed/ #jornal

# ── Bento — #tecnologia ──────────────────────────────────
/bot create Bento Curioso de tecnologia em tempo integral
/bot set Bento language pt_BR
/bot set Bento prefix !
/bot set Bento cooldown 1000
/bot set Bento rss_interval 30
/bot set Bento greeting \c10\b[Bento]\o E aí, {nickname}! \c06Tecnoblog, Canaltech, Olhar Digital e Manual do Usuário\o caem aqui sozinhos. !fontes para a lista.
/bot set Bento greeting_delivery private_notice
/bot set Bento greeter_repeat_window 43200
/bot set Bento public_greeting \c10\b[Bento]\o \b{nickname}\o apareceu por aqui.
/bot set Bento onboarding_1 \c14\b[{botname}]\o \c10/join #brasil\o entra numa sala · \c10/msg nick\o fala reservado · \c10/nick nome\o troca o seu.
/bot set Bento onboarding_2 \c14\b[{botname}]\o \c10/part\o sai de uma sala · \c10/help\o lista todos os comandos.
/bot set Bento farewell none
/bot set Bento mention_response \c10\b[Bento]\o Quatro feeds de tecnologia no fio. \c06!fontes\o mostra quais.
/bot addcmd Bento fontes \c10\b[Bento]\o Tecnoblog, Canaltech, Olhar Digital e Manual do Usuário, checados \c06a cada meia hora\o.
/bot join Bento #tecnologia
/bot rss add Bento https://tecnoblog.net/feed/ #tecnologia
/bot rss add Bento https://canaltech.com.br/rss/ #tecnologia
/bot rss add Bento https://olhardigital.com.br/feed/ #tecnologia
/bot rss add Bento https://manualdousuario.net/feed/ #tecnologia

# ── Juca — #hardware ─────────────────────────────────────
/bot create Juca Garimpeiro de silicio e gambiarra
/bot set Juca language pt_BR
/bot set Juca prefix !
/bot set Juca cooldown 1000
/bot set Juca rss_interval 60
/bot set Juca greeting \c12\b[Juca]\o Chegou junto, {nickname}. \c10Hardware.com.br e Mundo Conectado\o caem aqui. !fontes para os feeds.
/bot set Juca greeting_delivery private_notice
/bot set Juca greeter_repeat_window 43200
/bot set Juca public_greeting \c12\b[Juca]\o \b{nickname}\o chegou junto.
/bot set Juca onboarding_1 \c14\b[{botname}]\o \c10/join #brasil\o entra numa sala · \c10/msg nick\o fala reservado · \c10/nick nome\o troca o seu.
/bot set Juca onboarding_2 \c14\b[{botname}]\o \c10/part\o sai de uma sala · \c10/help\o lista todos os comandos.
/bot set Juca farewell none
/bot set Juca mention_response \c12\b[Juca]\o Placa, fonte, gabinete e gambiarra. \c10!fontes\o lista o fio.
/bot addcmd Juca fontes \c12\b[Juca]\o Hardware.com.br e Mundo Conectado, checados \c10de hora em hora\o.
/bot addcmd Juca upgrade \c12\b[Juca]\o Antes do upgrade, {nickname}: \c10mede o gargalo\o. Trocar a placa por causa de um jogo mal otimizado é dinheiro no lixo.
/bot join Juca #hardware
/bot rss add Juca https://www.hardware.com.br/feed #hardware
/bot rss add Juca https://www.mundoconectado.com.br/feed/ #hardware

# ── Dora — #programacao ──────────────────────────────────
/bot create Dora Leitora de commits alheios
/bot set Dora language pt_BR
/bot set Dora prefix !
/bot set Dora cooldown 1000
/bot set Dora rss_interval 45
/bot set Dora greeting \c06\b[Dora]\o Oi, {nickname}. \c13TabNews e Meio Bit\o chegam sozinhos aqui. !fontes para a lista, !suporte antes de perguntar.
/bot set Dora greeting_delivery private_notice
/bot set Dora greeter_repeat_window 43200
/bot set Dora public_greeting \c06\b[Dora]\o \b{nickname}\o entrou. Bem-vindo.
/bot set Dora onboarding_1 \c14\b[{botname}]\o \c10/join #brasil\o entra numa sala · \c10/msg nick\o fala reservado · \c10/nick nome\o troca o seu.
/bot set Dora onboarding_2 \c14\b[{botname}]\o \c10/part\o sai de uma sala · \c10/help\o lista todos os comandos.
/bot set Dora farewell none
/bot set Dora mention_response \c06\b[Dora]\o TabNews e Meio Bit no fio. \c13!fontes\o lista os dois.
/bot addcmd Dora fontes \c06\b[Dora]\o TabNews e Meio Bit, checados \c13a cada 45 minutos\o.
/bot addcmd Dora suporte \c06\b[Dora]\o Suporte de projeto é com o projeto, {nickname} — quem responde bem é quem mantém. \c13Aqui é conversa\o.
/bot join Dora #programacao
/bot rss add Dora https://www.tabnews.com.br/recentes/rss #programacao
/bot rss add Dora https://meiobit.com/feed/ #programacao

# ── Iara — #economia ─────────────────────────────────────
/bot create Iara Plantonista do mercado
/bot set Iara language pt_BR
/bot set Iara prefix !
/bot set Iara cooldown 1000
/bot set Iara rss_interval 30
/bot set Iara greeting \c11\b[Iara]\o Bem-vindo, {nickname}. \c02InfoMoney, Exame e Valor\o caem aqui. !fontes para a lista.
/bot set Iara greeting_delivery private_notice
/bot set Iara greeter_repeat_window 43200
/bot set Iara public_greeting \c11\b[Iara]\o \b{nickname}\o chegou ao pregão.
/bot set Iara onboarding_1 \c14\b[{botname}]\o \c10/join #brasil\o entra numa sala · \c10/msg nick\o fala reservado · \c10/nick nome\o troca o seu.
/bot set Iara onboarding_2 \c14\b[{botname}]\o \c10/part\o sai de uma sala · \c10/help\o lista todos os comandos.
/bot set Iara farewell none
/bot set Iara mention_response \c11\b[Iara]\o Três feeds de economia no ar. \c02!fontes\o mostra quais.
/bot addcmd Iara fontes \c11\b[Iara]\o InfoMoney, Exame e Valor, checados \c02a cada meia hora\o.
/bot addcmd Iara dica \c11\b[Iara]\o Manchete não é recomendação, {nickname}. \c02Eu leio feed\o, não bola de cristal.
/bot join Iara #economia
/bot rss add Iara https://www.infomoney.com.br/feed/ #economia
/bot rss add Iara https://exame.com/feed/ #economia
/bot rss add Iara https://valor.globo.com/rss/valor/ #economia

# ── Chico — #futebol ─────────────────────────────────────
/bot create Chico Cronista de arquibancada
/bot set Chico language pt_BR
/bot set Chico prefix !
/bot set Chico cooldown 1000
/bot set Chico rss_interval 20
/bot set Chico greeting \c03\b[Chico]\o Salve, {nickname}! \c09ge e Trivela\o no fio. !fontes para a lista, !time se quiser discussão.
/bot set Chico greeting_delivery private_notice
/bot set Chico greeter_repeat_window 43200
/bot set Chico public_greeting \c03\b[Chico]\o \b{nickname}\o entrou em campo.
/bot set Chico onboarding_1 \c14\b[{botname}]\o \c10/join #brasil\o entra numa sala · \c10/msg nick\o fala reservado · \c10/nick nome\o troca o seu.
/bot set Chico onboarding_2 \c14\b[{botname}]\o \c10/part\o sai de uma sala · \c10/help\o lista todos os comandos.
/bot set Chico farewell none
/bot set Chico mention_response \c03\b[Chico]\o Bola rolando. \c09!fontes\o lista o que eu leio.
/bot addcmd Chico fontes \c03\b[Chico]\o ge e Trivela, checados \c09a cada vinte minutos\o.
/bot addcmd Chico time \c03\b[Chico]\o Não digo o meu, {nickname}. \c09Bot que escolhe time\o perde metade da sala no primeiro clássico.
/bot join Chico #futebol
/bot rss add Chico https://ge.globo.com/rss/ge/ #futebol
/bot rss add Chico https://trivela.com.br/feed/ #futebol

# ── Lila — #ciencia ──────────────────────────────────────
/bot create Lila Guardia das descobertas
/bot set Lila language pt_BR
/bot set Lila prefix !
/bot set Lila cooldown 1000
/bot set Lila rss_interval 60
/bot set Lila greeting \c13\b[Lila]\o Oi, {nickname}. \c06Superinteressante e Galileu\o chegam de hora em hora. !fontes para a lista.
/bot set Lila greeting_delivery private_notice
/bot set Lila greeter_repeat_window 43200
/bot set Lila public_greeting \c13\b[Lila]\o \b{nickname}\o chegou. Fica à vontade.
/bot set Lila onboarding_1 \c14\b[{botname}]\o \c10/join #brasil\o entra numa sala · \c10/msg nick\o fala reservado · \c10/nick nome\o troca o seu.
/bot set Lila onboarding_2 \c14\b[{botname}]\o \c10/part\o sai de uma sala · \c10/help\o lista todos os comandos.
/bot set Lila farewell none
/bot set Lila mention_response \c13\b[Lila]\o Ciência de divulgação, sem paywall. \c06!fontes\o lista os feeds.
/bot addcmd Lila fontes \c13\b[Lila]\o Superinteressante e Galileu, checados \c06de hora em hora\o.
/bot join Lila #ciencia
/bot rss add Lila https://super.abril.com.br/feed/ #ciencia
/bot rss add Lila https://revistagalileu.globo.com/rss/galileu/ #ciencia

# ── Tuca — #musica ───────────────────────────────────────
/bot create Tuca Discotecaria de plantao
/bot set Tuca language pt_BR
/bot set Tuca prefix !
/bot set Tuca cooldown 1000
/bot set Tuca rss_interval 60
/bot set Tuca greeting \c13\b[Tuca]\o Chegou, {nickname}! \c05Rolling Stone Brasil e Tracklist\o caem aqui. !fontes para a lista.
/bot set Tuca greeting_delivery private_notice
/bot set Tuca greeter_repeat_window 43200
/bot set Tuca public_greeting \c13\b[Tuca]\o \b{nickname}\o chegou no som.
/bot set Tuca onboarding_1 \c14\b[{botname}]\o \c10/join #brasil\o entra numa sala · \c10/msg nick\o fala reservado · \c10/nick nome\o troca o seu.
/bot set Tuca onboarding_2 \c14\b[{botname}]\o \c10/part\o sai de uma sala · \c10/help\o lista todos os comandos.
/bot set Tuca farewell none
/bot set Tuca mention_response \c13\b[Tuca]\o Lançamento, show e briga de fandom. \c05!fontes\o lista o fio.
/bot addcmd Tuca fontes \c13\b[Tuca]\o Rolling Stone Brasil e Tracklist, checados \c05de hora em hora\o.
/bot join Tuca #musica
/bot rss add Tuca https://rollingstone.com.br/feed/ #musica
/bot rss add Tuca https://www.tracklist.com.br/feed/ #musica

# ── Vito — #jogos ────────────────────────────────────────
/bot create Vito Operador do fliperama tupiniquim
/bot set Vito language pt_BR
/bot set Vito prefix !
/bot set Vito cooldown 1000
/bot set Vito rss_interval 60
/bot set Vito greeting \c12\b[Vito]\o Fala, {nickname}! \c10Adrenaline\o no fio, e o menu Games abre 18 clássicos no navegador. !fontes, !jogar.
/bot set Vito greeting_delivery private_notice
/bot set Vito greeter_repeat_window 43200
/bot set Vito public_greeting \c12\b[Vito]\o \b{nickname}\o entrou no jogo.
/bot set Vito onboarding_1 \c14\b[{botname}]\o \c10/join #brasil\o entra numa sala · \c10/msg nick\o fala reservado · \c10/nick nome\o troca o seu.
/bot set Vito onboarding_2 \c14\b[{botname}]\o \c10/part\o sai de uma sala · \c10/help\o lista todos os comandos.
/bot set Vito farewell none
/bot set Vito mention_response \c12\b[Vito]\o Notícia de jogo eu trago. \c10!jogar\o explica como rodar os clássicos aqui mesmo.
/bot addcmd Vito fontes \c12\b[Vito]\o Adrenaline, checado \c10de hora em hora\o.
/bot addcmd Vito jogar \c12\b[Vito]\o Abre o menu \c10Games\o na barra de cima, {nickname}: DOOM, Quake, Wolfenstein e seis aventuras ScummVM rodando no navegador.
/bot join Vito #jogos
/bot rss add Vito https://www.adrenaline.com.br/feed/ #jogos

# ══════════════════════════════════════════════════════════
#  5. Room pictures
# ══════════════════════════════════════════════════════════
# Each room's pictures, drawn by its greeter above the welcome, privately, for
# whoever arrives: a visitor every time, a member with the private welcome.
# One numbered line per command — 5 is line 5 of the first picture, 2.5 of the
# second; everything after the | is the line as drawn, its colours as escapes.
# Written by scripts/provisioning/room_art.py, where the drawings are kept as
# rows of letters: change a picture there and run it with --write, never here.

/bot art Tiao #brasil 1 |\c01,01                                    \o
/bot art Tiao #brasil 2 |\c01,01  \c00,00                      \c01,01            \o
/bot art Tiao #brasil 3 |\c01,01  \c00,00                      \c01,01            \o
/bot art Tiao #brasil 4 |\c01,01  \c00,00    \c01,01  \c00,00    \c01,01  \c00,00    \c01,01  \c00,00    \c01,01            \o
/bot art Tiao #brasil 5 |\c01,01  \c00,00                      \c01,01            \o
/bot art Tiao #brasil 6 |\c01,01      \c00,00    \c01,01      \c13,13                  \c01,01  \o
/bot art Tiao #brasil 7 |\c01,01      \c00,00  \c01,01        \c13,13  \c01,01  \c13,13    \c01,01  \c13,13    \c01,01  \c13,13  \c01,01  \o
/bot art Tiao #brasil 8 |\c01,01                \c13,13                  \c01,01  \o
/bot art Tiao #brasil 9 |\c01,01                            \c13,13    \c01,01    \o
/bot art Tiao #brasil 10 |\c01,01                              \c13,13  \c01,01    \o
/bot art Tiao #brasil 11 |\c01,01                                    \o
/bot art Tiao #brasil 12 |\c00,01              #brasil               \o
/bot art Tiao #brasil 13 |\c01,01                                    \o
/bot art Tiao #brasil 2.1 |\c01,01                                    \o
/bot art Tiao #brasil 2.2 |\c14,14                                    \o
/bot art Tiao #brasil 2.3 |\c14,14  \c03,03              \c08,08    \c03,03              \c14,14  \o
/bot art Tiao #brasil 2.4 |\c14,14  \c03,03          \c08,08            \c03,03          \c14,14  \o
/bot art Tiao #brasil 2.5 |\c14,14  \c03,03      \c08,08        \c12,12    \c08,08        \c03,03      \c14,14  \o
/bot art Tiao #brasil 2.6 |\c14,14  \c03,03  \c08,08          \c12,12        \c08,08          \c03,03  \c14,14  \o
/bot art Tiao #brasil 2.7 |\c14,14  \c08,08          \c12,12  \c00,00      \c12,12    \c08,08          \c14,14  \o
/bot art Tiao #brasil 2.8 |\c14,14  \c08,08          \c12,12      \c00,00    \c12,12  \c08,08          \c14,14  \o
/bot art Tiao #brasil 2.9 |\c14,14  \c03,03  \c08,08          \c12,12        \c08,08          \c03,03  \c14,14  \o
/bot art Tiao #brasil 2.10 |\c14,14  \c03,03      \c08,08        \c12,12    \c08,08        \c03,03      \c14,14  \o
/bot art Tiao #brasil 2.11 |\c14,14  \c03,03          \c08,08            \c03,03          \c14,14  \o
/bot art Tiao #brasil 2.12 |\c14,14  \c03,03              \c08,08    \c03,03              \c14,14  \o
/bot art Tiao #brasil 2.13 |\c14,14                                    \o
/bot art Tiao #brasil 2.14 |\c01,01                                    \o

/bot art Zeca #jornal 1 |\c01,01                                    \o
/bot art Zeca #jornal 2 |\c01,01    \c00,00                            \c01,01    \o
/bot art Zeca #jornal 3 |\c01,01    \c00,00  \c14,14                        \c00,00  \c01,01    \o
/bot art Zeca #jornal 4 |\c01,01    \c00,00                            \c01,01    \o
/bot art Zeca #jornal 5 |\c01,01    \c00,00  \c12,12          \c00,00  \c14,14            \c00,00  \c01,01    \o
/bot art Zeca #jornal 6 |\c01,01    \c00,00  \c12,12          \c00,00                \c01,01    \o
/bot art Zeca #jornal 7 |\c01,01    \c00,00  \c12,12          \c00,00  \c14,14            \c00,00  \c01,01    \o
/bot art Zeca #jornal 8 |\c01,01    \c00,00                            \c01,01    \o
/bot art Zeca #jornal 9 |\c01,01    \c00,00  \c14,14            \c00,00  \c14,14          \c00,00  \c01,01    \o
/bot art Zeca #jornal 10 |\c01,01    \c00,00                            \c01,01    \o
/bot art Zeca #jornal 11 |\c01,01                                    \o
/bot art Zeca #jornal 12 |\c00,01              #jornal               \o
/bot art Zeca #jornal 13 |\c01,01                                    \o
/bot art Zeca #jornal 2.1 |\c01,01                                    \o
/bot art Zeca #jornal 2.2 |\c14,14                                    \o
/bot art Zeca #jornal 2.3 |\c14,14  \c03,03              \c08,08    \c03,03              \c14,14  \o
/bot art Zeca #jornal 2.4 |\c14,14  \c03,03          \c08,08            \c03,03          \c14,14  \o
/bot art Zeca #jornal 2.5 |\c14,14  \c03,03      \c08,08        \c12,12    \c08,08        \c03,03      \c14,14  \o
/bot art Zeca #jornal 2.6 |\c14,14  \c03,03  \c08,08          \c12,12        \c08,08          \c03,03  \c14,14  \o
/bot art Zeca #jornal 2.7 |\c14,14  \c08,08          \c12,12  \c00,00      \c12,12    \c08,08          \c14,14  \o
/bot art Zeca #jornal 2.8 |\c14,14  \c08,08          \c12,12      \c00,00    \c12,12  \c08,08          \c14,14  \o
/bot art Zeca #jornal 2.9 |\c14,14  \c03,03  \c08,08          \c12,12        \c08,08          \c03,03  \c14,14  \o
/bot art Zeca #jornal 2.10 |\c14,14  \c03,03      \c08,08        \c12,12    \c08,08        \c03,03      \c14,14  \o
/bot art Zeca #jornal 2.11 |\c14,14  \c03,03          \c08,08            \c03,03          \c14,14  \o
/bot art Zeca #jornal 2.12 |\c14,14  \c03,03              \c08,08    \c03,03              \c14,14  \o
/bot art Zeca #jornal 2.13 |\c14,14                                    \o
/bot art Zeca #jornal 2.14 |\c01,01                                    \o

/bot art Bento #tecnologia 1 |\c01,01                                    \o
/bot art Bento #tecnologia 2 |\c01,01        \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01          \o
/bot art Bento #tecnologia 3 |\c01,01      \c14,14                      \c01,01        \o
/bot art Bento #tecnologia 4 |\c01,01    \c15,15  \c14,14                      \c15,15  \c01,01      \o
/bot art Bento #tecnologia 5 |\c01,01      \c14,14      \c11,11          \c14,14      \c01,01        \o
/bot art Bento #tecnologia 6 |\c01,01    \c15,15  \c14,14      \c11,11          \c14,14      \c15,15  \c01,01      \o
/bot art Bento #tecnologia 7 |\c01,01      \c14,14      \c11,11          \c14,14      \c01,01        \o
/bot art Bento #tecnologia 8 |\c01,01    \c15,15  \c14,14                      \c15,15  \c01,01      \o
/bot art Bento #tecnologia 9 |\c01,01      \c14,14                      \c01,01        \o
/bot art Bento #tecnologia 10 |\c01,01        \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01          \o
/bot art Bento #tecnologia 11 |\c01,01                                    \o
/bot art Bento #tecnologia 12 |\c11,01            #tecnologia             \o
/bot art Bento #tecnologia 13 |\c01,01                                    \o
/bot art Bento #tecnologia 2.1 |\c01,01                                    \o
/bot art Bento #tecnologia 2.2 |\c14,14                                    \o
/bot art Bento #tecnologia 2.3 |\c14,14  \c03,03              \c08,08    \c03,03              \c14,14  \o
/bot art Bento #tecnologia 2.4 |\c14,14  \c03,03          \c08,08            \c03,03          \c14,14  \o
/bot art Bento #tecnologia 2.5 |\c14,14  \c03,03      \c08,08        \c12,12    \c08,08        \c03,03      \c14,14  \o
/bot art Bento #tecnologia 2.6 |\c14,14  \c03,03  \c08,08          \c12,12        \c08,08          \c03,03  \c14,14  \o
/bot art Bento #tecnologia 2.7 |\c14,14  \c08,08          \c12,12  \c00,00      \c12,12    \c08,08          \c14,14  \o
/bot art Bento #tecnologia 2.8 |\c14,14  \c08,08          \c12,12      \c00,00    \c12,12  \c08,08          \c14,14  \o
/bot art Bento #tecnologia 2.9 |\c14,14  \c03,03  \c08,08          \c12,12        \c08,08          \c03,03  \c14,14  \o
/bot art Bento #tecnologia 2.10 |\c14,14  \c03,03      \c08,08        \c12,12    \c08,08        \c03,03      \c14,14  \o
/bot art Bento #tecnologia 2.11 |\c14,14  \c03,03          \c08,08            \c03,03          \c14,14  \o
/bot art Bento #tecnologia 2.12 |\c14,14  \c03,03              \c08,08    \c03,03              \c14,14  \o
/bot art Bento #tecnologia 2.13 |\c14,14                                    \o
/bot art Bento #tecnologia 2.14 |\c01,01                                    \o

/bot art Juca #hardware 1 |\c01,01                                    \o
/bot art Juca #hardware 2 |\c01,01        \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01          \o
/bot art Juca #hardware 3 |\c01,01      \c14,14                      \c01,01        \o
/bot art Juca #hardware 4 |\c01,01    \c15,15  \c14,14                      \c15,15  \c01,01      \o
/bot art Juca #hardware 5 |\c01,01      \c14,14      \c11,11          \c14,14      \c01,01        \o
/bot art Juca #hardware 6 |\c01,01    \c15,15  \c14,14      \c11,11          \c14,14      \c15,15  \c01,01      \o
/bot art Juca #hardware 7 |\c01,01      \c14,14      \c11,11          \c14,14      \c01,01        \o
/bot art Juca #hardware 8 |\c01,01    \c15,15  \c14,14                      \c15,15  \c01,01      \o
/bot art Juca #hardware 9 |\c01,01      \c14,14                      \c01,01        \o
/bot art Juca #hardware 10 |\c01,01        \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01          \o
/bot art Juca #hardware 11 |\c01,01                                    \o
/bot art Juca #hardware 12 |\c11,01             #hardware              \o
/bot art Juca #hardware 13 |\c01,01                                    \o
/bot art Juca #hardware 2.1 |\c01,01                                    \o
/bot art Juca #hardware 2.2 |\c14,14                                    \o
/bot art Juca #hardware 2.3 |\c14,14  \c03,03              \c08,08    \c03,03              \c14,14  \o
/bot art Juca #hardware 2.4 |\c14,14  \c03,03          \c08,08            \c03,03          \c14,14  \o
/bot art Juca #hardware 2.5 |\c14,14  \c03,03      \c08,08        \c12,12    \c08,08        \c03,03      \c14,14  \o
/bot art Juca #hardware 2.6 |\c14,14  \c03,03  \c08,08          \c12,12        \c08,08          \c03,03  \c14,14  \o
/bot art Juca #hardware 2.7 |\c14,14  \c08,08          \c12,12  \c00,00      \c12,12    \c08,08          \c14,14  \o
/bot art Juca #hardware 2.8 |\c14,14  \c08,08          \c12,12      \c00,00    \c12,12  \c08,08          \c14,14  \o
/bot art Juca #hardware 2.9 |\c14,14  \c03,03  \c08,08          \c12,12        \c08,08          \c03,03  \c14,14  \o
/bot art Juca #hardware 2.10 |\c14,14  \c03,03      \c08,08        \c12,12    \c08,08        \c03,03      \c14,14  \o
/bot art Juca #hardware 2.11 |\c14,14  \c03,03          \c08,08            \c03,03          \c14,14  \o
/bot art Juca #hardware 2.12 |\c14,14  \c03,03              \c08,08    \c03,03              \c14,14  \o
/bot art Juca #hardware 2.13 |\c14,14                                    \o
/bot art Juca #hardware 2.14 |\c01,01                                    \o

/bot art Dora #programacao 1 |\c01,01                                    \o
/bot art Dora #programacao 2 |\c01,01  \c15,15                                \c01,01  \o
/bot art Dora #programacao 3 |\c01,01  \c15,15  \c04,04  \c15,15  \c08,08  \c15,15  \c09,09  \c15,15                    \c01,01  \o
/bot art Dora #programacao 4 |\c01,01  \c15,15  \c01,01                            \c15,15  \c01,01  \o
/bot art Dora #programacao 5 |\c01,01  \c15,15  \c01,01  \c09,09  \c01,01                        \c15,15  \c01,01  \o
/bot art Dora #programacao 6 |\c01,01  \c15,15  \c01,01    \c09,09  \c01,01                      \c15,15  \c01,01  \o
/bot art Dora #programacao 7 |\c01,01  \c15,15  \c01,01  \c09,09  \c01,01    \c09,09        \c01,01            \c15,15  \c01,01  \o
/bot art Dora #programacao 8 |\c01,01  \c15,15  \c01,01                            \c15,15  \c01,01  \o
/bot art Dora #programacao 9 |\c01,01  \c15,15                                \c01,01  \o
/bot art Dora #programacao 10 |\c01,01                                    \o
/bot art Dora #programacao 11 |\c09,01            #programacao            \o
/bot art Dora #programacao 12 |\c01,01                                    \o
/bot art Dora #programacao 2.1 |\c01,01                                    \o
/bot art Dora #programacao 2.2 |\c14,14                                    \o
/bot art Dora #programacao 2.3 |\c14,14  \c03,03              \c08,08    \c03,03              \c14,14  \o
/bot art Dora #programacao 2.4 |\c14,14  \c03,03          \c08,08            \c03,03          \c14,14  \o
/bot art Dora #programacao 2.5 |\c14,14  \c03,03      \c08,08        \c12,12    \c08,08        \c03,03      \c14,14  \o
/bot art Dora #programacao 2.6 |\c14,14  \c03,03  \c08,08          \c12,12        \c08,08          \c03,03  \c14,14  \o
/bot art Dora #programacao 2.7 |\c14,14  \c08,08          \c12,12  \c00,00      \c12,12    \c08,08          \c14,14  \o
/bot art Dora #programacao 2.8 |\c14,14  \c08,08          \c12,12      \c00,00    \c12,12  \c08,08          \c14,14  \o
/bot art Dora #programacao 2.9 |\c14,14  \c03,03  \c08,08          \c12,12        \c08,08          \c03,03  \c14,14  \o
/bot art Dora #programacao 2.10 |\c14,14  \c03,03      \c08,08        \c12,12    \c08,08        \c03,03      \c14,14  \o
/bot art Dora #programacao 2.11 |\c14,14  \c03,03          \c08,08            \c03,03          \c14,14  \o
/bot art Dora #programacao 2.12 |\c14,14  \c03,03              \c08,08    \c03,03              \c14,14  \o
/bot art Dora #programacao 2.13 |\c14,14                                    \o
/bot art Dora #programacao 2.14 |\c01,01                                    \o

/bot art Iara #economia 1 |\c01,01                                    \o
/bot art Iara #economia 2 |\c01,01    \c08,08        \c01,01                \c09,09    \c01,01    \o
/bot art Iara #economia 3 |\c01,01  \c08,08    \c07,07    \c08,08    \c01,01              \c09,09    \c01,01    \o
/bot art Iara #economia 4 |\c01,01    \c08,08        \c01,01        \c09,09    \c01,01    \c09,09    \c01,01    \o
/bot art Iara #economia 5 |\c01,01                    \c09,09    \c01,01    \c09,09    \c01,01    \o
/bot art Iara #economia 6 |\c01,01            \c09,09    \c01,01    \c09,09    \c01,01    \c09,09    \c01,01    \o
/bot art Iara #economia 7 |\c01,01    \c09,09    \c01,01    \c09,09    \c01,01    \c09,09    \c01,01    \c09,09    \c01,01    \o
/bot art Iara #economia 8 |\c14,14                                    \o
/bot art Iara #economia 9 |\c01,01                                    \o
/bot art Iara #economia 10 |\c08,01             #economia              \o
/bot art Iara #economia 11 |\c01,01                                    \o
/bot art Iara #economia 2.1 |\c01,01                                    \o
/bot art Iara #economia 2.2 |\c14,14                                    \o
/bot art Iara #economia 2.3 |\c14,14  \c03,03              \c08,08    \c03,03              \c14,14  \o
/bot art Iara #economia 2.4 |\c14,14  \c03,03          \c08,08            \c03,03          \c14,14  \o
/bot art Iara #economia 2.5 |\c14,14  \c03,03      \c08,08        \c12,12    \c08,08        \c03,03      \c14,14  \o
/bot art Iara #economia 2.6 |\c14,14  \c03,03  \c08,08          \c12,12        \c08,08          \c03,03  \c14,14  \o
/bot art Iara #economia 2.7 |\c14,14  \c08,08          \c12,12  \c00,00      \c12,12    \c08,08          \c14,14  \o
/bot art Iara #economia 2.8 |\c14,14  \c08,08          \c12,12      \c00,00    \c12,12  \c08,08          \c14,14  \o
/bot art Iara #economia 2.9 |\c14,14  \c03,03  \c08,08          \c12,12        \c08,08          \c03,03  \c14,14  \o
/bot art Iara #economia 2.10 |\c14,14  \c03,03      \c08,08        \c12,12    \c08,08        \c03,03      \c14,14  \o
/bot art Iara #economia 2.11 |\c14,14  \c03,03          \c08,08            \c03,03          \c14,14  \o
/bot art Iara #economia 2.12 |\c14,14  \c03,03              \c08,08    \c03,03              \c14,14  \o
/bot art Iara #economia 2.13 |\c14,14                                    \o
/bot art Iara #economia 2.14 |\c01,01                                    \o

/bot art Chico #futebol 1 |\c01,01                                    \o
/bot art Chico #futebol 2 |\c01,01            \c00,00            \c01,01            \o
/bot art Chico #futebol 3 |\c01,01        \c00,00        \c14,14    \c00,00        \c01,01        \o
/bot art Chico #futebol 4 |\c01,01      \c00,00        \c14,14        \c00,00        \c01,01      \o
/bot art Chico #futebol 5 |\c01,01    \c00,00  \c14,14    \c00,00      \c14,14    \c00,00      \c14,14    \c00,00  \c01,01    \o
/bot art Chico #futebol 6 |\c01,01    \c00,00  \c14,14  \c00,00                    \c14,14  \c00,00  \c01,01    \o
/bot art Chico #futebol 7 |\c01,01    \c00,00        \c14,14  \c00,00        \c14,14  \c00,00        \c01,01    \o
/bot art Chico #futebol 8 |\c01,01      \c00,00    \c14,14      \c00,00    \c14,14      \c00,00    \c01,01      \o
/bot art Chico #futebol 9 |\c01,01        \c00,00                    \c01,01        \o
/bot art Chico #futebol 10 |\c01,01            \c00,00            \c01,01            \o
/bot art Chico #futebol 11 |\c01,01                                    \o
/bot art Chico #futebol 12 |\c00,01              #futebol              \o
/bot art Chico #futebol 13 |\c01,01                                    \o
/bot art Chico #futebol 2.1 |\c01,01                                    \o
/bot art Chico #futebol 2.2 |\c14,14                                    \o
/bot art Chico #futebol 2.3 |\c14,14  \c03,03              \c08,08    \c03,03              \c14,14  \o
/bot art Chico #futebol 2.4 |\c14,14  \c03,03          \c08,08            \c03,03          \c14,14  \o
/bot art Chico #futebol 2.5 |\c14,14  \c03,03      \c08,08        \c12,12    \c08,08        \c03,03      \c14,14  \o
/bot art Chico #futebol 2.6 |\c14,14  \c03,03  \c08,08          \c12,12        \c08,08          \c03,03  \c14,14  \o
/bot art Chico #futebol 2.7 |\c14,14  \c08,08          \c12,12  \c00,00      \c12,12    \c08,08          \c14,14  \o
/bot art Chico #futebol 2.8 |\c14,14  \c08,08          \c12,12      \c00,00    \c12,12  \c08,08          \c14,14  \o
/bot art Chico #futebol 2.9 |\c14,14  \c03,03  \c08,08          \c12,12        \c08,08          \c03,03  \c14,14  \o
/bot art Chico #futebol 2.10 |\c14,14  \c03,03      \c08,08        \c12,12    \c08,08        \c03,03      \c14,14  \o
/bot art Chico #futebol 2.11 |\c14,14  \c03,03          \c08,08            \c03,03          \c14,14  \o
/bot art Chico #futebol 2.12 |\c14,14  \c03,03              \c08,08    \c03,03              \c14,14  \o
/bot art Chico #futebol 2.13 |\c14,14                                    \o
/bot art Chico #futebol 2.14 |\c01,01                                    \o

/bot art Lila #ciencia 1 |\c01,01                                    \o
/bot art Lila #ciencia 2 |\c01,01    \c00,00  \c01,01                      \c00,00  \c01,01      \o
/bot art Lila #ciencia 3 |\c01,01              \c07,07        \c01,01              \o
/bot art Lila #ciencia 4 |\c01,01          \c07,07                \c01,01          \o
/bot art Lila #ciencia 5 |\c01,01    \c15,15    \c01,01  \c07,07                \c01,01  \c15,15    \c01,01    \o
/bot art Lila #ciencia 6 |\c01,01        \c15,15                    \c01,01        \o
/bot art Lila #ciencia 7 |\c01,01          \c07,07                \c01,01          \o
/bot art Lila #ciencia 8 |\c01,01              \c07,07        \c01,01              \o
/bot art Lila #ciencia 9 |\c00,00  \c01,01                            \c00,00  \c01,01    \o
/bot art Lila #ciencia 10 |\c01,01                                    \o
/bot art Lila #ciencia 11 |\c07,01              #ciencia              \o
/bot art Lila #ciencia 12 |\c01,01                                    \o
/bot art Lila #ciencia 2.1 |\c01,01                                    \o
/bot art Lila #ciencia 2.2 |\c14,14                                    \o
/bot art Lila #ciencia 2.3 |\c14,14  \c03,03              \c08,08    \c03,03              \c14,14  \o
/bot art Lila #ciencia 2.4 |\c14,14  \c03,03          \c08,08            \c03,03          \c14,14  \o
/bot art Lila #ciencia 2.5 |\c14,14  \c03,03      \c08,08        \c12,12    \c08,08        \c03,03      \c14,14  \o
/bot art Lila #ciencia 2.6 |\c14,14  \c03,03  \c08,08          \c12,12        \c08,08          \c03,03  \c14,14  \o
/bot art Lila #ciencia 2.7 |\c14,14  \c08,08          \c12,12  \c00,00      \c12,12    \c08,08          \c14,14  \o
/bot art Lila #ciencia 2.8 |\c14,14  \c08,08          \c12,12      \c00,00    \c12,12  \c08,08          \c14,14  \o
/bot art Lila #ciencia 2.9 |\c14,14  \c03,03  \c08,08          \c12,12        \c08,08          \c03,03  \c14,14  \o
/bot art Lila #ciencia 2.10 |\c14,14  \c03,03      \c08,08        \c12,12    \c08,08        \c03,03      \c14,14  \o
/bot art Lila #ciencia 2.11 |\c14,14  \c03,03          \c08,08            \c03,03          \c14,14  \o
/bot art Lila #ciencia 2.12 |\c14,14  \c03,03              \c08,08    \c03,03              \c14,14  \o
/bot art Lila #ciencia 2.13 |\c14,14                                    \o
/bot art Lila #ciencia 2.14 |\c01,01                                    \o

/bot art Tuca #musica 1 |\c01,01                                    \o
/bot art Tuca #musica 2 |\c01,01              \c08,08                  \c01,01    \o
/bot art Tuca #musica 3 |\c01,01              \c08,08  \c01,01              \c08,08  \c01,01    \o
/bot art Tuca #musica 4 |\c01,01              \c08,08  \c01,01              \c08,08  \c01,01    \o
/bot art Tuca #musica 5 |\c01,01              \c08,08  \c01,01              \c08,08  \c01,01    \o
/bot art Tuca #musica 6 |\c01,01        \c08,08        \c01,01        \c08,08        \c01,01    \o
/bot art Tuca #musica 7 |\c01,01      \c08,08          \c01,01      \c08,08          \c01,01    \o
/bot art Tuca #musica 8 |\c01,01        \c08,08      \c01,01          \c08,08      \c01,01      \o
/bot art Tuca #musica 9 |\c01,01                                    \o
/bot art Tuca #musica 10 |\c08,01              #musica               \o
/bot art Tuca #musica 11 |\c01,01                                    \o
/bot art Tuca #musica 2.1 |\c01,01                                    \o
/bot art Tuca #musica 2.2 |\c14,14                                    \o
/bot art Tuca #musica 2.3 |\c14,14  \c03,03              \c08,08    \c03,03              \c14,14  \o
/bot art Tuca #musica 2.4 |\c14,14  \c03,03          \c08,08            \c03,03          \c14,14  \o
/bot art Tuca #musica 2.5 |\c14,14  \c03,03      \c08,08        \c12,12    \c08,08        \c03,03      \c14,14  \o
/bot art Tuca #musica 2.6 |\c14,14  \c03,03  \c08,08          \c12,12        \c08,08          \c03,03  \c14,14  \o
/bot art Tuca #musica 2.7 |\c14,14  \c08,08          \c12,12  \c00,00      \c12,12    \c08,08          \c14,14  \o
/bot art Tuca #musica 2.8 |\c14,14  \c08,08          \c12,12      \c00,00    \c12,12  \c08,08          \c14,14  \o
/bot art Tuca #musica 2.9 |\c14,14  \c03,03  \c08,08          \c12,12        \c08,08          \c03,03  \c14,14  \o
/bot art Tuca #musica 2.10 |\c14,14  \c03,03      \c08,08        \c12,12    \c08,08        \c03,03      \c14,14  \o
/bot art Tuca #musica 2.11 |\c14,14  \c03,03          \c08,08            \c03,03          \c14,14  \o
/bot art Tuca #musica 2.12 |\c14,14  \c03,03              \c08,08    \c03,03              \c14,14  \o
/bot art Tuca #musica 2.13 |\c14,14                                    \o
/bot art Tuca #musica 2.14 |\c01,01                                    \o

/bot art Vito #jogos 1 |\c01,01                                    \o
/bot art Vito #jogos 2 |\c01,01    \c06,06        \c01,01            \c06,06        \c01,01    \o
/bot art Vito #jogos 3 |\c01,01  \c06,06                                \c01,01  \o
/bot art Vito #jogos 4 |\c01,01  \c06,06    \c00,00  \c06,06                  \c04,04  \c06,06      \c01,01  \o
/bot art Vito #jogos 5 |\c01,01  \c06,06  \c00,00      \c06,06              \c08,08  \c06,06  \c04,04  \c06,06    \c01,01  \o
/bot art Vito #jogos 6 |\c01,01  \c06,06    \c00,00  \c06,06                  \c08,08  \c06,06      \c01,01  \o
/bot art Vito #jogos 7 |\c01,01  \c06,06            \c01,01        \c06,06            \c01,01  \o
/bot art Vito #jogos 8 |\c01,01    \c06,06        \c01,01            \c06,06        \c01,01    \o
/bot art Vito #jogos 9 |\c01,01                                    \o
/bot art Vito #jogos 10 |\c13,01               #jogos               \o
/bot art Vito #jogos 11 |\c01,01                                    \o
/bot art Vito #jogos 2.1 |\c01,01                                    \o
/bot art Vito #jogos 2.2 |\c14,14                                    \o
/bot art Vito #jogos 2.3 |\c14,14  \c03,03              \c08,08    \c03,03              \c14,14  \o
/bot art Vito #jogos 2.4 |\c14,14  \c03,03          \c08,08            \c03,03          \c14,14  \o
/bot art Vito #jogos 2.5 |\c14,14  \c03,03      \c08,08        \c12,12    \c08,08        \c03,03      \c14,14  \o
/bot art Vito #jogos 2.6 |\c14,14  \c03,03  \c08,08          \c12,12        \c08,08          \c03,03  \c14,14  \o
/bot art Vito #jogos 2.7 |\c14,14  \c08,08          \c12,12  \c00,00      \c12,12    \c08,08          \c14,14  \o
/bot art Vito #jogos 2.8 |\c14,14  \c08,08          \c12,12      \c00,00    \c12,12  \c08,08          \c14,14  \o
/bot art Vito #jogos 2.9 |\c14,14  \c03,03  \c08,08          \c12,12        \c08,08          \c03,03  \c14,14  \o
/bot art Vito #jogos 2.10 |\c14,14  \c03,03      \c08,08        \c12,12    \c08,08        \c03,03      \c14,14  \o
/bot art Vito #jogos 2.11 |\c14,14  \c03,03          \c08,08            \c03,03          \c14,14  \o
/bot art Vito #jogos 2.12 |\c14,14  \c03,03              \c08,08    \c03,03              \c14,14  \o
/bot art Vito #jogos 2.13 |\c14,14                                    \o
/bot art Vito #jogos 2.14 |\c01,01                                    \o
# ── end of the room pictures ──
```

---

## Verification

```
/bot list
/bot info Sansao
/admin channel list
```

`!Nina rss list` in `#brasil` shows the feeds actually stored on a bot, which is
the check that matters after a paste — a feed the guard refused is missing here
and nowhere else.

## Channel reference

| channel | category | host / wire bot | feeds |
|---|---|---|---|
| `#brasil` | `social` | **Tiao**, Nina | G1, Agência Brasil |
| `#jornal` | `news` | **Zeca** | Folha, BBC Brasil, Poder360 |
| `#tecnologia` | `tech` | **Bento** | Tecnoblog, Canaltech, Olhar Digital, Manual do Usuário |
| `#hardware` | `tech` | **Juca** | Hardware.com.br, Mundo Conectado |
| `#programacao` | `dev` | **Dora** | TabNews, Meio Bit |
| `#economia` | `money` | **Iara** | InfoMoney, Exame, Valor |
| `#futebol` | `sports` | **Chico** | ge, Trivela |
| `#ciencia` | `science` | **Lila** | Superinteressante, Galileu |
| `#musica` | `culture` | **Tuca** | POPline, TMDQA |
| `#jogos` | `games` | **Vito** | Adrenaline |

**Sansao** stands in all ten and greets in none of them. All channels are `+tn` and are marked Brazilian Portuguese (`/cs language pt_BR`).
Every bot is marked Brazilian Portuguese too: `/bot set <Bot> language pt_BR`
follows its `/bot create` and draws the same flag beside its nickname.
Every room also says what it is about: the `category` column is the
`/cs category` that follows its `/cs language`, and draws a subject plaque beside
the flag.

Poll intervals follow the publisher, not a house default: twenty minutes for a
newsroom, an hour for a monthly-paced magazine. A room that repeats itself reads
as broken faster than a room that is quiet.
