import re
import unittest
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]


def read_server_config():
    path = ROOT / "server.cfg"
    return path.read_text(encoding="utf-8").splitlines()


def directives(lines, key):
    values = []
    pattern = re.compile(
        r"^\\s*" + re.escape(key) + r"(?:\\s+(.*?))?\\s*$",
        re.IGNORECASE,
    )
    for raw in lines:
        line = raw.strip()
        if not line or line.startswith("#") or line.startswith(";"):
            continue
        match = pattern.match(line)
        if match:
            values.append((match.group(1) or "").strip())
    return values


class ServerConfigSafetyTests(unittest.TestCase):
    def test_required_gamemode_and_allocated_port(self):
        lines = read_server_config()
        self.assertEqual(directives(lines, "gamemode0"), ["republik 1"])
        self.assertEqual(directives(lines, "port"), ["7803"])

    def test_first_boot_has_no_unverified_plugins_or_filterscripts(self):
        lines = read_server_config()
        self.assertEqual(directives(lines, "plugins"), [""])
        self.assertEqual(directives(lines, "filterscripts"), [""])

    def test_player_limit_is_conservative(self):
        values = directives(read_server_config(), "maxplayers")
        self.assertEqual(len(values), 1)
        self.assertTrue(values[0].isdigit(), "maxplayers must be a numeric value")
        self.assertGreaterEqual(int(values[0]), 1)
        self.assertLessEqual(int(values[0]), 50)

    def test_rcon_is_disabled_and_no_provider_specific_sv_port_is_committed(self):
        lines = read_server_config()
        self.assertEqual(directives(lines, "rcon"), ["0"])
        self.assertEqual(directives(lines, "sv_port"), [])

    def test_no_legacy_filterscript_or_plugin_names_are_reintroduced(self):
        joined = "\\n".join(read_server_config()).lower()
        for legacy_name in (
            "antiddos", "weaponholder", "discord-connector", "mysql_static",
            "sampvoice", "crashfix", "whirlpool", "pawncmd", "nativechecker",
        ):
            with self.subTest(name=legacy_name):
                self.assertNotIn(legacy_name, joined)


if __name__ == "__main__":
    unittest.main()
