# RetroHexChat — Russian Rooms — `ru`

Ten channels, twelve bots, twenty-one verified feeds. Documentation in English
for the operator; everything a user reads is in Russian.

Room names are transliterated rather than translated — `#novosti`, `#zhelezo`,
`#nauchpop`. The client only turns ASCII channel mentions into links, and a Russian
speaker types `zhelezo` far more readily than `hardware`. It is also what the
Russian-speaking corner of IRC has always done.

`#zhelezo` — literally "iron" — is the room the English script has no name for:
iXBT and Overclockers are a hardware press with no English counterpart at that
volume.

## Prerequisite

Run [`en.md`](en.md) first. Paste the block below into the Admin Console in one
shot, logged in as an admin who has `/identify`-ed.

## Full script

```
# ══════════════════════════════════════════════════════════
#  RetroHexChat — Установка ru
#  10 каналов · 12 ботов · ленты проверены по одной
# ══════════════════════════════════════════════════════════

# ── 1. Каналы ────────────────────────────────────────────

/join #russkiy
/cs register
/cs language ru
/cs category social
/topic Русскоязычный канал — заходи, садись, разговариваем. Кофе за счёт заведения.
/mode +tn

/join #novosti
/cs register
/cs language ru
/cs category news
/topic Новости — ТАСС, «Интерфакс», «Коммерсантъ» и «Медуза», прямо из лент. !Grisha istochniki покажет список.
/mode +tn

/join #tehnologii
/cs register
/cs language ru
/cs category tech
/topic Технологии — 3DNews и CNews. Поддержка проекта живёт у проекта; здесь просто разговор.
/mode +tn

/join #zhelezo
/cs register
/cs language ru
/cs category tech
/topic Железо — iXBT и Overclockers. Платы, корпуса, разгон и то, что из этого выходит.
/mode +tn

/join #razrabotka
/cs register
/cs language ru
/cs category dev
/topic Разработка — «Хабр» и «Код». Байки, разборы и чужие коммиты.
/mode +tn

/join #opensource
/cs register
/cs language ru
/cs category dev
/topic Открытый код — OpenNET на проводе. Релизы, ядра, дистрибутивы.
/mode +tn

/join #igry
/cs register
/cs language ru
/cs category news
/topic Игры — DTF и StopGame. А поиграть по-настоящему — меню Games: 18 классических игр прямо в браузере.
/mode +tn

/join #nauchpop
/cs register
/cs language ru
/cs category science
/topic Научпоп — N+1, «Элементы» и Naked Science. Глупых вопросов не бывает, бывают незаданные.
/mode +tn

/join #ekonomika
/cs register
/cs language ru
/cs category money
/topic Экономика — РБК и vc.ru. Заголовок — это не рекомендация.
/mode +tn

/join #futbol
/cs register
/cs language ru
/cs category sports
/topic Футбол — «Чемпионат» на проводе. Таблица, трансферы и обычный спор.
/mode +tn

# ══════════════════════════════════════════════════════════
#  2. Storozh — модерация, все каналы
# ══════════════════════════════════════════════════════════
# У каждого языка свой модератор: предупреждение, которое не читают, — не
# предупреждение. Молчит на входе и выходе — он стоит во всех десяти каналах, а
# вышибала, здоровающийся дважды, выглядит как сбой.
/bot create Storozh Nachalnik tishiny i vezhlivosti
/bot set Storozh language ru
/bot set Storozh prefix !
/bot set Storozh cooldown 1000
/bot set Storozh mod_action warn
/bot set Storozh mod_spam 5
/bot set Storozh mod_flood 8
/bot set Storozh mod_warn \c04\b[Storozh]\o Полегче, {nickname}. \c05Вежливо\o — приятнее, а времени у меня много.
/bot set Storozh greeting none
/bot set Storozh farewell none
/bot set Storozh mention_response \c04\b[Storozh]\o Смотрю. \c05Всегда смотрю\o. Веди себя прилично — и всё будет хорошо.

/bot addcmd Storozh pravila \c04\b[Storozh]\o Коротко: \c05не будь придурком\o. Длинной версии нет.
/bot addcmd Storozh zhaloba \c04\b[Storozh]\o Увидел странное? \c05Напиши админу\o. Я делаю автоматику, люди — остальное.

/bot join Storozh #russkiy
/bot join Storozh #novosti
/bot join Storozh #tehnologii
/bot join Storozh #zhelezo
/bot join Storozh #razrabotka
/bot join Storozh #opensource
/bot join Storozh #igry
/bot join Storozh #nauchpop
/bot join Storozh #ekonomika
/bot join Storozh #futbol

# ══════════════════════════════════════════════════════════
#  3. Alyona — хозяйка #russkiy
# ══════════════════════════════════════════════════════════
# Приветствие приватным notice: новичок получает подсказки внутри канала, не
# засоряя историю остальным.
/bot create Alyona Hozyayka russkogo kanala
/bot set Alyona language ru
/bot set Alyona prefix !
/bot set Alyona cooldown 1000
/bot set Alyona dice_default 1d20
/bot set Alyona greeting \c03\b[Alyona]\o Привет, {nickname}! Я Alyona. \c02Попробуй !kanaly\o, !dobroeutro или !angliyskiy. Располагайся.
/bot set Alyona greeting_delivery private_notice
/bot set Alyona greeter_repeat_window 43200
/bot set Alyona public_greeting \c03\b[Alyona]\o \b{nickname}\o только что зашёл. Располагайся.
/bot set Alyona onboarding_1 \c14\b[{botname}]\o \c10/join #russkiy\o — войти в комнату · \c10/msg ник\o — личное сообщение · \c10/nick имя\o — сменить ник.
/bot set Alyona onboarding_2 \c14\b[{botname}]\o \c10/part\o — выйти из комнаты · \c10/help\o — список всех команд.
/bot set Alyona farewell none
/bot set Alyona mention_response \c03\b[Alyona]\o Звали? Я здесь. \c02Попробуй !kanaly\o.

/bot addcmd Alyona kanaly \c03\b[Alyona]\o #russkiy #novosti #tehnologii #zhelezo #razrabotka #opensource #igry #nauchpop #ekonomika #futbol — \c02десять русскоязычных каналов\o, и в каждом что-то происходит.
/bot addcmd Alyona dobroeutro \c03\b[Alyona]\o \c02Доброе утро\o, {nickname}. Кофе сварен, клавиатура чистая, день начался.
/bot addcmd Alyona angliyskiy \c03\b[Alyona]\o Есть и англоязычные каналы, {nickname}: \c02#lobby, #tech, #news\o и другие. Язык меняется на панели инструментов.
/bot addcmd Alyona translit \c03\b[Alyona]\o Названия каналов латиницей, {nickname} — \c02клиент делает ссылкой только ASCII\o. Внутри канала пиши как обычно.

/bot join Alyona #russkiy

# ══════════════════════════════════════════════════════════
#  4. Ленточные боты — по одному на канал
# ══════════════════════════════════════════════════════════
# Каждый адрес ниже скачан продакшен-фетчером и разобран парсером приложения
# до того, как попал сюда. Первый опрос публикует полученную страницу и
# запоминает её; дальше выходит только новое.
#
# Первое чтение выходит порциями, а не разом: защита от флуда живёт в сессии
# каждого читателя и авто-игнорирует того, кто её превысил. Ничего не теряется —
# лента с очередью возвращается за остатком меньше чем через минуту.

# ── Fedya — #russkiy ─────────────────────────────────────
# Без приветствия: в этом канале встречает Alyona.
/bot create Fedya Reporter na dezhurstve
/bot set Fedya language ru
/bot set Fedya prefix !
/bot set Fedya cooldown 1000
/bot set Fedya rss_interval 20
/bot set Fedya greeting none
/bot set Fedya farewell none
/bot set Fedya mention_response \c03\b[Fedya]\o Читаю «Ленту» и РИА. \c02!istochniki\o покажет ленты.
/bot addcmd Fedya istochniki \c03\b[Fedya]\o «Лента.ру» и РИА Новости, опрос \c02каждые двадцать минут\o.
/bot join Fedya #russkiy
/bot rss add Fedya https://lenta.ru/rss #russkiy
/bot rss add Fedya https://ria.ru/export/rss2/archive/index.xml #russkiy

# ── Grisha — #novosti ────────────────────────────────────
/bot create Grisha Redaktor novostnogo stola
/bot set Grisha language ru
/bot set Grisha prefix !
/bot set Grisha cooldown 1000
/bot set Grisha rss_interval 20
/bot set Grisha greeting \c02\b[Grisha]\o Добро пожаловать в #novosti, {nickname}. \c14Заголовки приходят сами\o — !istochniki скажет откуда.
/bot set Grisha greeting_delivery private_notice
/bot set Grisha greeter_repeat_window 43200
/bot set Grisha public_greeting \c02\b[Grisha]\o \b{nickname}\o заходит в редакцию.
/bot set Grisha onboarding_1 \c14\b[{botname}]\o \c10/join #russkiy\o — войти в комнату · \c10/msg ник\o — личное сообщение · \c10/nick имя\o — сменить ник.
/bot set Grisha onboarding_2 \c14\b[{botname}]\o \c10/part\o — выйти из комнаты · \c10/help\o — список всех команд.
/bot set Grisha farewell none
/bot set Grisha mention_response \c02\b[Grisha]\o Публикую то, что присылает лента. \c14!istochniki\o — список, !pervyy — про остальное.
/bot addcmd Grisha istochniki \c02\b[Grisha]\o ТАСС, «Интерфакс», «Коммерсантъ» и «Медуза», опрос \c14каждые двадцать минут\o.
/bot addcmd Grisha pervyy \c02\b[Grisha]\o Первый опрос ленты публикует текущую страницу и запоминает её. Дальше \c14выходит только новое\o.
/bot join Grisha #novosti
/bot rss add Grisha https://tass.ru/rss/v2.xml #novosti
/bot rss add Grisha https://www.interfax.ru/rss.asp #novosti
/bot rss add Grisha https://www.kommersant.ru/RSS/news.xml #novosti
/bot rss add Grisha https://meduza.io/rss/all #novosti

# ── Semyon — #tehnologii ─────────────────────────────────
/bot create Semyon Obozrevatel tehnologiy
/bot set Semyon language ru
/bot set Semyon prefix !
/bot set Semyon cooldown 1000
/bot set Semyon rss_interval 30
/bot set Semyon greeting \c12\b[Semyon]\o Привет, {nickname}. \c10 3DNews и CNews\o падают сюда сами. !istochniki — список, !podderzhka — до вопроса.
/bot set Semyon greeting_delivery private_notice
/bot set Semyon greeter_repeat_window 43200
/bot set Semyon public_greeting \c12\b[Semyon]\o \b{nickname}\o здесь. Добро пожаловать.
/bot set Semyon onboarding_1 \c14\b[{botname}]\o \c10/join #russkiy\o — войти в комнату · \c10/msg ник\o — личное сообщение · \c10/nick имя\o — сменить ник.
/bot set Semyon onboarding_2 \c14\b[{botname}]\o \c10/part\o — выйти из комнаты · \c10/help\o — список всех команд.
/bot set Semyon farewell none
/bot set Semyon mention_response \c12\b[Semyon]\o Две технологические ленты на проводе. \c10!istochniki\o скажет какие.
/bot addcmd Semyon istochniki \c12\b[Semyon]\o 3DNews и CNews, опрос \c10каждые полчаса\o.
/bot addcmd Semyon podderzhka \c12\b[Semyon]\o Поддержка проекта — у проекта, {nickname}: там отвечают те, кто его пишет. \c10Здесь — разговор\o.
/bot join Semyon #tehnologii
/bot rss add Semyon https://3dnews.ru/news/rss/ #tehnologii
/bot rss add Semyon https://www.cnews.ru/inc/rss/news.xml #tehnologii

# ── Zhora — #zhelezo ─────────────────────────────────────
/bot create Zhora Sobiratel sistemnykh blokov
/bot set Zhora language ru
/bot set Zhora prefix !
/bot set Zhora cooldown 1000
/bot set Zhora rss_interval 45
/bot set Zhora greeting \c11\b[Zhora]\o Заходи, {nickname}. \c14iXBT и Overclockers\o на проводе. !istochniki — список, !apgreyd — до покупки.
/bot set Zhora greeting_delivery private_notice
/bot set Zhora greeter_repeat_window 43200
/bot set Zhora public_greeting \c11\b[Zhora]\o \b{nickname}\o на месте. Привет.
/bot set Zhora onboarding_1 \c14\b[{botname}]\o \c10/join #russkiy\o — войти в комнату · \c10/msg ник\o — личное сообщение · \c10/nick имя\o — сменить ник.
/bot set Zhora onboarding_2 \c14\b[{botname}]\o \c10/part\o — выйти из комнаты · \c10/help\o — список всех команд.
/bot set Zhora farewell none
/bot set Zhora mention_response \c11\b[Zhora]\o Платы, корпуса, разгон. \c14!istochniki\o покажет провод.
/bot addcmd Zhora istochniki \c11\b[Zhora]\o iXBT и Overclockers, опрос \c14каждые 45 минут\o.
/bot addcmd Zhora apgreyd \c11\b[Zhora]\o Перед апгрейдом \c14найди узкое место\o, {nickname}. Новая видеокарта из-за плохо оптимизированной игры — деньги на ветер.
/bot join Zhora #zhelezo
/bot rss add Zhora https://www.ixbt.com/export/articles.rss #zhelezo
/bot rss add Zhora https://overclockers.ru/rss/all.rss #zhelezo

# ── Kolya — #razrabotka ──────────────────────────────────
/bot create Kolya Chitatel chuzhikh kommitov
/bot set Kolya language ru
/bot set Kolya prefix !
/bot set Kolya cooldown 1000
/bot set Kolya rss_interval 30
/bot set Kolya greeting \c06\b[Kolya]\o Привет, {nickname}. \c13«Хабр» и «Код»\o приходят сюда сами. !istochniki — список.
/bot set Kolya greeting_delivery private_notice
/bot set Kolya greeter_repeat_window 43200
/bot set Kolya public_greeting \c06\b[Kolya]\o \b{nickname}\o присоединился.
/bot set Kolya onboarding_1 \c14\b[{botname}]\o \c10/join #russkiy\o — войти в комнату · \c10/msg ник\o — личное сообщение · \c10/nick имя\o — сменить ник.
/bot set Kolya onboarding_2 \c14\b[{botname}]\o \c10/part\o — выйти из комнаты · \c10/help\o — список всех команд.
/bot set Kolya farewell none
/bot set Kolya mention_response \c06\b[Kolya]\o Читаю «Хабр» и «Код». \c13!istochniki\o — список.
/bot addcmd Kolya istochniki \c06\b[Kolya]\o «Хабр» и «Код», опрос \c13каждые полчаса\o.
/bot join Kolya #razrabotka
/bot rss add Kolya https://habr.com/ru/rss/all/all/?fl=ru #razrabotka
/bot rss add Kolya https://thecode.media/feed/ #razrabotka

# ── Pingvin — #opensource ────────────────────────────────
/bot create Pingvin Hranitel relizov
/bot set Pingvin language ru
/bot set Pingvin prefix !
/bot set Pingvin cooldown 1000
/bot set Pingvin rss_interval 30
/bot set Pingvin greeting \c03\b[Pingvin]\o Добро пожаловать, {nickname}. \c09OpenNET\o на проводе — релизы, ядра, дистрибутивы. !istochniki, !pochemu.
/bot set Pingvin greeting_delivery private_notice
/bot set Pingvin greeter_repeat_window 43200
/bot set Pingvin public_greeting \c03\b[Pingvin]\o \b{nickname}\o здесь. Добро пожаловать.
/bot set Pingvin onboarding_1 \c14\b[{botname}]\o \c10/join #russkiy\o — войти в комнату · \c10/msg ник\o — личное сообщение · \c10/nick имя\o — сменить ник.
/bot set Pingvin onboarding_2 \c14\b[{botname}]\o \c10/part\o — выйти из комнаты · \c10/help\o — список всех команд.
/bot set Pingvin farewell none
/bot set Pingvin mention_response \c03\b[Pingvin]\o Я ношу новости открытого кода. \c09!istochniki\o — список.
/bot addcmd Pingvin istochniki \c03\b[Pingvin]\o OpenNET, опрос \c09каждые полчаса\o.
/bot addcmd Pingvin pochemu \c03\b[Pingvin]\o Поддержка проекта стоит ровно столько, сколько стоят его мейнтейнеры, {nickname}, а их здесь нет. \c09Новости\o — другое дело: их по-русски никто не носил.
/bot join Pingvin #opensource
/bot rss add Pingvin https://www.opennet.ru/opennews/opennews_all_utf.rss #opensource

# ── Vitya — #igry ────────────────────────────────────────
/bot create Vitya Operator igrovogo zala
/bot set Vitya language ru
/bot set Vitya prefix !
/bot set Vitya cooldown 1000
/bot set Vitya rss_interval 45
/bot set Vitya greeting \c12\b[Vitya]\o Заходи, {nickname}! \c10DTF и StopGame\o на проводе, а меню Games открывает 18 классических игр в браузере. !istochniki, !igrat.
/bot set Vitya greeting_delivery private_notice
/bot set Vitya greeter_repeat_window 43200
/bot set Vitya public_greeting \c12\b[Vitya]\o \b{nickname}\o вошёл в игру.
/bot set Vitya onboarding_1 \c14\b[{botname}]\o \c10/join #russkiy\o — войти в комнату · \c10/msg ник\o — личное сообщение · \c10/nick имя\o — сменить ник.
/bot set Vitya onboarding_2 \c14\b[{botname}]\o \c10/part\o — выйти из комнаты · \c10/help\o — список всех команд.
/bot set Vitya farewell none
/bot set Vitya mention_response \c12\b[Vitya]\o Новости про игры — это ко мне. \c10!igrat\o расскажет, как поиграть прямо здесь.
/bot addcmd Vitya istochniki \c12\b[Vitya]\o DTF и StopGame, опрос \c10каждые 45 минут\o.
/bot addcmd Vitya igrat \c12\b[Vitya]\o Открой меню \c10Games\o на верхней панели, {nickname}: DOOM, Quake, Wolfenstein и шесть приключений ScummVM — всё в браузере.
/bot join Vitya #igry
/bot rss add Vitya https://dtf.ru/rss #igry
/bot rss add Vitya https://rss.stopgame.ru/rss_news.xml #igry

# ── Sofya — #nauchpop ───────────────────────────────────────
/bot create Sofya Hranitelnitsa nablyudeniy
/bot set Sofya language ru
/bot set Sofya prefix !
/bot set Sofya cooldown 1000
/bot set Sofya rss_interval 60
/bot set Sofya greeting \c13\b[Sofya]\o Здравствуй, {nickname}. \c06N+1, «Элементы» и Naked Science\o приходят каждый час. !istochniki — список.
/bot set Sofya greeting_delivery private_notice
/bot set Sofya greeter_repeat_window 43200
/bot set Sofya public_greeting \c13\b[Sofya]\o \b{nickname}\o с нами. Добро пожаловать.
/bot set Sofya onboarding_1 \c14\b[{botname}]\o \c10/join #russkiy\o — войти в комнату · \c10/msg ник\o — личное сообщение · \c10/nick имя\o — сменить ник.
/bot set Sofya onboarding_2 \c14\b[{botname}]\o \c10/part\o — выйти из комнаты · \c10/help\o — список всех команд.
/bot set Sofya farewell none
/bot set Sofya mention_response \c13\b[Sofya]\o Наука без платной стены. \c06!istochniki\o покажет провод.
/bot addcmd Sofya istochniki \c13\b[Sofya]\o N+1, «Элементы» и Naked Science, опрос \c06каждый час\o.
/bot join Sofya #nauchpop
/bot rss add Sofya https://nplus1.ru/rss #nauchpop
/bot rss add Sofya https://elementy.ru/rss/news #nauchpop
/bot rss add Sofya https://naked-science.ru/feed #nauchpop

# ── Larisa — #ekonomika ──────────────────────────────────
/bot create Larisa Nablyudatelnitsa rynkov
/bot set Larisa language ru
/bot set Larisa prefix !
/bot set Larisa cooldown 1000
/bot set Larisa rss_interval 30
/bot set Larisa greeting \c07\b[Larisa]\o Здравствуй, {nickname}. \c02РБК и vc.ru\o на проводе — !istochniki список, !predosterezhenie до того, как поверишь.
/bot set Larisa greeting_delivery private_notice
/bot set Larisa greeter_repeat_window 43200
/bot set Larisa public_greeting \c07\b[Larisa]\o \b{nickname}\o выходит на рынок.
/bot set Larisa onboarding_1 \c14\b[{botname}]\o \c10/join #russkiy\o — войти в комнату · \c10/msg ник\o — личное сообщение · \c10/nick имя\o — сменить ник.
/bot set Larisa onboarding_2 \c14\b[{botname}]\o \c10/part\o — выйти из комнаты · \c10/help\o — список всех команд.
/bot set Larisa farewell none
/bot set Larisa mention_response \c07\b[Larisa]\o Две экономические ленты. \c02!istochniki\o скажет какие.
/bot addcmd Larisa istochniki \c07\b[Larisa]\o РБК и vc.ru, опрос \c02каждые полчаса\o.
/bot addcmd Larisa predosterezhenie \c07\b[Larisa]\o Заголовок — не рекомендация, {nickname}. \c02Я читаю ленты\o, а не хрустальный шар.
/bot join Larisa #ekonomika
/bot rss add Larisa https://rssexport.rbc.ru/rbcnews/news/30/full.rss #ekonomika
/bot rss add Larisa https://vc.ru/rss #ekonomika

# ── Valera — #futbol ─────────────────────────────────────
/bot create Valera Letopisets s tribuny
/bot set Valera language ru
/bot set Valera prefix !
/bot set Valera cooldown 1000
/bot set Valera rss_interval 20
/bot set Valera greeting \c09\b[Valera]\o Привет, {nickname}! \c03«Чемпионат»\o на проводе. !istochniki — список, !klub если настаиваешь.
/bot set Valera greeting_delivery private_notice
/bot set Valera greeter_repeat_window 43200
/bot set Valera public_greeting \c09\b[Valera]\o \b{nickname}\o выходит на поле.
/bot set Valera onboarding_1 \c14\b[{botname}]\o \c10/join #russkiy\o — войти в комнату · \c10/msg ник\o — личное сообщение · \c10/nick имя\o — сменить ник.
/bot set Valera onboarding_2 \c14\b[{botname}]\o \c10/part\o — выйти из комнаты · \c10/help\o — список всех команд.
/bot set Valera farewell none
/bot set Valera mention_response \c09\b[Valera]\o Мяч в игре. \c03!istochniki\o скажет, что я читаю.
/bot addcmd Valera istochniki \c09\b[Valera]\o «Чемпионат», опрос \c03каждые двадцать минут\o.
/bot addcmd Valera klub \c09\b[Valera]\o Свой не назову, {nickname}. \c03Бот с клубом\o теряет полканала на первом же дерби.
/bot join Valera #futbol
/bot rss add Valera https://www.championat.com/rss/news/ #futbol

# ══════════════════════════════════════════════════════════
#  5. Room pictures
# ══════════════════════════════════════════════════════════
# Each room's pictures, drawn by its greeter above the welcome, privately, for
# whoever arrives: a visitor every time, a member with the private welcome.
# One numbered line per command — 5 is line 5 of the first picture, 2.5 of the
# second; everything after the | is the line as drawn, its colours as escapes.
# Written by scripts/provisioning/room_art.py, where the drawings are kept as
# rows of letters: change a picture there and run it with --write, never here.

/bot art Alyona #russkiy 1 |\c01,01                                    \o
/bot art Alyona #russkiy 2 |\c01,01  \c00,00                      \c01,01            \o
/bot art Alyona #russkiy 3 |\c01,01  \c00,00                      \c01,01            \o
/bot art Alyona #russkiy 4 |\c01,01  \c00,00    \c01,01  \c00,00    \c01,01  \c00,00    \c01,01  \c00,00    \c01,01            \o
/bot art Alyona #russkiy 5 |\c01,01  \c00,00                      \c01,01            \o
/bot art Alyona #russkiy 6 |\c01,01      \c00,00    \c01,01      \c13,13                  \c01,01  \o
/bot art Alyona #russkiy 7 |\c01,01      \c00,00  \c01,01        \c13,13  \c01,01  \c13,13    \c01,01  \c13,13    \c01,01  \c13,13  \c01,01  \o
/bot art Alyona #russkiy 8 |\c01,01                \c13,13                  \c01,01  \o
/bot art Alyona #russkiy 9 |\c01,01                            \c13,13    \c01,01    \o
/bot art Alyona #russkiy 10 |\c01,01                              \c13,13  \c01,01    \o
/bot art Alyona #russkiy 11 |\c01,01                                    \o
/bot art Alyona #russkiy 12 |\c00,01              #russkiy              \o
/bot art Alyona #russkiy 13 |\c01,01                                    \o
/bot art Alyona #russkiy 2.1 |\c01,01                                    \o
/bot art Alyona #russkiy 2.2 |\c14,14                                    \o
/bot art Alyona #russkiy 2.3 |\c14,14  \c00,00                                \c14,14  \o
/bot art Alyona #russkiy 2.4 |\c14,14  \c00,00                                \c14,14  \o
/bot art Alyona #russkiy 2.5 |\c14,14  \c00,00                                \c14,14  \o
/bot art Alyona #russkiy 2.6 |\c14,14  \c12,12                                \c14,14  \o
/bot art Alyona #russkiy 2.7 |\c14,14  \c12,12                                \c14,14  \o
/bot art Alyona #russkiy 2.8 |\c14,14  \c12,12                                \c14,14  \o
/bot art Alyona #russkiy 2.9 |\c14,14  \c12,12                                \c14,14  \o
/bot art Alyona #russkiy 2.10 |\c14,14  \c04,04                                \c14,14  \o
/bot art Alyona #russkiy 2.11 |\c14,14  \c04,04                                \c14,14  \o
/bot art Alyona #russkiy 2.12 |\c14,14  \c04,04                                \c14,14  \o
/bot art Alyona #russkiy 2.13 |\c14,14                                    \o
/bot art Alyona #russkiy 2.14 |\c01,01                                    \o

/bot art Grisha #novosti 1 |\c01,01                                    \o
/bot art Grisha #novosti 2 |\c01,01    \c00,00                            \c01,01    \o
/bot art Grisha #novosti 3 |\c01,01    \c00,00  \c14,14                        \c00,00  \c01,01    \o
/bot art Grisha #novosti 4 |\c01,01    \c00,00                            \c01,01    \o
/bot art Grisha #novosti 5 |\c01,01    \c00,00  \c12,12          \c00,00  \c14,14            \c00,00  \c01,01    \o
/bot art Grisha #novosti 6 |\c01,01    \c00,00  \c12,12          \c00,00                \c01,01    \o
/bot art Grisha #novosti 7 |\c01,01    \c00,00  \c12,12          \c00,00  \c14,14            \c00,00  \c01,01    \o
/bot art Grisha #novosti 8 |\c01,01    \c00,00                            \c01,01    \o
/bot art Grisha #novosti 9 |\c01,01    \c00,00  \c14,14            \c00,00  \c14,14          \c00,00  \c01,01    \o
/bot art Grisha #novosti 10 |\c01,01    \c00,00                            \c01,01    \o
/bot art Grisha #novosti 11 |\c01,01                                    \o
/bot art Grisha #novosti 12 |\c00,01              #novosti              \o
/bot art Grisha #novosti 13 |\c01,01                                    \o
/bot art Grisha #novosti 2.1 |\c01,01                                    \o
/bot art Grisha #novosti 2.2 |\c14,14                                    \o
/bot art Grisha #novosti 2.3 |\c14,14  \c00,00                                \c14,14  \o
/bot art Grisha #novosti 2.4 |\c14,14  \c00,00                                \c14,14  \o
/bot art Grisha #novosti 2.5 |\c14,14  \c00,00                                \c14,14  \o
/bot art Grisha #novosti 2.6 |\c14,14  \c12,12                                \c14,14  \o
/bot art Grisha #novosti 2.7 |\c14,14  \c12,12                                \c14,14  \o
/bot art Grisha #novosti 2.8 |\c14,14  \c12,12                                \c14,14  \o
/bot art Grisha #novosti 2.9 |\c14,14  \c12,12                                \c14,14  \o
/bot art Grisha #novosti 2.10 |\c14,14  \c04,04                                \c14,14  \o
/bot art Grisha #novosti 2.11 |\c14,14  \c04,04                                \c14,14  \o
/bot art Grisha #novosti 2.12 |\c14,14  \c04,04                                \c14,14  \o
/bot art Grisha #novosti 2.13 |\c14,14                                    \o
/bot art Grisha #novosti 2.14 |\c01,01                                    \o

/bot art Semyon #tehnologii 1 |\c01,01                                    \o
/bot art Semyon #tehnologii 2 |\c01,01        \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01          \o
/bot art Semyon #tehnologii 3 |\c01,01      \c14,14                      \c01,01        \o
/bot art Semyon #tehnologii 4 |\c01,01    \c15,15  \c14,14                      \c15,15  \c01,01      \o
/bot art Semyon #tehnologii 5 |\c01,01      \c14,14      \c11,11          \c14,14      \c01,01        \o
/bot art Semyon #tehnologii 6 |\c01,01    \c15,15  \c14,14      \c11,11          \c14,14      \c15,15  \c01,01      \o
/bot art Semyon #tehnologii 7 |\c01,01      \c14,14      \c11,11          \c14,14      \c01,01        \o
/bot art Semyon #tehnologii 8 |\c01,01    \c15,15  \c14,14                      \c15,15  \c01,01      \o
/bot art Semyon #tehnologii 9 |\c01,01      \c14,14                      \c01,01        \o
/bot art Semyon #tehnologii 10 |\c01,01        \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01          \o
/bot art Semyon #tehnologii 11 |\c01,01                                    \o
/bot art Semyon #tehnologii 12 |\c11,01            #tehnologii             \o
/bot art Semyon #tehnologii 13 |\c01,01                                    \o
/bot art Semyon #tehnologii 2.1 |\c01,01                                    \o
/bot art Semyon #tehnologii 2.2 |\c14,14                                    \o
/bot art Semyon #tehnologii 2.3 |\c14,14  \c00,00                                \c14,14  \o
/bot art Semyon #tehnologii 2.4 |\c14,14  \c00,00                                \c14,14  \o
/bot art Semyon #tehnologii 2.5 |\c14,14  \c00,00                                \c14,14  \o
/bot art Semyon #tehnologii 2.6 |\c14,14  \c12,12                                \c14,14  \o
/bot art Semyon #tehnologii 2.7 |\c14,14  \c12,12                                \c14,14  \o
/bot art Semyon #tehnologii 2.8 |\c14,14  \c12,12                                \c14,14  \o
/bot art Semyon #tehnologii 2.9 |\c14,14  \c12,12                                \c14,14  \o
/bot art Semyon #tehnologii 2.10 |\c14,14  \c04,04                                \c14,14  \o
/bot art Semyon #tehnologii 2.11 |\c14,14  \c04,04                                \c14,14  \o
/bot art Semyon #tehnologii 2.12 |\c14,14  \c04,04                                \c14,14  \o
/bot art Semyon #tehnologii 2.13 |\c14,14                                    \o
/bot art Semyon #tehnologii 2.14 |\c01,01                                    \o

/bot art Zhora #zhelezo 1 |\c01,01                                    \o
/bot art Zhora #zhelezo 2 |\c01,01        \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01          \o
/bot art Zhora #zhelezo 3 |\c01,01      \c14,14                      \c01,01        \o
/bot art Zhora #zhelezo 4 |\c01,01    \c15,15  \c14,14                      \c15,15  \c01,01      \o
/bot art Zhora #zhelezo 5 |\c01,01      \c14,14      \c11,11          \c14,14      \c01,01        \o
/bot art Zhora #zhelezo 6 |\c01,01    \c15,15  \c14,14      \c11,11          \c14,14      \c15,15  \c01,01      \o
/bot art Zhora #zhelezo 7 |\c01,01      \c14,14      \c11,11          \c14,14      \c01,01        \o
/bot art Zhora #zhelezo 8 |\c01,01    \c15,15  \c14,14                      \c15,15  \c01,01      \o
/bot art Zhora #zhelezo 9 |\c01,01      \c14,14                      \c01,01        \o
/bot art Zhora #zhelezo 10 |\c01,01        \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01  \c15,15  \c01,01          \o
/bot art Zhora #zhelezo 11 |\c01,01                                    \o
/bot art Zhora #zhelezo 12 |\c11,01              #zhelezo              \o
/bot art Zhora #zhelezo 13 |\c01,01                                    \o
/bot art Zhora #zhelezo 2.1 |\c01,01                                    \o
/bot art Zhora #zhelezo 2.2 |\c14,14                                    \o
/bot art Zhora #zhelezo 2.3 |\c14,14  \c00,00                                \c14,14  \o
/bot art Zhora #zhelezo 2.4 |\c14,14  \c00,00                                \c14,14  \o
/bot art Zhora #zhelezo 2.5 |\c14,14  \c00,00                                \c14,14  \o
/bot art Zhora #zhelezo 2.6 |\c14,14  \c12,12                                \c14,14  \o
/bot art Zhora #zhelezo 2.7 |\c14,14  \c12,12                                \c14,14  \o
/bot art Zhora #zhelezo 2.8 |\c14,14  \c12,12                                \c14,14  \o
/bot art Zhora #zhelezo 2.9 |\c14,14  \c12,12                                \c14,14  \o
/bot art Zhora #zhelezo 2.10 |\c14,14  \c04,04                                \c14,14  \o
/bot art Zhora #zhelezo 2.11 |\c14,14  \c04,04                                \c14,14  \o
/bot art Zhora #zhelezo 2.12 |\c14,14  \c04,04                                \c14,14  \o
/bot art Zhora #zhelezo 2.13 |\c14,14                                    \o
/bot art Zhora #zhelezo 2.14 |\c01,01                                    \o

/bot art Kolya #razrabotka 1 |\c01,01                                    \o
/bot art Kolya #razrabotka 2 |\c01,01  \c15,15                                \c01,01  \o
/bot art Kolya #razrabotka 3 |\c01,01  \c15,15  \c04,04  \c15,15  \c08,08  \c15,15  \c09,09  \c15,15                    \c01,01  \o
/bot art Kolya #razrabotka 4 |\c01,01  \c15,15  \c01,01                            \c15,15  \c01,01  \o
/bot art Kolya #razrabotka 5 |\c01,01  \c15,15  \c01,01  \c09,09  \c01,01                        \c15,15  \c01,01  \o
/bot art Kolya #razrabotka 6 |\c01,01  \c15,15  \c01,01    \c09,09  \c01,01                      \c15,15  \c01,01  \o
/bot art Kolya #razrabotka 7 |\c01,01  \c15,15  \c01,01  \c09,09  \c01,01    \c09,09        \c01,01            \c15,15  \c01,01  \o
/bot art Kolya #razrabotka 8 |\c01,01  \c15,15  \c01,01                            \c15,15  \c01,01  \o
/bot art Kolya #razrabotka 9 |\c01,01  \c15,15                                \c01,01  \o
/bot art Kolya #razrabotka 10 |\c01,01                                    \o
/bot art Kolya #razrabotka 11 |\c09,01            #razrabotka             \o
/bot art Kolya #razrabotka 12 |\c01,01                                    \o
/bot art Kolya #razrabotka 2.1 |\c01,01                                    \o
/bot art Kolya #razrabotka 2.2 |\c14,14                                    \o
/bot art Kolya #razrabotka 2.3 |\c14,14  \c00,00                                \c14,14  \o
/bot art Kolya #razrabotka 2.4 |\c14,14  \c00,00                                \c14,14  \o
/bot art Kolya #razrabotka 2.5 |\c14,14  \c00,00                                \c14,14  \o
/bot art Kolya #razrabotka 2.6 |\c14,14  \c12,12                                \c14,14  \o
/bot art Kolya #razrabotka 2.7 |\c14,14  \c12,12                                \c14,14  \o
/bot art Kolya #razrabotka 2.8 |\c14,14  \c12,12                                \c14,14  \o
/bot art Kolya #razrabotka 2.9 |\c14,14  \c12,12                                \c14,14  \o
/bot art Kolya #razrabotka 2.10 |\c14,14  \c04,04                                \c14,14  \o
/bot art Kolya #razrabotka 2.11 |\c14,14  \c04,04                                \c14,14  \o
/bot art Kolya #razrabotka 2.12 |\c14,14  \c04,04                                \c14,14  \o
/bot art Kolya #razrabotka 2.13 |\c14,14                                    \o
/bot art Kolya #razrabotka 2.14 |\c01,01                                    \o

/bot art Pingvin #opensource 1 |\c01,01                                    \o
/bot art Pingvin #opensource 2 |\c01,01  \c15,15                                \c01,01  \o
/bot art Pingvin #opensource 3 |\c01,01  \c15,15  \c04,04  \c15,15  \c08,08  \c15,15  \c09,09  \c15,15                    \c01,01  \o
/bot art Pingvin #opensource 4 |\c01,01  \c15,15  \c01,01                            \c15,15  \c01,01  \o
/bot art Pingvin #opensource 5 |\c01,01  \c15,15  \c01,01  \c09,09  \c01,01                        \c15,15  \c01,01  \o
/bot art Pingvin #opensource 6 |\c01,01  \c15,15  \c01,01    \c09,09  \c01,01                      \c15,15  \c01,01  \o
/bot art Pingvin #opensource 7 |\c01,01  \c15,15  \c01,01  \c09,09  \c01,01    \c09,09        \c01,01            \c15,15  \c01,01  \o
/bot art Pingvin #opensource 8 |\c01,01  \c15,15  \c01,01                            \c15,15  \c01,01  \o
/bot art Pingvin #opensource 9 |\c01,01  \c15,15                                \c01,01  \o
/bot art Pingvin #opensource 10 |\c01,01                                    \o
/bot art Pingvin #opensource 11 |\c09,01            #opensource             \o
/bot art Pingvin #opensource 12 |\c01,01                                    \o
/bot art Pingvin #opensource 2.1 |\c01,01                                    \o
/bot art Pingvin #opensource 2.2 |\c14,14                                    \o
/bot art Pingvin #opensource 2.3 |\c14,14  \c00,00                                \c14,14  \o
/bot art Pingvin #opensource 2.4 |\c14,14  \c00,00                                \c14,14  \o
/bot art Pingvin #opensource 2.5 |\c14,14  \c00,00                                \c14,14  \o
/bot art Pingvin #opensource 2.6 |\c14,14  \c12,12                                \c14,14  \o
/bot art Pingvin #opensource 2.7 |\c14,14  \c12,12                                \c14,14  \o
/bot art Pingvin #opensource 2.8 |\c14,14  \c12,12                                \c14,14  \o
/bot art Pingvin #opensource 2.9 |\c14,14  \c12,12                                \c14,14  \o
/bot art Pingvin #opensource 2.10 |\c14,14  \c04,04                                \c14,14  \o
/bot art Pingvin #opensource 2.11 |\c14,14  \c04,04                                \c14,14  \o
/bot art Pingvin #opensource 2.12 |\c14,14  \c04,04                                \c14,14  \o
/bot art Pingvin #opensource 2.13 |\c14,14                                    \o
/bot art Pingvin #opensource 2.14 |\c01,01                                    \o

/bot art Vitya #igry 1 |\c01,01                                    \o
/bot art Vitya #igry 2 |\c01,01    \c06,06        \c01,01            \c06,06        \c01,01    \o
/bot art Vitya #igry 3 |\c01,01  \c06,06                                \c01,01  \o
/bot art Vitya #igry 4 |\c01,01  \c06,06    \c00,00  \c06,06                  \c04,04  \c06,06      \c01,01  \o
/bot art Vitya #igry 5 |\c01,01  \c06,06  \c00,00      \c06,06              \c08,08  \c06,06  \c04,04  \c06,06    \c01,01  \o
/bot art Vitya #igry 6 |\c01,01  \c06,06    \c00,00  \c06,06                  \c08,08  \c06,06      \c01,01  \o
/bot art Vitya #igry 7 |\c01,01  \c06,06            \c01,01        \c06,06            \c01,01  \o
/bot art Vitya #igry 8 |\c01,01    \c06,06        \c01,01            \c06,06        \c01,01    \o
/bot art Vitya #igry 9 |\c01,01                                    \o
/bot art Vitya #igry 10 |\c13,01               #igry                \o
/bot art Vitya #igry 11 |\c01,01                                    \o
/bot art Vitya #igry 2.1 |\c01,01                                    \o
/bot art Vitya #igry 2.2 |\c14,14                                    \o
/bot art Vitya #igry 2.3 |\c14,14  \c00,00                                \c14,14  \o
/bot art Vitya #igry 2.4 |\c14,14  \c00,00                                \c14,14  \o
/bot art Vitya #igry 2.5 |\c14,14  \c00,00                                \c14,14  \o
/bot art Vitya #igry 2.6 |\c14,14  \c12,12                                \c14,14  \o
/bot art Vitya #igry 2.7 |\c14,14  \c12,12                                \c14,14  \o
/bot art Vitya #igry 2.8 |\c14,14  \c12,12                                \c14,14  \o
/bot art Vitya #igry 2.9 |\c14,14  \c12,12                                \c14,14  \o
/bot art Vitya #igry 2.10 |\c14,14  \c04,04                                \c14,14  \o
/bot art Vitya #igry 2.11 |\c14,14  \c04,04                                \c14,14  \o
/bot art Vitya #igry 2.12 |\c14,14  \c04,04                                \c14,14  \o
/bot art Vitya #igry 2.13 |\c14,14                                    \o
/bot art Vitya #igry 2.14 |\c01,01                                    \o

/bot art Sofya #nauchpop 1 |\c01,01                                    \o
/bot art Sofya #nauchpop 2 |\c01,01    \c00,00  \c01,01                      \c00,00  \c01,01      \o
/bot art Sofya #nauchpop 3 |\c01,01              \c07,07        \c01,01              \o
/bot art Sofya #nauchpop 4 |\c01,01          \c07,07                \c01,01          \o
/bot art Sofya #nauchpop 5 |\c01,01    \c15,15    \c01,01  \c07,07                \c01,01  \c15,15    \c01,01    \o
/bot art Sofya #nauchpop 6 |\c01,01        \c15,15                    \c01,01        \o
/bot art Sofya #nauchpop 7 |\c01,01          \c07,07                \c01,01          \o
/bot art Sofya #nauchpop 8 |\c01,01              \c07,07        \c01,01              \o
/bot art Sofya #nauchpop 9 |\c00,00  \c01,01                            \c00,00  \c01,01    \o
/bot art Sofya #nauchpop 10 |\c01,01                                    \o
/bot art Sofya #nauchpop 11 |\c07,01             #nauchpop              \o
/bot art Sofya #nauchpop 12 |\c01,01                                    \o
/bot art Sofya #nauchpop 2.1 |\c01,01                                    \o
/bot art Sofya #nauchpop 2.2 |\c14,14                                    \o
/bot art Sofya #nauchpop 2.3 |\c14,14  \c00,00                                \c14,14  \o
/bot art Sofya #nauchpop 2.4 |\c14,14  \c00,00                                \c14,14  \o
/bot art Sofya #nauchpop 2.5 |\c14,14  \c00,00                                \c14,14  \o
/bot art Sofya #nauchpop 2.6 |\c14,14  \c12,12                                \c14,14  \o
/bot art Sofya #nauchpop 2.7 |\c14,14  \c12,12                                \c14,14  \o
/bot art Sofya #nauchpop 2.8 |\c14,14  \c12,12                                \c14,14  \o
/bot art Sofya #nauchpop 2.9 |\c14,14  \c12,12                                \c14,14  \o
/bot art Sofya #nauchpop 2.10 |\c14,14  \c04,04                                \c14,14  \o
/bot art Sofya #nauchpop 2.11 |\c14,14  \c04,04                                \c14,14  \o
/bot art Sofya #nauchpop 2.12 |\c14,14  \c04,04                                \c14,14  \o
/bot art Sofya #nauchpop 2.13 |\c14,14                                    \o
/bot art Sofya #nauchpop 2.14 |\c01,01                                    \o

/bot art Larisa #ekonomika 1 |\c01,01                                    \o
/bot art Larisa #ekonomika 2 |\c01,01    \c08,08        \c01,01                \c09,09    \c01,01    \o
/bot art Larisa #ekonomika 3 |\c01,01  \c08,08    \c07,07    \c08,08    \c01,01              \c09,09    \c01,01    \o
/bot art Larisa #ekonomika 4 |\c01,01    \c08,08        \c01,01        \c09,09    \c01,01    \c09,09    \c01,01    \o
/bot art Larisa #ekonomika 5 |\c01,01                    \c09,09    \c01,01    \c09,09    \c01,01    \o
/bot art Larisa #ekonomika 6 |\c01,01            \c09,09    \c01,01    \c09,09    \c01,01    \c09,09    \c01,01    \o
/bot art Larisa #ekonomika 7 |\c01,01    \c09,09    \c01,01    \c09,09    \c01,01    \c09,09    \c01,01    \c09,09    \c01,01    \o
/bot art Larisa #ekonomika 8 |\c14,14                                    \o
/bot art Larisa #ekonomika 9 |\c01,01                                    \o
/bot art Larisa #ekonomika 10 |\c08,01             #ekonomika             \o
/bot art Larisa #ekonomika 11 |\c01,01                                    \o
/bot art Larisa #ekonomika 2.1 |\c01,01                                    \o
/bot art Larisa #ekonomika 2.2 |\c14,14                                    \o
/bot art Larisa #ekonomika 2.3 |\c14,14  \c00,00                                \c14,14  \o
/bot art Larisa #ekonomika 2.4 |\c14,14  \c00,00                                \c14,14  \o
/bot art Larisa #ekonomika 2.5 |\c14,14  \c00,00                                \c14,14  \o
/bot art Larisa #ekonomika 2.6 |\c14,14  \c12,12                                \c14,14  \o
/bot art Larisa #ekonomika 2.7 |\c14,14  \c12,12                                \c14,14  \o
/bot art Larisa #ekonomika 2.8 |\c14,14  \c12,12                                \c14,14  \o
/bot art Larisa #ekonomika 2.9 |\c14,14  \c12,12                                \c14,14  \o
/bot art Larisa #ekonomika 2.10 |\c14,14  \c04,04                                \c14,14  \o
/bot art Larisa #ekonomika 2.11 |\c14,14  \c04,04                                \c14,14  \o
/bot art Larisa #ekonomika 2.12 |\c14,14  \c04,04                                \c14,14  \o
/bot art Larisa #ekonomika 2.13 |\c14,14                                    \o
/bot art Larisa #ekonomika 2.14 |\c01,01                                    \o

/bot art Valera #futbol 1 |\c01,01                                    \o
/bot art Valera #futbol 2 |\c01,01            \c00,00            \c01,01            \o
/bot art Valera #futbol 3 |\c01,01        \c00,00        \c14,14    \c00,00        \c01,01        \o
/bot art Valera #futbol 4 |\c01,01      \c00,00        \c14,14        \c00,00        \c01,01      \o
/bot art Valera #futbol 5 |\c01,01    \c00,00  \c14,14    \c00,00      \c14,14    \c00,00      \c14,14    \c00,00  \c01,01    \o
/bot art Valera #futbol 6 |\c01,01    \c00,00  \c14,14  \c00,00                    \c14,14  \c00,00  \c01,01    \o
/bot art Valera #futbol 7 |\c01,01    \c00,00        \c14,14  \c00,00        \c14,14  \c00,00        \c01,01    \o
/bot art Valera #futbol 8 |\c01,01      \c00,00    \c14,14      \c00,00    \c14,14      \c00,00    \c01,01      \o
/bot art Valera #futbol 9 |\c01,01        \c00,00                    \c01,01        \o
/bot art Valera #futbol 10 |\c01,01            \c00,00            \c01,01            \o
/bot art Valera #futbol 11 |\c01,01                                    \o
/bot art Valera #futbol 12 |\c00,01              #futbol               \o
/bot art Valera #futbol 13 |\c01,01                                    \o
/bot art Valera #futbol 2.1 |\c01,01                                    \o
/bot art Valera #futbol 2.2 |\c14,14                                    \o
/bot art Valera #futbol 2.3 |\c14,14  \c00,00                                \c14,14  \o
/bot art Valera #futbol 2.4 |\c14,14  \c00,00                                \c14,14  \o
/bot art Valera #futbol 2.5 |\c14,14  \c00,00                                \c14,14  \o
/bot art Valera #futbol 2.6 |\c14,14  \c12,12                                \c14,14  \o
/bot art Valera #futbol 2.7 |\c14,14  \c12,12                                \c14,14  \o
/bot art Valera #futbol 2.8 |\c14,14  \c12,12                                \c14,14  \o
/bot art Valera #futbol 2.9 |\c14,14  \c12,12                                \c14,14  \o
/bot art Valera #futbol 2.10 |\c14,14  \c04,04                                \c14,14  \o
/bot art Valera #futbol 2.11 |\c14,14  \c04,04                                \c14,14  \o
/bot art Valera #futbol 2.12 |\c14,14  \c04,04                                \c14,14  \o
/bot art Valera #futbol 2.13 |\c14,14                                    \o
/bot art Valera #futbol 2.14 |\c01,01                                    \o
# ── end of the room pictures ──
```

---

## Verification

```
/bot list
/bot info Storozh
/admin channel list
```

`!Fedya rss list` in `#russkiy` shows what a bot actually stored — the check that
matters after a paste.

## Channel reference

| channel | category | host / wire bot | feeds |
|---|---|---|---|
| `#russkiy` | `social` | **Alyona**, Fedya | Лента.ру, РИА Новости |
| `#novosti` | `news` | **Grisha** | ТАСС, Интерфакс, Коммерсантъ, Медуза |
| `#tehnologii` | `tech` | **Semyon** | 3DNews, CNews |
| `#zhelezo` | `tech` | **Zhora** | iXBT, Overclockers |
| `#razrabotka` | `dev` | **Kolya** | Хабр, Код |
| `#opensource` | `dev` | **Pingvin** | OpenNET |
| `#igry` | `games` | **Vitya** | DTF, StopGame |
| `#nauchpop` | `science` | **Sofya** | N+1, Элементы, Naked Science |
| `#ekonomika` | `money` | **Larisa** | РБК, vc.ru |
| `#futbol` | `sports` | **Valera** | Чемпионат |

**Storozh** stands in all ten and greets in none of them. All channels are `+tn` and are marked Russian (`/cs language ru`).
Every bot is marked Russian too: `/bot set <Bot> language ru` follows its
`/bot create` and draws the same flag beside its nickname.
Every room also says what it is about: the `category` column is the
`/cs category` that follows its `/cs language`, and draws a subject plaque beside
the flag.

Bot nicknames are Latin because the schema requires it — `[a-zA-Z][a-zA-Z0-9_-]*`
— but every line they speak is Cyrillic.
