import unittest
from pathlib import Path

SOURCE = Path(__file__).resolve().parents[1] / "gamemodes" / "republik.pwn"


class UIColorCompatibilityTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.source = SOURCE.read_text(encoding="utf-8")

    def test_original_inline_color_tags_are_preserved(self):
        self.assertIn("{49D8BA}", self.source)
        self.assertIn("{FFFFFF}", self.source)
        self.assertIn("{E8C477}", self.source)

    def test_player_textdraw_color_markup_is_sanitized(self):
        self.assertIn("stock StripSAMPColorTags(", self.source)
        self.assertIn("StripSAMPColorTags(message, cleanMessage", self.source)
        self.assertIn('"STATUS KOTA"', self.source)
        self.assertIn('"NOTIFIKASI KOTA"', self.source)
        self.assertIn('"REPUBLIK ROLEPLAY  //  HUD WARGA"', self.source)

    def test_original_dialog_api_is_present(self):
        self.assertIn("ShowPlayerDialog(", self.source)
        self.assertIn("DIALOG_STYLE_PASSWORD", self.source)

    def test_player_hud_and_account_flow_are_present(self):
        self.assertIn("stock CreatePlayerHUD(", self.source)
        self.assertIn("stock ShowAccountDialog(", self.source)
        self.assertIn("UpdatePlayerHUD(", self.source)


if __name__ == "__main__":
    unittest.main(verbosity=2)

# Deployment gate: native dialogs retain color tags while PlayerTextDraw UI uses clean text.
