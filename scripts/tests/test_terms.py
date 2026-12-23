"""The chat's vocabulary, held to the same word in every translation."""

from __future__ import annotations

import unittest

from i18n.terms import brazilian_forms, foreign_forms, italian_accents, missing_terms

MODES = "+m lets only voiced users speak, +i lets in only who is invited."


class MissingTermsTest(unittest.TestCase):
    def test_a_character_of_text_art_is_a_letter_not_a_figure(self):
        drawn = "The drawing open in Hex Paint, two pixels to a character; a larger one is shrunk to fit one message."
        self.assertEqual(
            missing_terms(drawn, "El dibujo abierto en Hex Paint, dos píxeles por carácter; uno más grande se reduce.", "es"),
            [],
        )
        posted = "A picture you turn into art stays on your computer: only the characters are posted."
        self.assertEqual(
            missing_terms(posted, "Uma imagem fica no seu computador: só os caracteres são publicados.", "pt_BR"),
            [],
        )
        # A Space character is still a figure.
        self.assertTrue(missing_terms("Change your character.", "Mude o seu caractere.", "pt_BR"))

    def test_room_as_space_is_not_a_room_of_the_chat(self):
        source = "The counter tells you how much room is left before you write a long message."
        self.assertEqual(
            missing_terms(source, "Der Zähler zeigt, wie viel Platz noch bleibt, bevor du eine lange Nachricht schreibst.", "de"),
            [],
        )
        # A room of the chat still needs the chat's word.
        self.assertTrue(missing_terms("Join the room.", "Tritt dem Zimmer bei.", "de"))

    def test_channel_central_is_a_window_not_a_channel(self):
        source = "Channel Central and the slow command always allow 5 joins."
        self.assertEqual(
            missing_terms(source, "Die Kanalzentrale und der Befehl slow erlauben immer 5 Beitritte.", "de"),
            [],
        )
        self.assertEqual(
            missing_terms(source, "Channel Central y el comando slow siempre permiten 5 entradas.", "es"),
            [],
        )
        # A channel of its own in the same sentence still needs the word.
        self.assertTrue(
            missing_terms("Open Channel Central for the channel.", "Öffne die Zentrale für den Raum.", "de")
        )

    def test_a_radio_station_is_not_a_train_station(self):
        source = "No favorites yet. Press the star beside a station to keep it here."
        self.assertTrue(missing_terms(source, "駅の横にある星を押下して、ここを保ちましょう。", "ja"))
        self.assertEqual(missing_terms(source, "局の横にある星を押して、ここに残しましょう。", "ja"), [])

    def test_a_radio_player_is_not_a_game_player(self):
        source = "Listen to internet radio for free in a retro player: thousands of stations."
        self.assertEqual(
            missing_terms(source, "Ouça rádio online grátis num tocador retrô: milhares de estações.", "pt_BR"),
            [],
        )

    def test_a_midi_player_plays_music_and_a_game_for_one_player_is_a_solo_game(self):
        self.assertEqual(
            missing_terms("A MIDI player in the style of WinAmp", "Un reproductor MIDI al estilo de WinAmp", "es"),
            [],
        )
        self.assertEqual(
            missing_terms(
                "Hex Jungle is a game for one player.", "ヘックスジャングルは1人用のゲームです。", "ja"
            ),
            [],
        )
        # A player of a game is still held to the word.
        self.assertNotEqual(
            missing_terms("Right-click a player to see their games.", "Faites un clic droit sur un lecteur.", "fr"),
            [],
        )

    def test_a_character_under_the_cursor_is_a_letter(self):
        self.assertEqual(
            missing_terms("Delete the character under the cursor", "Lösche das Zeichen unter dem Cursor", "de"),
            [],
        )
        self.assertEqual(
            missing_terms(
                "As you type, the characters go straight into the text.",
                "Terwijl je typt, komen de tekens direct in de tekst terecht.",
                "nl",
            ),
            [],
        )
        self.assertEqual(
            missing_terms(
                "Adventures made of the text characters of the screen",
                "Aventuras feitas com os caracteres de texto da tela",
                "pt_BR",
            ),
            [],
        )
        # A figure in a space is still held to the word, typing or not.
        self.assertNotEqual(
            missing_terms(
                "What you type shows up above your character and in the chat.",
                "O que você digita aparece acima do seu caractere e no chat.",
                "pt_BR",
            ),
            [],
        )

    def test_words_in_their_other_everyday_sense_are_not_the_chats_terms(self):
        cases = [
            ("ru", "A colour escape with a background, such as \\c04,04, paints the spaces after it.",
             "Цветовой код с фоном, например \\c04,04, закрашивает пробелы после него."),
            ("ru", "Everything after the | is drawn as written, spaces included.",
             "Всё после | рисуется как написано, включая пробелы."),
            ("de", "Rules: 1-16 characters, no spaces.", "Regeln: 1–16 Zeichen, keine Leerzeichen."),
            ("es", "You stand on the deck of the Titanic on her first voyage.",
             "Estás en la cubierta del Titanic en su primer viaje."),
            ("zh_hans", "Teach the turtle to draw: the language of school computer rooms",
             "教小海龟画画：学校机房里的那门语言"),
            ("es", "Failed to decode CHANNEL-NUMBER", "No se pudo decodificar CHANNEL-NUMBER"),
            ("pt_PT", "Compile, link and run the program", "Compilar, ligar e executar o programa"),
            ("pt_PT", "Find the next match", "Localizar a próxima correspondência"),
            ("ja", "Complete a nickname. Press it again to cycle through the matches.",
             "ニックネームを補完します。もう一度押すと、一致する候補が順に切り替わります。"),
            ("zh_hans", "Two-player Pong on one keyboard", "单键盘双人 Pong"),
            ("zh_hans", "The music played from the game's CD, which the shareware files do not include.",
             "游戏音乐是从游戏光盘上播放的，而共享版文件里并不包含光盘。"),
            ("de", "A remembered terminal signs you in with a single click.",
             "Ein gemerktes Terminal meldet dich mit einem Klick an."),
            ("pl", "The children's card game", "Dziecięca gra karciana"),
            ("de", "Build the piles up from the ace, one suit symbol each.",
             "Baue die Stapel vom Ass aus auf, jeweils ein Farbsymbol."),
        ]
        for locale, source, translated in cases:
            self.assertEqual(missing_terms(source, translated, locale), [], source)

        # The chat's own senses are still held to.
        self.assertNotEqual(missing_terms("Open the space of the channel.", "Abra o espaço em branco.", "pt_BR"), [])
        self.assertNotEqual(missing_terms("Watch a live match.", "Assista a uma correspondência ao vivo.", "pt_BR"), [])

    def test_a_symbol_is_not_a_sign_of_the_construct(self):
        self.assertEqual(
            missing_terms("You are the @ sign.", "Tú eres el signo @.", "es"),
            [],
        )
        self.assertEqual(
            missing_terms("The \\ key changes the sign of the number.", "La tecla \\ cambia el signo del número.", "es"),
            [],
        )
        self.assertNotEqual(
            missing_terms("That line does not fit on a sign.", "Essa linha não cabe num sinal.", "pt_BR"),
            [],
        )
        # banner(6) builds its letters from hash signs: a symbol, never a
        # Construct sign ("sinais de jogo da velha", "dièses").
        self.assertEqual(
            missing_terms(
                "Prints a word in huge letters built from hash signs.",
                "Imprime uma palavra em letras enormes feitas de sinais de jogo da velha (#).",
                "pt_BR",
            ),
            [],
        )

    def test_a_programs_sheet_is_its_card_in_portuguese(self):
        # A PC's window gives every program a sheet, "ficha" in pt; the PDP-11's
        # and the DOS Prompt's came back as "folha", a sheet of paper.
        self.assertNotEqual(
            missing_terms("Every sheet gives its program's own way out.",
                          "Cada folha mostra a forma própria de sair do programa.", "pt_BR"),
            [],
        )
        self.assertEqual(
            missing_terms("Every sheet gives its program's own way out.",
                          "Cada ficha mostra a forma própria de sair do programa.", "pt_BR"),
            [],
        )
        # The design system's bottom sheet, and a cheat sheet, are not cards.
        self.assertEqual(
            missing_terms("This sheet slides in from the bottom.", "Esta folha desliza do fundo.", "pt_BR"),
            [],
        )
        self.assertEqual(missing_terms("A cheat sheet.", "Um guia rápido.", "pt_BR"), [])

    def test_a_role_playing_game_is_a_genre_not_playing_back(self):
        self.assertEqual(
            missing_terms(
                "Text adventures, role-playing games and dungeons: explore, read and decide.",
                "文字冒险、角色扮演游戏和地下城：探索、阅读、做出抉择。",
                "zh_hans",
            ),
            [],
        )
        self.assertNotEqual(missing_terms("Play games with friends.", "和朋友一起再生游戏。", "zh_hans"), [])

    def test_a_control_on_screen_is_on_the_devices_screen(self):
        source = "%{action}: its button on screen"
        self.assertTrue(missing_terms(source, "%{action}: o botão dele no telão", "pt_BR"))
        self.assertEqual(missing_terms(source, "%{action}: o botão dele na tela", "pt_BR"), [])
        self.assertEqual(missing_terms(source, "%{action}: o respetivo botão no ecrã", "pt_PT"), [])

    def test_a_narrow_screen_is_the_readers_screen(self):
        source = "on a narrow screen the block is cut at the screen's edge."
        self.assertTrue(missing_terms(source, "em um telão estreito, o bloco é cortado", "pt_BR"))
        self.assertEqual(missing_terms(source, "em uma tela estreita, o bloco é cortado", "pt_BR"), [])
        self.assertEqual(missing_terms(source, "num ecrã estreito, o bloco é cortado", "pt_PT"), [])

    def test_a_fuel_station_is_the_games(self):
        source = "An empty tank slows you to a crawl until you reach a fuel station"
        self.assertEqual(missing_terms(source, "燃料スタンドに着くまで遅くなる", "ja"), [])

    def test_a_voice_message_may_be_vocal(self):
        # The Claude engine's French and Italian for the privacy policy: a voice
        # message is "message vocal" / "messaggio vocale", not "message de voix".
        source = "Files, pictures and voice messages you send are stored with no time limit."
        fr = "Les fichiers, images et messages vocaux que vous envoyez sont conservés sans limite de durée."
        it = "I file, le immagini e i messaggi vocali che invii sono conservati senza limiti di tempo."
        self.assertEqual(missing_terms(source, fr, "fr"), [])
        self.assertEqual(missing_terms(source, it, "it"), [])
        # A voiced user is still a voice, not a vocal one.
        self.assertTrue(missing_terms(MODES, "+m ne laisse parler que les utilisateurs vocaux.", "fr"))

    def test_signed_in_passes_as_a_participle(self):
        # "keeps you signed in": German and Dutch put the participle there.
        source = "keeps you signed in and remembers your language."
        self.assertEqual(missing_terms(source, "hält dich angemeldet und merkt sich deine Sprache.", "de"), [])
        self.assertEqual(missing_terms(source, "houdt je ingelogd en onthoudt je taal.", "nl"), [])

    def test_a_sung_user_is_not_a_voiced_one(self):
        # What the German model shipped for the guide's channel modes.
        translated = "+m lässt nur gesungene Benutzer sprechen, +i lässt nur Eingeladene herein."

        self.assertTrue(missing_terms(MODES, translated, "de"))

    def test_the_voice_term_passes_in_any_accepted_form(self):
        translated = "+m lässt nur Benutzer mit Voice sprechen, +i lässt nur Eingeladene herein."

        self.assertEqual(missing_terms(MODES, translated, "de"), [])

    def test_the_screen_somebody_clicks_is_the_device_s(self):
        source = "Click the screen before you play: the mouse then moves inside it."
        self.assertTrue(missing_terms(source, "Clique no telão antes de jogar.", "pt_BR"))
        self.assertEqual(missing_terms(source, "Clique na tela antes de jogar.", "pt_BR"), [])

    def test_a_card_of_a_card_game_is_a_playing_card(self):
        # What the Spanish model shipped for Hex Solitaire's help.
        source = "A face-down card turns over by itself once nothing lies on it."
        self.assertTrue(
            missing_terms(source, "Una tarjeta boca abajo se vuelve por sí sola.", "es")
        )
        self.assertEqual(
            missing_terms(source, "Una carta boca abajo se da la vuelta sola.", "es"), []
        )
        # The interface's cards stay the interface's.
        for source in (
            "Open it from the card below",
            "Its card is the line below",
            "a card with one open seat",
            "The card shows the start in your own time zone",
        ):
            self.assertEqual(missing_terms(source, "Una tarjeta.", "es"), [], source)

    def test_a_free_cell_holds_a_card_it_is_not_a_prison(self):
        source = "A free cell holds one card."
        self.assertTrue(missing_terms(source, "Uma cela livre guarda uma carta.", "pt_BR"))
        self.assertTrue(missing_terms(source, "Uma célula livre, não uma cela, guarda uma carta.", "pt_BR"))
        self.assertEqual(missing_terms(source, "Uma célula livre guarda uma carta.", "pt_BR"), [])
        self.assertTrue(missing_terms(source, "Una célula libre contiene una carta.", "es"))
        self.assertEqual(missing_terms(source, "Una celda libre contiene una carta.", "es"), [])

    def test_face_up_is_seen_and_the_ace_is_a_card(self):
        source = "FreeCell: all the cards are face up from the start, from the ace to the king."
        self.assertTrue(missing_terms(source, "FreeCell: Jede Karte wird verdeckt, von der Spitze zum König.", "de"))
        self.assertTrue(missing_terms(source, "FreeCell: alle Karten sind offen und verdeckt, vom Ass zum König.", "de"))
        self.assertEqual(missing_terms(source, "FreeCell: alle Karten liegen offen, vom Ass bis zum König.", "de"), [])
        self.assertTrue(missing_terms("A card that no other card still needs goes up.", "Um cartão que nenhum outro cartão precisa sobe.", "pt_BR"))

    def test_a_suit_is_of_cards_and_a_deal_is_of_cards(self):
        source = "Cards move together only when they follow each other in the same suit."
        self.assertTrue(missing_terms(source, "As cartas só se movem juntas quando se seguem no mesmo fato.", "pt_BR"))
        self.assertEqual(missing_terms(source, "As cartas só se movem juntas quando seguem no mesmo naipe.", "pt_BR"), [])
        self.assertTrue(missing_terms("Eight suits", "Ocho trajes y palos", "es"))
        deal = "The deck deals only when no column is empty."
        self.assertTrue(missing_terms(deal, "O baralho só negocia quando nenhuma coluna está vazia.", "pt_BR"))
        self.assertEqual(missing_terms(deal, "O baralho só distribui quando nenhuma coluna está vazia.", "pt_BR"), [])
        self.assertTrue(missing_terms("with two decks", "con dos cubiertas", "es"))
        self.assertEqual(missing_terms("with two decks", "con dos mazos", "es"), [])
        from i18n import names

        self.assertEqual(names.localize("spades and hearts", "pt_BR"), "espadas e copas")
        self.assertTrue(missing_terms("Mixes spades and hearts", "Mischt Spaten und Herzen", "de"))
        self.assertEqual(missing_terms("Mixes spades and hearts", "Mischt Pik und Herz", "de"), [])

    def test_a_mine_is_under_a_square_and_a_flag_is_planted(self):
        source = "Opening a square with a mine ends the game. A flag keeps a square from opening by mistake."
        self.assertTrue(missing_terms(source, "Abrir uma casa com minha mina termina o jogo. Uma bandeira impede.", "pt_BR"))
        self.assertTrue(missing_terms(source, "Abrir uma casa com mina termina o jogo. Um sinalizador impede.", "pt_BR"))
        self.assertEqual(
            missing_terms(source, "Abrir uma casa com mina termina o jogo. Uma bandeira impede.", "pt_BR"), []
        )

    def test_a_long_press_is_held_and_a_square_is_on_the_field(self):
        self.assertTrue(missing_terms("Right click or long press", "Clique direito ou imprensa longa", "pt_BR"))
        self.assertEqual(missing_terms("Right click or long press", "Clique direito ou toque longo", "pt_BR"), [])
        self.assertTrue(missing_terms("A square with no mine around it opens", "Un cuadrado sin mi alrededor abre", "es"))
        self.assertTrue(missing_terms("The first square you open", "La primera plaza que abres", "es"))
        self.assertEqual(missing_terms("The first square you open", "La primera casilla que abres", "es"), [])

    def test_the_mine_term_asks_nothing_of_a_sentence_without_mines(self):
        for source in (
            "Watching Without an Account",
            "Without a subcommand, you see the usage line",
            "Without arguments, opens the Bot Management dialog",
            "destroy enemies for points, steal fuel, and drop mines on your rival.",
        ):
            self.assertEqual(missing_terms(source, "Assistir sem conta", "pt_BR"), [], source)

    def test_a_sudoku_digit_is_a_figure_and_its_hint_a_help(self):
        source = "A wrong digit turns red at once and adds 30 seconds to your clock. A hint adds a minute."
        self.assertTrue(missing_terms(source, "Um dedo errado fica vermelho. Uma dica soma um minuto.", "pt_BR"))
        self.assertTrue(missing_terms(source, "Um dígito errado fica vermelho. Uma insinuação soma um minuto.", "pt_BR"))
        self.assertEqual(
            missing_terms(source, "Um dígito errado fica vermelho na hora. Uma dica soma um minuto.", "pt_BR"), []
        )
        self.assertTrue(missing_terms("Put a digit", "Mettre un doigt", "fr"))
        self.assertTrue(missing_terms("the pencil writes notes", "der Bleistift schreibt Noten", "de"))
        self.assertTrue(missing_terms("every grid needs an X-Wing", "每个电网都需要", "zh_hans"))
        self.assertTrue(missing_terms("Write that digit in the square you chose", "在你选择的广场上写那个数字", "zh_hans"))
        self.assertEqual(missing_terms("the pencil writes notes", "der Bleistift schreibt Notizen", "de"), [])
        self.assertTrue(missing_terms("Tap a key of the keypad", "Toque numa chave do teclado", "pt_BR"))
        self.assertEqual(missing_terms("Tap a key of the keypad", "Toque numa tecla do teclado", "pt_BR"), [])

    def test_hex_blocks_fall_into_a_well_and_never_in_autumn(self):
        self.assertTrue(missing_terms("Falling blocks in a honeycomb", "Blocos de outono num favo", "pt_BR"))
        self.assertTrue(missing_terms("Hexagon pieces fall into the well", "Sechskant-Teile fallen in den Brunnen", "de"))
        self.assertTrue(missing_terms("Hexagon pieces fall into the well", "Sechseckige Teile fallen in den Brunnen", "de"))
        self.assertEqual(missing_terms("Hexagon pieces fall into the well", "Sechseckige Teile fallen in den Schacht", "de"), [])
        self.assertTrue(missing_terms("the space bar drops it", "die Raumleiste lässt es fallen", "de"))
        self.assertTrue(missing_terms("the level goes up", "die Ebene steigt", "de"))
        self.assertTrue(missing_terms("the Sprint of 40 rows", "el Sprint de 40 hectáreas", "es"))
        self.assertTrue(missing_terms("fill a row to clear it", "preencha uma linha para clareá-la", "pt_BR"))
        self.assertEqual(missing_terms("fill a row to clear it", "preencha uma linha para limpá-la", "pt_BR"), [])
        self.assertTrue(missing_terms("Hold the key to keep moving", "Halten Sie den Schlüssel", "de"))
        self.assertTrue(missing_terms("Keep the piece for later", "Guarde o pedaço para mais tarde", "pt_BR"))
        self.assertTrue(missing_terms("Every game has on-screen buttons", "Setiap permainan memiliki tombol layar on", "id"))
        self.assertTrue(missing_terms("Every game played with the keyboard", "每一次用键盘玩的游戏", "zh_hans"))
        self.assertTrue(missing_terms("Pieces fall into a well", "六角形の部分がよく落ちます", "ja"))
        self.assertTrue(missing_terms("Pieces fall into a well", "piezas caen en un bien formado", "es"))
        self.assertTrue(missing_terms("Pieces made of hexagons fall", "用六边形制成的碎片掉入井中", "zh_hans"))
        self.assertTrue(missing_terms("The space bar", "Космический бар", "ru"))
        self.assertTrue(missing_terms("The space bar drops it", "A barra espacial deixa cair", "pt_BR"))
        self.assertTrue(missing_terms("The space bar", "空间栏", "zh_hans"))
        self.assertEqual(missing_terms("The space bar", "空格键", "zh_hans"), [])
        self.assertTrue(missing_terms("fall into a well shaped like", "fallen in eine gut geformte", "de"))

    def test_sudoku_is_written_as_each_language_writes_it(self):
        from i18n import names

        self.assertEqual(names.localize("Play Sudoku", "ja"), "Play 数独")
        self.assertEqual(names.localize("Hex Sudoku: Hard", "ja"), "ヘックス数独：上級")
        self.assertEqual(names.localize("Hex Sudoku: Hard", "pt_BR"), "Hex Sudoku: Hard")

    def test_minesweeper_is_called_as_each_language_calls_it(self):
        from i18n import names

        self.assertEqual(names.localize("Play Minesweeper", "pt_BR"), "Play Campo Minado")
        self.assertEqual(names.localize("Hex Mines: Expert", "zh_hans"), "Hex Mines: Expert")

    def test_a_tap_is_a_finger_on_the_screen_not_a_kick(self):
        source = "Tap to play, or drag with the mouse or a finger"
        self.assertTrue(missing_terms(source, "踢打游戏,或用鼠标或手指拖动", "zh_hans"))
        self.assertEqual(missing_terms(source, "轻点即可出牌，或用鼠标或手指拖动", "zh_hans"), [])

    def test_a_tap_in_french_may_be_the_noun_appui(self):
        source = "On a phone, a tap on the picture is a click."
        self.assertEqual(
            missing_terms(source, "Sur un téléphone, un appui sur l'image équivaut à un clic.", "fr"),
            [],
        )
        self.assertTrue(missing_terms(source, "Sur un téléphone, un coup sur l'image est un clic.", "fr"))

    def test_drawing_a_card_is_not_drawing_a_picture(self):
        source = "— Draw its next card, or start the deck again when it is empty"
        self.assertTrue(missing_terms(source, "— Desenhar a sua próxima carta", "pt_BR"))
        self.assertEqual(missing_terms(source, "— Comprar a próxima carta do baralho", "pt_BR"), [])

    def test_the_back_of_the_cards_is_their_back(self):
        source = "— Choose another back for the cards"
        self.assertTrue(missing_terms(source, "— Escolha outra parte para as cartas", "pt_BR"))
        self.assertEqual(missing_terms(source, "— Escolha outro verso para as cartas", "pt_BR"), [])

    def test_a_bank_card_beside_a_playing_card_is_still_rejected(self):
        source = "— Move a card, or the cards on top of it, onto another pile"
        self.assertTrue(
            missing_terms(source, "— Mover una tarjeta, o las cartas encima de ella, a otra pila", "es")
        )
        self.assertEqual(
            missing_terms(source, "— Mover una carta, o las cartas encima de ella, a otro montón", "es"), []
        )

    def test_a_pile_of_cards_is_not_a_post(self):
        source = "Klondike solitaire for one player. Put every card on its pile, from the ace to the king."
        self.assertTrue(missing_terms(source, "Solitär für einen Spieler. Legen Sie jede Karte auf ihren Pfahl.", "de"))
        self.assertEqual(missing_terms(source, "Solitär für einen Spieler. Legen Sie jede Karte auf ihren Stapel, vom Ass bis zum König.", "de"), [])

    def test_the_deck_is_the_cards_pile_not_a_ships(self):
        source = "Hex Solitaire draws one card at a time from the deck."
        self.assertTrue(
            missing_terms(source, "Hex Solitaire dibuja una carta a la vez desde la cubierta.", "es")
        )
        self.assertEqual(
            missing_terms(source, "Hex Solitaire roba una carta cada vez del mazo.", "es"), []
        )

    def test_a_rooms_host_is_a_person_not_a_machine(self):
        # What the engine shipped for the match room's help.
        source = "The connection only begins when the host presses Start."
        self.assertTrue(
            missing_terms(source, "A conexão só começa quando a máquina pressiona Iniciar.", "pt_BR")
        )
        self.assertEqual(
            missing_terms(source, "A conexão só começa quando o anfitrião aperta Iniciar.", "pt_BR"),
            [],
        )
        self.assertTrue(missing_terms("You are the host.", "Você é o servidor.", "pt_BR"))
        # The server's host is the machine, and stays the other word.
        self.assertEqual(
            missing_terms("Readings the host will not report", "Leituras que a máquina não relata", "pt_BR"),
            [],
        )
        self.assertEqual(
            missing_terms("the host's processors", "os processadores da máquina", "pt_BR"), []
        )

    def test_a_match_is_a_game_played_not_a_correspondence(self):
        # What the engine shipped for the watch link's label.
        self.assertTrue(missing_terms("Watching a match", "Observando uma correspondência", "pt_BR"))
        self.assertTrue(missing_terms("Watching a match", "Ver una coincidencia", "es"))
        self.assertTrue(missing_terms("Watch the match", "Eine Übereinstimmung beobachten", "de"))
        self.assertEqual(missing_terms("Watch the match", "Assistir à partida", "pt_BR"), [])
        self.assertEqual(missing_terms("Watch the Match", "Смотреть матч", "ru"), [])
        # "No match" is a game too, and Italian gave "nessuna corrispondenza".
        self.assertTrue(missing_terms("No match is being played.", "Non c'è nessuna corrispondenza.", "it"))
        self.assertTrue(missing_terms("It opens a new match.", "Il ouvre une nouvelle correspondance.", "fr"))

    def test_a_browser_tab_is_not_a_page(self):
        source = "The Space opens in a new browser tab."
        self.assertTrue(missing_terms(source, "O Espaço abre numa nova página do navegador.", "pt_BR"))
        self.assertEqual(missing_terms(source, "O Espaço abre em uma nova aba do navegador.", "pt_BR"), [])

    def test_a_german_tab_may_be_a_registerkarte(self):
        source = "Press Join on the card to open the Space in a new tab."
        self.assertEqual(missing_terms(source, "Öffnen Sie den Raum in einer neuen Registerkarte.", "de"), [])

    def test_a_space_is_the_product_not_outer_space(self):
        source = "See the places of a Space"
        self.assertTrue(missing_terms(source, "宇宙の場所を見る", "ja"))
        self.assertTrue(missing_terms("Talking in a Space", "Разговор в космосе", "ru"))
        self.assertEqual(missing_terms(source, "スペースの場所を見る", "ja"), [])

    def test_the_space_bar_keeps_its_own_word(self):
        self.assertEqual(missing_terms("Press the space bar to jump.", "Нажмите пробел.", "ru"), [])

    def test_an_account_is_not_a_bill(self):
        source = "That is all the account needs."
        self.assertTrue(missing_terms(source, "Это все, что нужно для счета.", "ru"))
        self.assertEqual(missing_terms(source, "Это всё, что нужно аккаунту.", "ru"), [])

    def test_matching_is_not_held_to_the_game(self):
        for source in [
            "Passwords do not match",
            "A miniature of the conversation with the matching line wearing its highlight",
            "The active match is highlighted in orange.",
            "If nothing matches, you get a line that says no entries were found.",
            "in the search input to jump between matches. The chat scrolls to each match automatically.",
        ]:
            self.assertEqual(missing_terms(source, "irrelevante", "pt_BR"), [], source)

    def test_a_player_is_not_a_media_player(self):
        self.assertTrue(
            missing_terms("Right-click a player and choose Watch the Match.", "Faites un clic droit sur un lecteur et choisissez Regarder la partie.", "fr")
        )
        self.assertEqual(
            missing_terms("Right-click a player and choose Watch the Match.", "Faites un clic droit sur un joueur et choisissez Regarder la partie.", "fr"),
            [],
        )
        self.assertEqual(missing_terms("Audio and video attachments use native players", "lecteurs natifs", "fr"), [])

    def test_a_sound_is_played_back_in_a_media_player(self):
        source = "Audio and video play in a small player with the look of Hex Radio."
        # What the Portuguese model shipped: a game's player, playing a game.
        self.assertTrue(
            missing_terms(source, "Áudio e vídeo jogar em um pequeno jogador com o olhar de Hex Radio.", "pt_BR")
        )
        self.assertEqual(
            missing_terms(source, "Áudio e vídeo tocam em um pequeno reprodutor com o visual do Hex Radio.", "pt_BR"),
            [],
        )
        voice = "A voice message shows how long it is and plays in its own small player."
        self.assertTrue(missing_terms(voice, "Uma mensagem de voz toca em seu próprio pequeno jogador.", "pt_BR"))
        self.assertEqual(missing_terms(voice, "Uma mensagem de voz toca em seu próprio pequeno reprodutor.", "pt_BR"), [])

    def test_the_time_a_sound_has_played_is_not_a_game_played(self):
        source = "Its display shows the name, the time played and the spectrum of a sound."
        # What the Spanish and Italian models shipped.
        self.assertTrue(missing_terms(source, "Su pantalla muestra el nombre, el tiempo jugado y el espectro de un sonido.", "es"))
        self.assertTrue(missing_terms(source, "Il suo display mostra il nome, il tempo giocato e lo spettro di un suono.", "it"))
        self.assertEqual(
            missing_terms(source, "Su pantalla muestra el nombre, el tiempo transcurrido y el espectro de un sonido.", "es"),
            [],
        )

    def test_a_game_player_is_still_held_beside_a_media_sentence(self):
        # The game's sentence still asks for a game's player. (A wrong sense is
        # read over the whole translation, which cannot say which sentence a
        # word came from, so such a text keeps its English until it is split.)
        source = "Audio plays in the message. Right-click a player to watch the match."
        self.assertTrue(missing_terms(source, "O áudio toca na mensagem. Clique com o botão direito num tocador para assistir.", "pt_BR"))

    def test_playing_a_game_is_not_playing_back(self):
        source = "Play browser-native games against the computer."
        self.assertTrue(missing_terms(source, "ブラウザネイティブのゲームをコンピュータと再生します。", "ja"))
        self.assertEqual(missing_terms(source, "ブラウザネイティブのゲームでコンピュータと遊びます。", "ja"), [])
        # A recording is still played back.
        self.assertEqual(missing_terms("Play the voice message.", "ボイスメッセージを再生します。", "ja"), [])

    def test_a_bedroom_is_not_a_chat_room(self):
        self.assertTrue(missing_terms("How a room works", "Cómo funciona una habitación", "es"))
        self.assertEqual(missing_terms("How a room works", "Cómo funciona una sala", "es"), [])

    def test_a_space_character_is_a_figure_not_a_letter(self):
        # What the engine gave the character creator's help.
        self.assertTrue(missing_terms("Each tab is one part of your character", "Cada aba é uma parte do seu caractere", "pt_BR"))
        self.assertTrue(missing_terms("makes a new random character", "crée un nouveau caractère aléatoire", "fr"))
        self.assertEqual(missing_terms("makes a new character", "cria um novo personagem", "pt_BR"), [])
        self.assertEqual(missing_terms("the character creator", "de karakterschepper", "nl"), [])

    def test_letters_are_not_held_to_the_figure(self):
        # A count of letters, the character counter and "special characters"
        # are glyphs, and their translations say so.
        for source, translated, code in [
            ("Password must be at least 5 characters", "A senha deve ter pelo menos 5 caracteres", "pt_BR"),
            ("at most %{count} character(s)", "au plus %{count} caractère(s)", "fr"),
            ("A real-time character counter appears", "Ein Zeichenzähler erscheint", "de"),
            ("Can contain letters, numbers, special characters", "Pode conter letras, números, caracteres especiais", "pt_BR"),
        ]:
            self.assertEqual(missing_terms(source, translated, code), [], source)

    def test_a_constructs_sign_is_a_board_not_a_signal(self):
        self.assertNotEqual(
            missing_terms("That line does not fit on a sign.", "Essa linha não cabe num sinal.", "pt_BR"),
            [],
        )
        self.assertEqual(
            missing_terms("That line does not fit on a sign.", "Essa linha não cabe na placa.", "pt_BR"), []
        )
        # Signing in is no sign at all.
        self.assertEqual(missing_terms("Sign in to continue.", "Entre para continuar.", "pt_BR"), [])
        self.assertEqual(missing_terms("Sign-up is closed.", "O cadastro está fechado.", "pt_BR"), [])

    def test_a_feed_is_a_news_source_not_fodder(self):
        source = "Add an RSS/Atom feed"

        # What the engines shipped: animal feed, and a seed.
        self.assertTrue(missing_terms(source, "Dodaj paszę RSS/Atom", "pl"))
        self.assertTrue(missing_terms(source, "Добавить RSS/Atom кормить", "ru"))
        self.assertTrue(missing_terms(source, "添加 RSS/Atom 种子", "zh_hans"))
        self.assertEqual(missing_terms(source, "Ajouter un flux RSS/Atom", "fr"), [])
        self.assertEqual(missing_terms(source, "Добавить RSS/Atom ленту", "ru"), [])

    def test_a_feed_travels_masked_and_comes_back_in_the_languages_form(self):
        from i18n.pipeline import Pipeline
        from i18n.protection import protect

        masked, replacements = protect("Feed removed. Add another feed.")
        self.assertNotIn("eed", masked)
        self.assertEqual(sorted(replacements.values()), ["Feed", "feed"])

        class Echo:
            def translate(self, text):
                return text.replace("removed. Add another", "supprimé. Ajoutez un autre")

        pipeline = Pipeline(Echo(), locale_code="fr")
        self.assertEqual(
            pipeline.translate_one("Feed removed. Add another feed."),
            "Flux supprimé. Ajoutez un autre flux.",
        )

    def test_a_suit_travels_masked_and_comes_back_as_the_cards_word(self):
        from i18n.pipeline import Pipeline
        from i18n.protection import protect

        masked, replacements = protect("Build each suit. Hex Spider: Two Suits mixes them. Your HEV suit.")
        self.assertEqual(
            sorted(replacements.values()), ["Hex Spider: Two Suits", "suit"]
        )

        class Echo:
            def translate(self, text):
                return text.replace("Build each", "Construa cada")

        pipeline = Pipeline(Echo(), locale_code="pt_BR")
        self.assertEqual(pipeline.translate_one("Build each suit."), "Construa cada naipe.")
        # German has no form: the English word fails the check, and the source stays.
        german = Pipeline(Echo(), locale_code="de")
        self.assertEqual(german.translate_one("Build each suit."), "Build each suit.")

    def test_a_games_title_is_never_half_swapped(self):
        from i18n import names

        for locale in ("zh_hans", "zh_hant", "pt_BR", "ja"):
            text = names.localize("Play Hex Spider: Two Suits, or Hex FreeCell.", locale)
            self.assertNotIn("Hex 蜘", text, locale)
            self.assertNotIn("Hex 空", text, locale)
            self.assertNotIn("Hex スパ", text, locale)

    def test_a_feed_with_no_space_around_it_is_still_swapped(self):
        from i18n import names

        self.assertEqual(names.localize("feedは大きすぎます。", "ja"), "フィードは大きすぎます。")
        self.assertEqual(names.localize("feedback", "ja"), "feedback")

    def test_a_games_title_is_kept_not_translated(self):
        from i18n import names

        # The engine made Hex Jungle "Selva Hex" and "六角ジャングル".
        self.assertEqual(names.form("Hex Jungle", "pt_BR"), "Hex Jungle")
        self.assertEqual(names.form("Hex Jungle", "ja"), "ヘックスジャングル")

    def test_the_drawing_programs_name_is_kept_not_translated(self):
        from i18n import names

        # Translated as words it came back as a painting, and the sentence
        # around it was rejected and left in English.
        self.assertEqual(names.form("Hex Paint", "pt_BR"), "Hex Paint")
        self.assertEqual(names.form("Hex Paint", "ja"), "ヘックスペイント")

    def test_the_text_art_program_is_named_as_each_language_names_ascii_art(self):
        from i18n import names

        # Inside a sentence the engine left it half translated, "ASCII Arte".
        self.assertEqual(names.form("ASCII Art", "pt_BR"), "Arte ASCII")
        self.assertEqual(names.form("ASCII Art", "de"), "ASCII-Art")
        self.assertEqual(names.form("ASCII Art", "pl"), "ASCII Art")

    def test_the_picture_programs_are_masked_whole_wherever_the_sentence_puts_them(self):
        from i18n.protection import protect

        # Unmasked at the start of a sentence, "ASCII Art turns…" came back
        # "ASCII Arte transforma…", and "Hex Paint" as "Tinta Hex".
        for text, name in [("ASCII Art turns a word", "ASCII Art"), ("Open Hex Paint now", "Hex Paint")]:
            masked, replacements = protect(text)
            self.assertNotIn(name, masked)
            self.assertIn(name, replacements.values())

    def test_a_url_a_placeholder_a_command_and_a_channel_keep_their_feed(self):
        from i18n import names
        from i18n.protection import protect, restore

        text = "dans %{feed}. Voir https://blog.example.com/feed.xml #feeds /feed le feed"
        self.assertEqual(
            names.localize(text, "fr"),
            "dans %{feed}. Voir https://blog.example.com/feed.xml #feeds /feed le flux",
        )

        masked, replacements = protect("Join #feeds or run /feed now")
        self.assertEqual(restore(masked, replacements), "Join #feeds or run /feed now")

    def test_a_camera_feed_is_not_masked(self):
        from i18n.protection import protect

        _, replacements = protect("Your screen is replacing the camera feed.")
        self.assertNotIn("feed", replacements.values())

    def test_a_camera_feed_is_a_picture_not_a_news_feed(self):
        source = "Your screen is replacing the camera feed."

        self.assertEqual(missing_terms(source, "Je scherm vervangt de camerabeelden.", "nl"), [])

    def test_a_die_is_the_games_cube_not_death(self):
        self.assertTrue(missing_terms("rolled the die: 5", "rodó la muerte: 5", "es"))
        self.assertEqual(missing_terms("rolled the dice and got 5", "rodó los dados y sacó 5", "es"), [])
        self.assertEqual(missing_terms("They will die.", "Van a morir.", "es"), [])

    def test_a_piece_is_not_a_scrap_and_pinned_is_not_stuck(self):
        self.assertTrue(missing_terms("Pick a piece.", "Escolha um pedaço.", "pt_BR"))
        self.assertEqual(missing_terms("Pick a piece.", "Escolha uma peça.", "pt_BR"), [])
        self.assertTrue(missing_terms("Its pinned messages.", "Suas mensagens presas.", "pt_BR"))
        self.assertEqual(missing_terms("Its pinned messages.", "Suas mensagens fixadas.", "pt_BR"), [])
        self.assertTrue(missing_terms("Opens in a new tab.", "Abre numa nova página.", "pt_BR"))

    def test_the_game_room_is_a_room_to_play_in(self):
        self.assertTrue(missing_terms("The game room is full.", "A partida está cheia.", "pt_BR"))
        self.assertEqual(missing_terms("The game room is full.", "A sala de jogos está cheia.", "pt_BR"), [])
        self.assertTrue(missing_terms("The game room is full.", "Le jeu est plein.", "fr"))
        self.assertEqual(missing_terms("The game room is full.", "La salle de jeux est pleine.", "fr"), [])

    def test_a_word_for_the_game_room_need_not_be_the_chats_room(self):
        self.assertEqual(missing_terms("The game room is full.", "Das Spielzimmer ist voll.", "de"), [])
        self.assertEqual(missing_terms("The game room is full.", "游戏室已满。", "zh_hans"), [])
        self.assertTrue(missing_terms("The room is full.", "Das Zimmer ist voll.", "de"))

    def test_the_office_is_a_room_not_a_post(self):
        self.assertTrue(missing_terms("Go into the office.", "Entre no gabinete.", "pt_BR"))
        self.assertTrue(missing_terms("The office is full.", "El cargo está lleno.", "es"))
        self.assertEqual(missing_terms("The office is full.", "O escritório está cheio.", "pt_BR"), [])
        self.assertEqual(missing_terms("The office is full.", "Das Büro ist voll.", "de"), [])
        self.assertTrue(missing_terms("Loading the office...", "役職をロードする...", "ja"))
        self.assertEqual(missing_terms("Loading the office...", "オフィスをロード中...", "ja"), [])

    def test_capital_letters_are_letters_not_money(self):
        source = "Capital letters do not matter"
        self.assertTrue(missing_terms(source, "Las letras de capital no importan", "es"))
        self.assertTrue(missing_terms(source, "資本の手紙は重要ではありません", "ja"))
        self.assertEqual(missing_terms(source, "Las mayúsculas no importan", "es"), [])
        self.assertEqual(missing_terms(source, "大文字は関係ありません", "ja"), [])

    def test_a_letter_of_the_alphabet_is_not_a_letter_in_the_post(self):
        source = "Start with a letter."
        self.assertTrue(missing_terms(source, "Começa com uma carta.", "pt_BR"))
        self.assertTrue(missing_terms(source, "Beginnen Sie mit einem Brief.", "de"))
        self.assertEqual(missing_terms(source, "Comece com uma letra.", "pt_BR"), [])
        self.assertEqual(missing_terms(source, "Beginnen Sie mit einem Buchstaben.", "de"), [])

    def test_spaces_between_characters_are_not_places(self):
        self.assertTrue(missing_terms("No spaces.", "Keine Plätze.", "de"))
        self.assertEqual(missing_terms("No spaces.", "Keine Leerzeichen.", "de"), [])

    def test_signing_in_is_not_signing_up(self):
        source = "Sign in or create an account"
        self.assertTrue(missing_terms(source, "Registrieren oder ein Konto erstellen", "de"))
        self.assertEqual(missing_terms(source, "Anmelden oder ein Konto erstellen", "de"), [])

    # Measured on the Arcade's strings.
    def test_the_arcade_is_the_windows_name_not_an_arch(self):
        self.assertTrue(missing_terms("Arcade: Adventures", "Arcada: Aventuras", "es"))
        self.assertTrue(missing_terms("Arcade: FPS", "拱门:FPS", "zh_hans"))
        self.assertTrue(missing_terms("Arcade flow diagram", "Ablaufdiagramm", "de"))
        self.assertEqual(missing_terms("Arcade: FPS", "街机：FPS", "zh_hans"), [])
        self.assertEqual(missing_terms("Arcade: FPS", "Аркада: FPS", "ru"), [])

    def test_a_shooter_is_a_game_not_a_marksman(self):
        source = "The Arcade lets you play classic shooters and adventures."
        self.assertTrue(missing_terms(source, "O Arcade permite jogar atiradores clássicos.", "pt_BR"))
        self.assertEqual(
            missing_terms(source, "O Arcade permite jogar clássicos de tiro e aventuras.", "pt_BR"),
            [],
        )

    def test_a_vine_is_swung_on_not_a_grapevine(self):
        source = "— Let go of the vine"
        self.assertTrue(missing_terms(source, "— Soltar a videira", "pt_BR"))
        self.assertEqual(missing_terms(source, "— Soltar o cipó", "pt_BR"), [])
        self.assertTrue(missing_terms(source, "— ぶどうに行く", "ja"))
        self.assertEqual(missing_terms(source, "— ツタを放す", "ja"), [])

    def test_quicksand_is_not_plain_sand(self):
        source = "A pit, quicksand or fire costs a life."
        self.assertTrue(missing_terms(source, "Un pozo, arena o fuego cuesta una vida.", "es"))
        self.assertEqual(
            missing_terms(source, "Un pozo, arenas movedizas o fuego cuesta una vida.", "es"), []
        )

    def test_a_treasure_is_not_jewellery(self):
        self.assertTrue(missing_terms("treasures", "ジュエリー", "ja"))
        self.assertEqual(missing_terms("treasures", "宝物", "ja"), [])

    def test_reviewing_details_is_not_a_critics_review(self):
        source = "Review details, then press %{play}"
        self.assertTrue(missing_terms(source, "Detalles de la reseña, luego presione %{play}", "es"))
        self.assertTrue(missing_terms(source, "Подробности обзора, затем нажмите %{play}", "ru"))
        self.assertEqual(missing_terms(source, "Revise los detalles y pulse %{play}", "es"), [])

    def test_tips_are_advice_not_ends(self):
        self.assertTrue(missing_terms("its keyboard controls and tips", "sus controles y las puntas", "es"))
        self.assertEqual(missing_terms("its keyboard controls and tips", "sus controles y consejos", "es"), [])

    def test_a_separable_sign_in_verb_still_signs_in(self):
        source = "so it asks you to sign in first"
        self.assertEqual(missing_terms(source, "so dass es Sie bittet, sich zuerst anzumelden", "de"), [])
        self.assertEqual(missing_terms(source, "dus vraagt het je om je eerst aan te melden", "nl"), [])
        self.assertTrue(missing_terms(source, "więc prosi o wpisanie się najpierw", "pl"))

    def test_portuguese_locales_share_their_forms(self):
        self.assertEqual(missing_terms("Your nickname", "A sua alcunha", "pt_PT"), [])
        self.assertTrue(missing_terms("Your nickname", "Seu nome", "pt_BR"))

    def test_a_term_inside_a_command_is_syntax_not_vocabulary(self):
        self.assertEqual(missing_terms("Type /channel now", "Digite /channel agora", "pt_BR"), [])

    def test_a_source_without_the_terms_asks_for_nothing(self):
        self.assertEqual(missing_terms("Free, nothing to install", "Grátis", "pt_BR"), [])

    def test_inflected_forms_match_by_stem(self):
        self.assertEqual(missing_terms("Leave the channel", "Opuść kanału", "pl"), [])


class ForeignFormsTest(unittest.TestCase):
    def test_a_link_stays_a_link(self):
        self.assertTrue(missing_terms("%{count} links", "%{count} ligações", "pt_BR"))
        self.assertTrue(missing_terms("1 link", "Plik 1", "pl"))
        self.assertEqual(missing_terms("%{count} links", "%{count} links", "pt_BR"), [])

    def test_portugal_says_ligacao_for_a_link(self):
        self.assertEqual(missing_terms("Copy Invite Link", "Copiar ligação de convite", "pt_PT"), [])
        self.assertTrue(missing_terms("Copy Invite Link", "Copiar ligação de convite", "pt_BR"))

    def test_european_forms_are_foreign_to_pt_br(self):
        # What the single Portuguese model gave the Brazilian page.
        self.assertEqual(
            foreign_forms("Escolhe uma alcunha e entras.", "pt_BR"), ["alcunha", "entras"]
        )

    def test_the_browsers_call_strings_european_forms_are_foreign_to_pt_br(self):
        # What the model gave the browser catalog's P2P and Space messages.
        self.assertEqual(
            foreign_forms("Autorização da câmara negada.", "pt_BR"), ["câmara"]
        )
        self.assertEqual(foreign_forms("Erro ao ler o ficheiro.", "pt_BR"), ["ficheiro"])
        self.assertEqual(foreign_forms("A ligar ao espaço...", "pt_BR"), ["A ligar"])
        self.assertEqual(
            foreign_forms("À espera da oferta dos media.", "pt_BR"), ["À espera", "dos media"]
        )

    def test_the_construct_helps_european_forms_are_foreign_to_pt_br(self):
        self.assertEqual(
            foreign_forms("As peças movem-se quando as arrastas, e todos vêem.", "pt_BR"),
            ["arrastas", "vêem"],
        )
        self.assertEqual(foreign_forms("As pessoas decoram-na juntas.", "pt_BR"), ["decoram-na"])
        self.assertEqual(foreign_forms("Arraste-a com o rato.", "pt_BR"), ["com o rato"])
        self.assertEqual(foreign_forms("Pressione R para rodar uma peça.", "pt_BR"), ["rodar uma peça"])

    def test_the_constructs_european_forms_are_foreign_to_pt_br(self):
        self.assertEqual(
            foreign_forms("Senta-te numa cadeira ou levanta-te.", "pt_BR"), ["Senta-te", "levanta-te"]
        )
        self.assertEqual(foreign_forms("No Constructo, rode a peça", "pt_BR"), ["rode a peça"])
        self.assertEqual(foreign_forms("Sente-se numa cadeira", "pt_BR"), [])

    def test_the_european_tu_preterite_is_foreign_to_pt_br(self):
        self.assertEqual(
            foreign_forms("O Construct continua como o deixaste.", "pt_BR"), ["deixaste"]
        )
        self.assertEqual(foreign_forms("O Construct fica como você deixou.", "pt_BR"), [])

    def test_the_european_noun_for_registration_is_foreign_to_pt_br(self):
        # What the engine gave "View channel registration info" for Brazil.
        self.assertEqual(foreign_forms("Ver informações de registo do canal", "pt_BR"), ["registo"])
        self.assertEqual(foreign_forms("Ver informações de registro do canal", "pt_BR"), [])

    def test_the_creators_european_forms_are_foreign_to_pt_br(self):
        self.assertEqual(
            foreign_forms("Toda a gente no espaço vê-te entrar.", "pt_BR"), ["Toda a gente", "vê-te"]
        )
        self.assertEqual(foreign_forms("Da próxima vez que entrares", "pt_BR"), ["entrares"])
        self.assertEqual(foreign_forms("Todo mundo no espaço vê você entrar.", "pt_BR"), [])

    def test_the_offices_european_forms_are_foreign_to_pt_br(self):
        self.assertTrue(foreign_forms("O escritório vem mobilado.", "pt_BR"))
        self.assertTrue(foreign_forms("Todos podem adicionar-lhe peças.", "pt_BR"))
        self.assertTrue(foreign_forms("A carregar o escritório...", "pt_BR"))
        self.assertTrue(foreign_forms("A porta leva-te de volta.", "pt_BR"))
        self.assertEqual(foreign_forms("O escritório vem mobiliado.", "pt_BR"), [])

    def test_the_arcades_european_forms_are_foreign_to_pt_br(self):
        for text in (
            "O Arcade permite-lhe jogar no navegador.",
            "O botão abre-o numa aba.",
            "Estes partilham o mesmo gestor de janelas.",
            "Reveja os detalhes.",
            "Por isso pede-lhe para entrar quando o seu não está registado.",
        ):
            self.assertTrue(foreign_forms(text, "pt_BR"), text)

    def test_the_accented_stopping_verb_is_foreign_to_pt_br(self):
        self.assertEqual(foreign_forms("Um administrador pára o bot.", "pt_BR"), ["pára"])
        self.assertEqual(foreign_forms("Um administrador para o bot.", "pt_BR"), [])

    def test_italian_is_written_with_its_accent(self):
        self.assertEqual(italian_accents("L'ufficio e' pieno."), "L'ufficio è pieno.")
        self.assertEqual(italian_accents("E' chiuso, e' vero"), "È chiuso, è vero")
        # An apostrophe that elides a word is left alone.
        self.assertEqual(italian_accents("l'ufficio e l'arcade"), "l'ufficio e l'arcade")

    def test_a_desk_is_not_a_secretary_in_brazil(self):
        self.assertTrue(foreign_forms("Um escritório com secretárias e uma mesa", "pt_BR"))

    def test_the_plural_of_registered_is_european_too(self):
        self.assertEqual(
            foreign_forms("Hex Radio é para membros registados.", "pt_BR"), ["registados"]
        )
        self.assertEqual(foreign_forms("O directório não responde.", "pt_BR"), ["directório"])

    def test_brazilian_text_passes(self):
        self.assertEqual(foreign_forms("Escolha um apelido e pronto.", "pt_BR"), [])

    def test_pt_pt_is_not_judged(self):
        self.assertEqual(foreign_forms("A tua alcunha", "pt_PT"), [])

    def test_a_form_inside_a_longer_word_is_not_matched(self):
        self.assertEqual(foreign_forms("Estude a rua com atenção.", "pt_BR"), [])


class BrazilianFormsTest(unittest.TestCase):
    # The one Portuguese model writes Portugal's Portuguese. What has a single
    # Brazilian equivalent is rewritten on the way out, so the translation
    # ships instead of being refused by foreign_forms and kept in English.
    def test_rewrites_portugals_words(self):
        self.assertEqual(
            brazilian_forms("O microfone e a câmara estão desligados."),
            "O microfone e a câmera estão desligados.",
        )
        self.assertEqual(brazilian_forms("Erro ao ler o ficheiro."), "Erro ao ler o arquivo.")
        self.assertEqual(brazilian_forms("A reacção da conferência"), "A reação da conferência")
        self.assertEqual(brazilian_forms("A tua câmara"), "A sua câmera")
        # Measured on Hex Radio's sign-in line and its catalog's error.
        self.assertEqual(
            brazilian_forms("Hex Radio é para membros registados."),
            "Hex Radio é para membros registrados.",
        )
        self.assertEqual(
            brazilian_forms("O directório da estação não está respondendo."),
            "O diretório da estação não está respondendo.",
        )

    def test_rewrites_the_sudoku_words_portugal_spells_its_own_way(self):
        self.assertEqual(
            brazilian_forms("Um dígito fica cinzento abaixo da grelha quando está correcto."),
            "Um dígito fica cinza abaixo da grade quando está correto.",
        )
        self.assertEqual(
            brazilian_forms("Quanto mais rápido terminares. Activar ou desactivar as notas."),
            "Quanto mais rápido terminar. Ativar ou desativar as notas.",
        )

    def test_rewrites_spellings_and_phrases_of_the_same_gender(self):
        self.assertEqual(
            brazilian_forms("À espera da oferta dos media."), "Aguardando a oferta da mídia."
        )
        self.assertEqual(
            brazilian_forms("O dispositivo seleccionado não está disponível."),
            "O dispositivo selecionado não está disponível.",
        )

    def test_leaves_a_noun_of_another_gender_to_the_variant_check(self):
        # "A partilha de ecrã foi desactivada" would become "O compartilhamento
        # de tela foi desativada": the agreement breaks, so it is refused instead.
        out = brazilian_forms("A partilha de ecrã foi desactivada.")
        self.assertEqual(foreign_forms(out, "pt_BR"), ["partilha", "ecrã"])

    def test_turns_the_european_progressive_into_the_gerund(self):
        self.assertEqual(brazilian_forms("A carregar o Espaço..."), "Carregando o Espaço...")
        self.assertEqual(brazilian_forms("A desenhar o Espaço..."), "Desenhando o Espaço...")
        self.assertEqual(
            brazilian_forms("A câmera não está a ser enviada."), "A câmera não está sendo enviada."
        )
        self.assertEqual(brazilian_forms("A tentar recuperar."), "Tentando recuperar.")

    def test_leaves_brazilian_infinitives_alone(self):
        # "começou a falar" is Brazilian too; only the sentence-opening and
        # "estar a" progressives are Portugal's.
        self.assertEqual(brazilian_forms("Ele começou a falar."), "Ele começou a falar.")
        self.assertEqual(brazilian_forms("A câmera está ligada."), "A câmera está ligada.")

    def test_rewritten_output_passes_the_variant_check(self):
        out = brazilian_forms("A tua câmara não está a ser enviada.")
        self.assertEqual(foreign_forms(out, "pt_BR"), [])



if __name__ == "__main__":
    unittest.main()
