#!/usr/bin/env python3
"""Behavioral tests for the Br9lo startup wrapper using a fake server binary."""
import os
import subprocess
import tempfile
import unittest
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
STARTUP = ROOT / "br9lo-start.sh"


class Br9loStartupWrapperTests(unittest.TestCase):
    def make_server_root(self, config):
        temp = tempfile.TemporaryDirectory()
        root = Path(temp.name)
        (root / "gamemodes").mkdir()
        (root / "scriptfiles").mkdir()
        (root / "gamemodes" / "republik.amx").write_bytes(b"fake-amx-for-wrapper-test")
        (root / "server.cfg").write_text(config, encoding="utf-8")
        marker = root / "server-was-executed.txt"
        fake_server = root / "samp03svr"
        fake_server.write_text(
            "#!/usr/bin/env bash\nprintf 'FAKE_SERVER_EXECUTED\\n'\nprintf 'started' > server-was-executed.txt\n",
            encoding="utf-8",
        )
        fake_server.chmod(0o755)
        fake_bin = root / "fake-bin"
        fake_bin.mkdir()
        fake_ldd = fake_bin / "ldd"
        fake_ldd.write_text(
            "#!/usr/bin/env bash\\nprintf 'fake samp03svr: all shared libraries resolved\\n'\\n",
            encoding="utf-8",
        )
        fake_ldd.chmod(0o755)
        (root / "br9lo-start.sh").write_text(STARTUP.read_text(encoding="utf-8"), encoding="utf-8")
        return temp, root, marker

    def run_wrapper(self, root, **overrides):
        env = os.environ.copy()
        env.update({"SERVER_PORT": "7803", "MAX_PLAYERS": "1000"})
        env["PATH"] = f"{root / 'fake-bin'}{os.pathsep}{env.get('PATH', '')}"
        env.update(overrides)
        return subprocess.run(
            ["bash", "./br9lo-start.sh"],
            cwd=root,
            env=env,
            text=True,
            stdout=subprocess.PIPE,
            stderr=subprocess.STDOUT,
            timeout=10,
            check=False,
        )

    def test_sanitizes_legacy_config_preserves_backup_and_executes_server(self):
        original = (
            "hostname REPUBLIK ROLEPLAY\n"
            "gamemode0 republik 1\n"
            "port 9999\n"
            "port-extra keep-this\n"
            "maxplayers 1000\n"
            "plugins crashdetect.so\n"
            "filterscripts antiddos\n"
            "sv_port 8803\n"
        )
        temp, root, marker = self.make_server_root(original)
        with temp:
            result = self.run_wrapper(root)
            self.assertEqual(result.returncode, 0, result.stdout)
            self.assertTrue(marker.exists(), "server executable was not reached")
            self.assertIn("[REPUBLIK-STARTUP] Validasi startup selesai.\n", result.stdout)
            self.assertIn("FAKE_SERVER_EXECUTED", result.stdout)
            diagnostics = (root / "scriptfiles" / "br9lo-startup-diagnostics.log").read_text(encoding="utf-8")
            self.assertIn("REPUBLIK startup preflight", diagnostics)
            self.assertIn("fake samp03svr: all shared libraries resolved", diagnostics)

            lines = (root / "server.cfg").read_text(encoding="utf-8").splitlines()
            self.assertIn("port 7803", lines)
            self.assertIn("port-extra keep-this", lines)
            self.assertIn("maxplayers 1000", lines)
            self.assertIn("plugins ", lines)
            self.assertIn("filterscripts ", lines)
            self.assertNotIn("sv_port 8803", lines)

            backup = root / "server.cfg.br9lo-backup"
            self.assertEqual(backup.read_text(encoding="utf-8"), original)

            # A later boot must not replace the original backup.
            (root / "server.cfg").write_text(
                (root / "server.cfg").read_text(encoding="utf-8") + "custom_setting keep\n",
                encoding="utf-8",
            )
            second = self.run_wrapper(root)
            self.assertEqual(second.returncode, 0, second.stdout)
            self.assertEqual(backup.read_text(encoding="utf-8"), original)

    def test_invalid_port_fails_before_backup_or_server_execution(self):
        original = "gamemode0 republik 1\nport 7803\n"
        temp, root, marker = self.make_server_root(original)
        with temp:
            result = self.run_wrapper(root, SERVER_PORT="70000")
            self.assertNotEqual(result.returncode, 0)
            self.assertIn("[REPUBLIK-STARTUP][ERROR]", result.stdout)
            self.assertFalse(marker.exists(), "server must not run with an invalid port")
            self.assertFalse((root / "server.cfg.br9lo-backup").exists())
            self.assertEqual((root / "server.cfg").read_text(encoding="utf-8"), original)


    def test_missing_shared_library_fails_before_server_execution_and_is_logged(self):
        original = "gamemode0 republik 1\\nport 7803\\n"
        temp, root, marker = self.make_server_root(original)
        with temp:
            fake_ldd = root / "fake-bin" / "ldd"
            fake_ldd.write_text(
                "#!/usr/bin/env bash\\nprintf 'libmissing-samp.so => not found\\n'\\n",
                encoding="utf-8",
            )
            fake_ldd.chmod(0o755)

            result = self.run_wrapper(root)
            self.assertNotEqual(result.returncode, 0)
            self.assertIn("libmissing-samp.so => not found", result.stdout)
            self.assertIn("Shared library samp03svr tidak ditemukan", result.stdout)
            self.assertFalse(marker.exists(), "server must not execute with a missing shared library")

            diagnostics = (root / "scriptfiles" / "br9lo-startup-diagnostics.log").read_text(encoding="utf-8")
            self.assertIn("libmissing-samp.so => not found", diagnostics)


if __name__ == "__main__":
    unittest.main(verbosity=2)
