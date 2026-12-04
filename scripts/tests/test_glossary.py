"""The curated UI label glossary.

These pin decisions that machine translation reliably gets wrong, so a future
re-run cannot quietly undo them.
"""

from __future__ import annotations

import unittest

from i18n import catalogs, glossary, locales
from i18n.quality import has_trailing_stop, looks_like_mojibake


class StructureTest(unittest.TestCase):
    def test_every_row_covers_every_locale(self):
        for term, translations in glossary.GLOSSARY.items():
            self.assertEqual(
                set(translations), set(glossary.LOCALE_ORDER), f"{term} has the wrong locales"
            )

    def test_columns_match_the_enabled_locale_set(self):
        self.assertEqual(set(glossary.LOCALE_ORDER), set(locales.codes()))

    def test_no_value_is_empty(self):
        for term, translations in glossary.GLOSSARY.items():
            for code, value in translations.items():
                self.assertTrue(value.strip(), f"{term}/{code} is empty")

    def test_no_label_ends_in_a_full_stop(self):
        for term, translations in glossary.GLOSSARY.items():
            for code, value in translations.items():
                self.assertFalse(
                    has_trailing_stop(term, value), f"{term}/{code} ends in a full stop: {value!r}"
                )

    def test_no_value_looks_corrupted(self):
        for term, translations in glossary.GLOSSARY.items():
            for code, value in translations.items():
                self.assertFalse(looks_like_mojibake(value), f"{term}/{code}: {value!r}")


class DecisionsTest(unittest.TestCase):
    def test_ok_stays_literal_outside_chinese(self):
        ok = glossary.GLOSSARY["OK"]

        for code, value in ok.items():
            if code.startswith("zh_"):
                continue

            self.assertEqual(value, "OK", f"OK should not be translated for {code}")

    def test_chinese_uses_the_established_confirm_word(self):
        self.assertEqual(glossary.GLOSSARY["OK"]["zh_hans"], "确定")
        self.assertEqual(glossary.GLOSSARY["OK"]["zh_hant"], "確定")

    def test_no_is_not_the_number_abbreviation(self):
        # fr rendered "No" as "Numéro" — it read the source as N°.
        self.assertEqual(glossary.GLOSSARY["No"]["fr"], "Non")

    def test_yes_and_no_are_answers_not_judgements(self):
        # zh had "对" (correct) and "没有" (don't have) for Yes/No.
        self.assertEqual(glossary.GLOSSARY["Yes"]["zh_hans"], "是")
        self.assertEqual(glossary.GLOSSARY["No"]["zh_hans"], "否")

    def test_a_two_sense_word_is_curated_only_under_its_context(self):
        # A bare "Table" row turned the showcase's data table into "Tisch".
        self.assertNotIn("Table", glossary.GLOSSARY)
        self.assertEqual(glossary.GLOSSARY[glossary.key("Table", "furniture")]["de"], "Tisch")
        self.assertEqual(glossary.source_of(glossary.key("Table", "furniture")), "Table")

    def test_the_construct_is_a_name_each_language_writes_its_way(self):
        from i18n import names
        from i18n.pipeline import Pipeline
        from i18n.protection import protect

        self.assertEqual(glossary.GLOSSARY["Construct"]["pt_BR"], "Constructo")
        self.assertEqual(glossary.GLOSSARY["Construct"]["fr"], "Construct")
        masked, replacements = protect("Go into the Construct?")
        self.assertIn("Construct", replacements.values())
        self.assertNotIn("Construct", masked)

        class Echo:
            def translate(self, text):
                return text.replace("Go into the", "Ir para o")

        pipeline = Pipeline(Echo(), locale_code="pt_BR")
        self.assertEqual(pipeline.translate_one("Go into the Construct?"), "Ir para o Constructo?")
        self.assertEqual(names.localize("The Construct", "zh_hant"), "The 構造空間")
        self.assertEqual(names.localize("The Construct", "en"), "The Construct")

    def test_mute_is_the_audio_sense(self):
        # fr had "Mignon" (cute), de had "Mut" (courage).
        self.assertEqual(glossary.GLOSSARY["Mute"]["fr"], "Couper le son")
        self.assertEqual(glossary.GLOSSARY["Mute"]["de"], "Stummschalten")

    def test_open_in_another_program_is_the_action_not_a_state(self):
        row = glossary.GLOSSARY["Open in ASCII Art"]
        for locale, state in {"es": "Abierto", "de": "Geöffnet", "it": "Aperto", "ru": "Открыто"}.items():
            self.assertNotIn(state, row[locale])

    def test_the_enter_key_is_a_key_not_going_in(self):
        row = glossary.GLOSSARY[glossary.key("Enter", "key")]
        for locale, going_in in {"pt_BR": "Entrar", "fr": "Entrer", "ru": "Войти", "id": "Masuk"}.items():
            self.assertNotEqual(row[locale], going_in)

    def test_ban_is_the_verb_of_the_command(self):
        # fr had "Interdiction", pt_PT "Proibição", nl "Verbod": a noun on a
        # menu item that bans.
        row = glossary.GLOSSARY["Ban"]
        for locale, noun in {"fr": "Interdiction", "pt_PT": "Proibição", "nl": "Verbod"}.items():
            self.assertNotEqual(row[locale], noun)

    def test_a_channel_in_a_menu_item_is_the_languages_word(self):
        # es/it/fr kept "Channel" in "Invite to Channel..."; id said "Saluran"
        # there and "Kanal" everywhere else.
        row = glossary.GLOSSARY["Invite to Channel..."]
        for locale in ("es", "it", "fr"):
            self.assertNotIn("Channel", row[locale])
        self.assertIn("kanal", row["id"])
        self.assertEqual(glossary.GLOSSARY["Leave Channel"]["fr"], "Quitter le canal")

    def test_save_is_storage_not_rescue(self):
        # ru had "Спасти" — saving a life, not a file.
        self.assertEqual(glossary.GLOSSARY["Save"]["ru"], "Сохранить")

    def test_description_differs_from_help_in_traditional_chinese(self):
        # zh_hant uses 說明 for the Help menu, so Description must not collide.
        self.assertEqual(glossary.GLOSSARY["Help"]["zh_hant"], "說明")
        self.assertEqual(glossary.GLOSSARY["Description"]["zh_hant"], "描述")

    def test_borrowed_terms_are_recorded_explicitly(self):
        # Identical to English on purpose, not a missing translation.
        self.assertEqual(glossary.GLOSSARY["Menu"]["pt_BR"], "Menu")
        self.assertEqual(glossary.GLOSSARY["Server"]["de"], "Server")
        self.assertEqual(glossary.GLOSSARY["Online"]["nl"], "Online")


class CatalogsMatchTest(unittest.TestCase):
    def test_every_catalog_agrees_with_the_glossary(self):
        for locale in locales.translatable_locales():
            curated = glossary.for_locale(locale.code)

            for path in catalogs.po_files(locale.code):
                for context, source, translated in catalogs.read_po_context_pairs(path):
                    wanted = curated.get(glossary.key(source.strip(), context))

                    if wanted is None:
                        continue

                    self.assertEqual(
                        translated.strip(),
                        wanted,
                        f"{locale.code} {path.name}: {source!r} drifted from the glossary",
                    )


if __name__ == "__main__":
    unittest.main()


class KeyNamesTest(unittest.TestCase):
    """A control table's keys, as each keyboard prints them, never as words."""

    def curated(self, locale_code: str, name: str) -> str:
        return glossary.for_locale(locale_code)[glossary.key(name, "key")]

    def test_shift_is_the_key_not_a_movement(self):
        # Bare, "Shift" came back as "Deslocar" in pt_BR and "Сдвиг" in ru.
        self.assertEqual(self.curated("pt_BR", "Shift"), "Shift")
        self.assertEqual(self.curated("ru", "Shift"), "Shift")
        self.assertEqual(self.curated("de", "Shift"), "Umschalt")

    def test_tab_is_the_key_not_a_page(self):
        # Bare, "Tab" came back as "Página" and "onglet".
        self.assertEqual(self.curated("pt_BR", "Tab"), "Tab")
        self.assertEqual(self.curated("fr", "Tab"), "Tab")

    def test_a_combination_is_built_from_its_keys(self):
        self.assertEqual(self.curated("de", "Left Click / Ctrl"), "Linksklick / Strg")
        self.assertEqual(self.curated("fr", "Left Click / Enter"), "Clic gauche / Entrée")
        self.assertEqual(
            self.curated("pl", "Alt + ← / → or , / ."), "Alt + ← / → lub , / ."
        )
