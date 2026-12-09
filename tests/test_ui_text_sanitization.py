import re
import unittest
from pathlib import Path

SOURCE = Path(__file__).resolve().parents[1] / "gamemodes" / "republik.pwn"


class UITextSanitizationTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.source = SOURCE.read_text(encoding="utf-8")

    def section(self, start, end):
        a = self.source.index(start)
        b = self.source.index(end, a)
        return self.source[a:b]

    def test_inline_color_token_filter_requires_exact_six_hex_digits(self):
        helper = self.section("stock RP_IsHexDigit(character)", "stock RP_ShowPlayerDialog(")
        self.assertEqual(helper.count("RP_IsHexDigit(source[sourceIndex +"), 6)
        self.assertIn("source[sourceIndex + 7] == '}'", helper)
        self.assertIn("sourceIndex += 8;", helper)
        self.assertIn("destination[destinationIndex++] = source[sourceIndex++];", helper)

    def test_every_dialog_uses_the_sanitizing_wrapper(self):
        self.assertIn("stock RP_ShowPlayerDialog(", self.source)
        self.assertEqual(len(re.findall(r"(?<!RP_)\\bShowPlayerDialog\\(", self.source)), 1)
        self.assertGreaterEqual(self.source.count("RP_ShowPlayerDialog("), 55)
        wrapper = self.section("stock RP_ShowPlayerDialog(", "stock RP_SendClientMessage(")
        self.assertIn("RP_StripInlineColorCodes(cleanCaption", wrapper)
        self.assertIn("RP_StripInlineColorCodes(cleanInfo", wrapper)
        self.assertIn("return ShowPlayerDialog(playerid, dialogid, style", wrapper)

    def test_toast_and_notification_history_use_sanitized_message(self):
        send = self.section("stock RP_SendClientMessage(playerid", "stock RP_SendClientMessageToAll")
        self.assertIn("RP_StripInlineColorCodes(cleanMessage", send)
        self.assertIn('"%s", cleanMessage', send)
        self.assertIn('SaveNotificationHistory(playerid, cleanMessage);', send)
        self.assertIn('strlen(cleanMessage)', send)
        self.assertNotIn('SaveNotificationHistory(playerid, message);', send)

    def test_character_profile_shows_asset_counts_and_total(self):
        stats = self.section('if (!strcmp(cmdtext, "/stats", true))', 'if (!strcmp(cmdtext, "/hud", true)')
        self.assertIn("new totalAssetCount = houseCount + businessCount + vehicleCount;", stats)
        self.assertIn("JUMLAH ASET", stats)
        self.assertIn("TOTAL ASET: %d", stats)
        self.assertIn("houseCount, businessCount, vehicleCount, totalAssetCount", stats)


if __name__ == "__main__":
    unittest.main(verbosity=2)
