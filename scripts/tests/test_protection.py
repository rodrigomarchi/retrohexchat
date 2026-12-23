"""Fragments a translator must not touch."""

from __future__ import annotations

import unittest

from i18n.protection import (
    has_sentinel_residue,
    protect,
    restore,
    should_machine_translate,
)
from i18n.quality import is_usable_translation


class ProtectTest(unittest.TestCase):
    def test_sentinels_carry_no_markup(self):
        # Markup-shaped tokens are what the model mangled before.
        protected, _ = protect("Open %{channel} via /join now")

        self.assertNotIn("<", protected)
        self.assertNotIn(">", protected)

    def test_masks_placeholders_and_commands(self):
        _, replacements = protect("Open %{channel} via /join now")

        self.assertEqual(set(replacements.values()), {"%{channel}", "/join"})

    def test_a_word_pair_is_prose_not_a_command(self):
        # "Give/Remove Voice" came back as "Dar ou Remover/Remove Voz": the
        # "/Remove" after a word was masked as a command and kept in English.
        _, replacements = protect("Give/Remove Voice and Mute/Unmute")

        self.assertEqual(replacements, {})

    def test_a_word_pair_after_any_alphabet_is_prose_not_a_command(self):
        # "браузера/WebRTC" was masked as the command "/WebRTC", in Russian
        # and Chinese alike: a word before the slash is a word in any script.
        for text in ("состояние браузера/WebRTC", "浏览器/WebRTC 状态"):
            with self.subTest(text=text):
                _, replacements = protect(text)

                self.assertFalse([value for value in replacements.values() if value.startswith("/")])

    def test_a_path_is_masked_whole(self):
        _, replacements = protect("Open /chat/help or type /join")

        self.assertEqual(set(replacements.values()), {"/chat/help", "/join"})

    def test_masks_the_dos_classics_and_their_makers(self):
        # "Epic MegaGames" came back as "MegaGames Épicos, jogos épicos".
        _, replacements = protect("Tim Sweeney made ZZT at Epic MegaGames, today's Epic Games")

        self.assertEqual(set(replacements.values()), {"ZZT", "Epic MegaGames", "Epic Games"})

    def test_masks_reactos_and_its_programs(self):
        # The ReactOS PC's desktop is English: its programs keep their names.
        _, replacements = protect("Draw in Paint, write in WordPad, play WineMine on ReactOS")

        self.assertEqual(set(replacements.values()), {"Paint", "WordPad", "WineMine", "ReactOS"})

    def test_masks_kolibrios_and_its_programs(self):
        # The KolibriOS PC's desktop is English: its programs keep their names.
        _, replacements = protect("Draw in Animage, write in TinyPad, then open RUN on KolibriOS")

        self.assertEqual(set(replacements.values()), {"Animage", "TinyPad", "RUN", "KolibriOS"})

    def test_masks_riscos_and_its_programs(self):
        # The RISC OS PC's desktop is English: its programs keep their names.
        _, replacements = protect("Play MineHunt and write music in Maestro on RISC OS")

        self.assertEqual(set(replacements.values()), {"MineHunt", "Maestro", "RISC OS"})

    def test_masks_pdp11_and_its_programs(self):
        # The PDP-11's systems and games keep their names.
        _, replacements = protect("Play Zork on Unix V5 on the PDP-11")

        self.assertEqual(set(replacements.values()), {"Zork", "Unix V5", "PDP-11"})

    def test_masks_dsl_and_its_programs(self):
        # DSL's programs keep their names, as their authors name them.
        _, replacements = protect("Open mtPaint on Damn Small Linux")

        self.assertEqual(set(replacements.values()), {"mtPaint", "Damn Small Linux"})

    def test_masks_atarist_and_its_programs(self):
        # The Atari ST's programs keep their names, as their authors name them.
        _, replacements = protect("Play Uranus Lander on the Atari ST with EmuTOS")

        self.assertEqual(set(replacements.values()), {"Uranus Lander", "Atari ST", "EmuTOS"})

    def test_masks_brands(self):
        _, replacements = protect("Register through NickServ and ChanServ")

        self.assertIn("NickServ", replacements.values())
        self.assertIn("ChanServ", replacements.values())

    def test_masks_a_services_reply_prefix_whole(self):
        # es dropped "[BotService]"; id answered 'Font color = "# 404040" BotService:'.
        masked, replacements = protect("[BotService] Feed added: %{url}")
        self.assertIn("[BotService]", replacements.values())
        self.assertNotIn("BotService", masked)
        self.assertEqual(restore(masked, replacements), "[BotService] Feed added: %{url}")

    def test_masks_the_end_of_time_as_a_name(self):
        # pt: "Fim de Tempo", a translation of a place the game named.
        _, replacements = protect("Go back to the End of Time?")
        self.assertIn("End of Time", replacements.values())

    def test_masks_the_interface_glyphs(self):
        # pt_BR: "Start ▸ Navigate" came back as "Iniciar □ Navegar", and
        # "↻ Reconnecting:" as "□ Reconectando:".
        for text, glyph in [("Start ▸ Navigate", "▸"), ("↻ Reconnecting:", "↻")]:
            protected, replacements = protect(text)

            self.assertNotIn(glyph, protected)
            self.assertIn(glyph, replacements.values())
            self.assertEqual(restore(protected, replacements), text)

    def test_masks_key_chords(self):
        # pt_BR: "Shift+Tab" came back as "Shift+ Aba".
        for text, chord in [
            ("Press Shift+Tab to go back", "Shift+Tab"),
            ("Shift+F10 opens the menu", "Shift+F10"),
            ("Ctrl+Shift+F finds", "Ctrl+Shift+F"),
            ("Ctrl+Shift+] next window", "Ctrl+Shift+]"),
            ("F10 alone", "F10"),
        ]:
            protected, replacements = protect(text)

            self.assertNotIn(chord, protected)
            self.assertIn(chord, replacements.values())
            self.assertEqual(restore(protected, replacements), text)

    def test_leaves_words_that_look_like_keys_alone(self):
        _, replacements = protect("Shifting priorities and F-sharp")

        self.assertEqual(replacements, {})

    def test_masks_mirc_and_irc(self):
        _, replacements = protect("A chat in the style of mIRC, not an IRC network")

        self.assertEqual(set(replacements.values()), {"mIRC", "IRC"})

    def test_masks_modes_and_alias_variables(self):
        _, replacements = protect("Modes such as +m and -v, with $1 to $9 and $nick")

        self.assertEqual(set(replacements.values()), {"+m", "-v", "$1", "$9", "$nick"})

    def test_masks_protocol_names(self):
        # Russian shipped CTCP transliterated as "КТКП".
        _, replacements = protect("There is no CTCP, and no DCC either. Do NOT retry.")

        self.assertEqual(set(replacements.values()), {"CTCP", "DCC"})

    def test_masks_the_brand_as_written_in_prose(self):
        # Dutch dropped "— Retro Hex Chat" from the page titles.
        _, replacements = protect("IRC chat rooms in your browser — Retro Hex Chat")

        self.assertIn("Retro Hex Chat", replacements.values())

    def test_leaves_hyphenated_words_alone(self):
        _, replacements = protect("Half-ops keep an e-mail list")

        self.assertEqual(replacements, {})

    def test_masks_audit_log_keys(self):
        _, replacements = protect("Action channel.create was logged")

        self.assertIn("channel.create", replacements.values())

    def test_masks_urls_and_code_spans(self):
        _, replacements = protect("See https://example.com or `mix test`")

        self.assertIn("https://example.com", replacements.values())
        self.assertIn("`mix test`", replacements.values())

    def test_sentinels_are_unique_per_fragment(self):
        _, replacements = protect("%{a} and %{b} and %{c}")

        self.assertEqual(len(replacements), 3)
        self.assertEqual(len(set(replacements)), 3)


class RestoreTest(unittest.TestCase):
    def test_round_trips_unchanged_output(self):
        protected, replacements = protect("Join %{channel} with /join")

        self.assertEqual(restore(protected, replacements), "Join %{channel} with /join")

    def test_tolerates_recased_and_padded_sentinels(self):
        protected, replacements = protect("Join %{channel}")
        token = next(iter(replacements))
        mangled = protected.replace(token, token.lower().replace("PH", " ph "))

        self.assertEqual(restore(mangled, replacements), "Join %{channel}")

    def test_a_fragment_holding_another_fragments_token_comes_back_whole(self):
        # A later pattern can take in a sentinel an earlier one left: the
        # outer fragment must come back before the token inside it does.
        replacements = {"XPH0X": "WebRTC", "XPH1X": "/XPH0X"}

        self.assertEqual(restore("go XPH1X now", replacements), "go /WebRTC now")

    def test_keeps_backslashes_in_restored_values(self):
        self.assertEqual(restore("see XPH0X", {"XPH0X": r"C:\path\to"}), r"see C:\path\to")

    def test_keeps_regex_group_syntax_in_restored_values(self):
        self.assertEqual(restore("XPH0X", {"XPH0X": r"\g<0>"}), r"\g<0>")


class ResidueTest(unittest.TestCase):
    def test_detects_current_sentinel(self):
        self.assertTrue(has_sentinel_residue("Uso: XPH0X"))

    def test_detects_retired_markup_sentinel(self):
        # Cached values from the old scheme must be treated as unusable.
        self.assertTrue(has_sentinel_residue("Uso: <ph0></ph0>"))

    def test_clean_text_has_no_residue(self):
        self.assertFalse(has_sentinel_residue("Uso: /admin canal"))


class ShouldMachineTranslateTest(unittest.TestCase):
    def test_skips_strings_without_words(self):
        self.assertFalse(should_machine_translate("%{count} — %{total}"))

    def test_skips_bare_slash_commands(self):
        self.assertFalse(should_machine_translate("/admin channel delete"))

    def test_skips_a_command_example_even_when_it_ends_in_a_full_stop(self):
        # Its words are what the reader types: "set" must not become "definir".
        self.assertFalse(should_machine_translate("/bot set GreeterBot greeting Hello there."))

    def test_accepts_prose(self):
        self.assertTrue(should_machine_translate("Channel created and registered."))


if __name__ == "__main__":
    unittest.main()


class PcInterfaceTest(unittest.TestCase):
    """A retro PC's interface is in English whatever the reader's language:
    its sheets name its menus and windows as the PC shows them. pt_BR wrote
    "Exibir ▸ Científica" for the ReactOS calculator's View ▸ Scientific, and
    "Vídeo O ▸ Screen Saver" for Display ▸ Screen Saver."""

    def test_a_pc_menu_path_travels_whole(self):
        _, replacements = protect("Display ▸ Screen Saver tries every screen saver.", pc_ui=True)

        self.assertIn("Display ▸ Screen Saver", replacements.values())

    def test_a_pc_window_name_travels_whole(self):
        _, replacements = protect(
            "The page's button opens the Security window, whose Task Manager button opens it",
            pc_ui=True,
        )

        self.assertIn("Security", replacements.values())
        self.assertIn("Task Manager", replacements.values())

    def test_a_pc_button_name_travels_whole(self):
        # The KolibriOS fifteen puzzle's button reads Shuffle on the PC.
        _, replacements = protect("Shuffle, at the bottom right, mixes the tiles.", pc_ui=True)

        self.assertIn("Shuffle", replacements.values())

    def test_a_pc_key_and_button_travel_whole(self):
        # pt_BR wrote "APLICAR" for SkinConfig's APPLY and "Print" for PrintScreen.
        _, replacements = protect("Colour changes wait for APPLY; Ctrl+PrintScreen too.", pc_ui=True)

        self.assertIn("APPLY", replacements.values())
        self.assertIn("PrintScreen", replacements.values())

    def test_the_pc_tabs_restart_travels_whole(self):
        # The PC's tab is English and its button reads Restart; pt_BR wrote
        # "Reiniciar" for it in every PC's window.
        _, replacements = protect("If the PC gets stuck, Restart boots it again.", pc_ui=True)

        self.assertIn("Restart", replacements.values())

    def test_a_lowercase_restart_is_a_verb(self):
        _, replacements = protect("Closing the tab and opening it again restarts it.", pc_ui=True)

        self.assertNotIn("restart", " ".join(replacements.values()).lower())
        # KolibriOS's Pong key: "Restart the level" is the verb.
        _, replacements = protect("Restart the level; on the title, quit", pc_ui=True)

        self.assertNotIn("Restart", replacements.values())

    def test_the_name_before_button_travels_whole(self):
        # pt_BR wrote "o botão Novo" and ja 「新規」 for the DSL calendar's New
        # button; the PC labels it New.
        source = "Its New button adds an event; its View button draws the month."
        _, replacements = protect(source, pc_ui=True)

        self.assertIn("New", replacements.values())
        self.assertIn("View", replacements.values())

    def test_a_button_name_with_slashes_travels_whole(self):
        _, replacements = protect("The S/M/L button changes the board's size.", pc_ui=True)

        self.assertIn("S/M/L", replacements.values())

    def test_a_determiner_before_button_is_not_a_name(self):
        for source in ("The button opens it.", "Many buttons do the opposite.", "Its button is red."):
            with self.subTest(source=source):
                _, replacements = protect(source, pc_ui=True)

                self.assertEqual({}, replacements)

    def test_the_chat_translates_its_button_names(self):
        _, replacements = protect("Its New button adds a channel.")

        self.assertNotIn("New", replacements.values())

    def test_a_fragment_inside_another_is_kept_as_its_original_text(self):
        # A file name masked first, then the path around it: the path's value was
        # "/sys/XPH0X", which no translation carries, and every locale fell back.
        source = "F9 works on a saved .asm file: open /sys/example.asm and press F9."
        masked, replacements = protect(source, pc_ui=True)

        self.assertIn("/sys/example.asm", replacements.values())
        self.assertFalse(any(has_sentinel_residue(value) for value in replacements.values()))
        self.assertEqual(restore(masked, replacements), source)
        self.assertTrue(is_usable_translation(source, source, replacements))

    def test_a_key_combination_never_cuts_a_sentinel(self):
        # "Ctrl+" then the masked PrintScreen: the key pattern took "Ctrl+X" out of
        # "Ctrl+XPH0X", and every locale fell back to English.
        source = "Ctrl+PrintScreen opens Easyshot too."
        masked, replacements = protect(source, pc_ui=True)

        self.assertIn("Ctrl+PrintScreen", replacements.values())
        self.assertEqual(restore(masked, replacements), source)
        self.assertTrue(is_usable_translation(source, source, replacements))

    def test_a_path_ending_in_an_ellipsis_keeps_it(self):
        _, replacements = protect("Or open Start ▸ Run…, type sol and press Enter.", pc_ui=True)

        self.assertIn("Start ▸ Run…", replacements.values())

    def test_a_window_named_as_a_sentence_s_subject_stays_english(self):
        # pt_BR sent the reader to "Vídeo", a name ReactOS's Control Panel does not show.
        source = "Display changes the wallpaper; Date and Time sets the clock; Mouse sets the pointer."
        _, replacements = protect(source, pc_ui=True)

        self.assertEqual({"Display", "Date and Time", "Mouse"}, set(replacements.values()))

    def test_risc_os_s_draw_is_a_program_s_name(self):
        # pt_BR wrote "Empate e Maestro": a draw in a game.
        _, replacements = protect("Draw and Maestro open on RISC OS")

        self.assertIn("Draw", replacements.values())

    def test_the_chat_s_own_paths_are_still_translated(self):
        # The chat itself is translated: its menus read in the reader's language.
        _, replacements = protect("Start ▸ Navigate opens the list")

        self.assertNotIn("Start ▸ Navigate", replacements.values())
