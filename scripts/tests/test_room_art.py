"""The rooms' pictures: every provisioning script carries what room_art.py
draws, and every picture fits the panel a phone shows whole."""

from __future__ import annotations

import os
import re
import sys
import unittest

sys.path.insert(0, os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "provisioning")))

import room_art  # noqa: E402

CODE = re.compile(r"\\c\d{2}(?:,\d{2})?|\\o")


def every_room():
    for path in room_art.scripts():
        script = path.read_text(encoding="utf-8")
        for room, (bot, pictures) in room_art.rooms_of(path, script).items():
            yield path, script, room, bot, pictures


class RoomArtTest(unittest.TestCase):
    def test_every_script_carries_the_drawings(self):
        for path in room_art.scripts():
            current = path.read_text(encoding="utf-8")
            self.assertEqual(
                room_art.rewritten(path, current),
                current,
                f"{path.name} is stale: run python3 scripts/provisioning/room_art.py --write",
            )

    def test_every_row_is_the_panel_wide(self):
        for _path, _script, room, bot, pictures in every_room():
            for line in room_art.room_lines(room, bot, pictures):
                row = line.split("|", 1)[1]
                self.assertEqual(len(CODE.sub("", row)), room_art.WIDTH, f"{room}: {line}")

    def test_every_room_a_script_opens_has_its_pictures(self):
        for path in room_art.scripts():
            script = path.read_text(encoding="utf-8")
            opened = set(re.findall(r"^/join (#\S+)", script, re.M))
            drawn = set(re.findall(r"^/bot art \S+ (#\S+) ", script, re.M))
            self.assertEqual(sorted(opened), sorted(drawn), path.name)

    def test_a_language_room_shows_its_subject_then_its_flag(self):
        for path, _script, room, _bot, pictures in every_room():
            if path.name == "en.md":
                self.assertEqual(len(pictures), 1, room)
                continue
            self.assertEqual(len(pictures), 2, room)
            subject, flag = pictures
            self.assertIn(room, CODE.sub("", subject[-2]), f"{path.name} {room}")

    def test_a_room_is_drawn_by_the_bot_that_greets_it(self):
        for path, script, room, bot, _pictures in every_room():
            self.assertRegex(script, rf"(?m)^/bot join {bot} {re.escape(room)}$", path.name)
            self.assertRegex(script, rf"(?m)^/bot set {bot} greeting (?!none$)", path.name)

    def test_a_row_wider_than_the_panel_is_refused(self):
        with self.assertRaises(ValueError):
            room_art.pixels(["." * (room_art.WIDTH + 1)])
        with self.assertRaises(ValueError):
            room_art.text("W", "x" * (room_art.WIDTH + 1))

    def test_the_second_picture_is_numbered_2_n(self):
        lines = room_art.room_lines("#x", "Bot", [["a"], ["b", "c"]])
        self.assertEqual(
            lines, ["/bot art Bot #x 1 |a", "/bot art Bot #x 2.1 |b", "/bot art Bot #x 2.2 |c"]
        )


if __name__ == "__main__":
    unittest.main()
